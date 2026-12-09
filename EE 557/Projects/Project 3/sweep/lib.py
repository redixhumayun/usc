"""Local orchestration helpers for the Project 3 sweep.

Design params (gem5 values):
  fetch decode issue commit  lp (localPredictorSize)  btb btb_tag  lq sq
  ialu imul fpalu fpmul memport  l1i_kb l1i_assoc l1d_kb l1d_assoc l2_kb l2_assoc
Estimator mapping: bimod = lp/2, lsq = lq+sq.
"""
import json, os, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
from estimator import estimate  # noqa: E402

VM = 'ee-557-linux-vm'
VM_DIR = 'gem5/configs/ee557/project3/sweep'
RESULTS = os.path.join(HERE, 'results.jsonl')
BENCHES = ['CCe', 'CRf', 'EM5', 'MC']

ORDER = ['fetch', 'decode', 'issue', 'commit', 'lp', 'btb', 'btb_tag', 'lq', 'sq',
         'ialu', 'imul', 'fpalu', 'fpmul', 'memport',
         'l1i_kb', 'l1i_assoc', 'l1d_kb', 'l1d_assoc', 'l2_kb', 'l2_assoc']

# Estimator's own default config, expressed in gem5 terms
EST_DEFAULT = dict(fetch=4, decode=4, issue=4, commit=4, lp=2048, btb=128, btb_tag=10, lq=32, sq=32,
                   ialu=2, imul=1, fpalu=2, fpmul=1, memport=2,
                   l1i_kb=16, l1i_assoc=2, l1d_kb=32, l1d_assoc=4, l2_kb=1024, l2_assoc=8)
# What the PDF's example command actually simulates (gem5 defaults + its flags)
PDF_BASELINE = dict(fetch=8, decode=8, issue=1, commit=8, lp=2048, btb=4096, btb_tag=16, lq=32, sq=32,
                    ialu=6, imul=2, fpalu=4, fpmul=2, memport=4,
                    l1i_kb=2, l1i_assoc=1, l1d_kb=8, l1d_assoc=1, l2_kb=1024, l2_assoc=2)


def did(p):
    return (f"w{p['fetch']}-{p['decode']}-{p['issue']}-{p['commit']}_bp{p['lp']}_btb{p['btb']}t{p['btb_tag']}"
            f"_lsq{p['lq']}-{p['sq']}_fu{p['ialu']}-{p['imul']}-{p['fpalu']}-{p['fpmul']}_mp{p['memport']}"
            f"_i{p['l1i_kb']}k{p['l1i_assoc']}_d{p['l1d_kb']}k{p['l1d_assoc']}_l2{p['l2_kb']}k{p['l2_assoc']}")


def cost(p):
    return estimate(fetch=p['fetch'], decode=p['decode'], issue=p['issue'], commit=p['commit'],
                    bimod=p['lp'] // 2, btb=p['btb'], btb_tag=p['btb_tag'], lsq=p['lq'] + p['sq'],
                    ialu=p['ialu'], imul=p['imul'], fpalu=p['fpalu'], fpmul=p['fpmul'], memport=p['memport'],
                    l1i_kb=p['l1i_kb'], l1i_assoc=p['l1i_assoc'], l1d_kb=p['l1d_kb'],
                    l1d_assoc=p['l1d_assoc'], l2_kb=p['l2_kb'], l2_assoc=p['l2_assoc'])


def valid_geometry(p):
    for kb, a in ((p['l1i_kb'], p['l1i_assoc']), (p['l1d_kb'], p['l1d_assoc']), (p['l2_kb'], p['l2_assoc'])):
        sets = kb * 1024 // (64 * a)
        if sets < 1 or sets & (sets - 1) or kb * 1024 % (64 * a):
            return False
    return all(1 <= p[k] <= 12 for k in ('fetch', 'decode', 'issue', 'commit'))


def screen(designs):
    """Split candidate param dicts into (keep, rejected) with reasons. Dedupes."""
    keep, rej, seen = [], [], set()
    for p in designs:
        i = did(p)
        if i in seen:
            continue
        seen.add(i)
        if not valid_geometry(p):
            rej.append((p, 'invalid geometry (non-power-of-2 sets or width >12)'))
            continue
        c = cost(p)
        if not c['ok']:
            why = []
            if c['area_mm2'] > 45: why.append(f"area {c['area_mm2']:.1f} mm2 > 45")
            if c['trans'] > 450e6: why.append(f"transistors {c['trans'] / 1e6:.0f}M > 450M")
            rej.append((p, '; '.join(why)))
            continue
        keep.append({'id': i, 'params': p})
    return keep, rej


def push_and_launch(phase, designs):
    path = os.path.join(HERE, f'designs_{phase}.json')
    json.dump(designs, open(path, 'w'), indent=0)
    subprocess.run(['scp', '-q', path, os.path.join(HERE, 'vm_sweep.py'), f'{VM}:{VM_DIR}/'], check=True)
    remote = (f'cd ~/{VM_DIR} && setsid nohup python3 vm_sweep.py designs_{phase}.json results.jsonl 8 '
              f'> log_{phase}.txt 2>&1 < /dev/null &')
    subprocess.run(['ssh', '-f', '-o', 'BatchMode=yes', VM, remote], check=True)


def pull():
    subprocess.run(['scp', '-q', f'{VM}:{VM_DIR}/results.jsonl', RESULTS], check=True)


def load():
    rows = []
    if not os.path.exists(RESULTS):
        return rows
    for line in open(RESULTS):
        r = json.loads(line)
        b = r['bench']
        ok = all(b[x].get('rc') == 0 and b[x].get('simTicks') for x in BENCHES)
        r['ok'] = ok
        if ok:
            for x in BENCHES:
                b[x]['mips'] = b[x]['simInsts'] / (b[x]['simTicks'] / 1e12) / 1e6
                b[x]['mips_printed'] = b[x]['simInsts'] / b[x]['simSeconds'] / 1e6
            ti = sum(b[x]['simInsts'] for x in BENCHES)
            r['overall'] = ti / (sum(b[x]['simTicks'] for x in BENCHES) / 1e12) / 1e6
            r['overall_printed'] = ti / sum(b[x]['simSeconds'] for x in BENCHES) / 1e6
        c = cost(r['params'])
        r['area'], r['trans'] = c['area_mm2'], c['trans']
        rows.append(r)
    return rows


def fmt(r):
    p = r['params']
    if not r['ok']:
        return f"FAILED {r['id']}"
    b = r['bench']
    return (f"{r['overall']:8.1f} | " + " ".join(f"{b[x]['mips']:7.1f}" for x in BENCHES) +
            f" | {r['area']:5.1f}mm2 {r['trans'] / 1e6:4.0f}M | {r['id']}")
