"""Export sweep results for the dashboard: python3 export.py <best-id>
Writes dash/designs.csv, dash/rejected.csv, dash/sensitivity.json, dash/phases.json, dash/report.csv
"""
import csv, glob, json, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import load, did, screen, ORDER, BENCHES, cost

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, 'dash')
os.makedirs(OUT, exist_ok=True)

PHASE_ORDER = ['p0', 'p1', 'p2a', 'p2b'] + [f'p3r{i}' for i in range(1, 30)]
PHASE_NAME = {'p0': 'Phase 0', 'p1': 'Phase 1', 'p2a': 'Phase 2a', 'p2b': 'Phase 2b'}

# Report designs: the path actually taken (all are real runs)
REPORT = [
    ('Baseline (PDF command)', 'w8-8-1-8_bp2048_btb4096t16_lsq32-32_fu6-2-4-2_mp4_i2k1_d8k1_l21024k2',
     "The PDF's example command. It sets only issue width = 1; everything else is gem5's default (8-wide front end, "
     "4 memory ports, 2 kB direct-mapped L1I, 8 kB direct-mapped L1D). Issuing one instruction per cycle keeps IPC "
     "below 1 on every benchmark, and the direct-mapped L1D misses 95% of MC's accesses."),
    ('Iteration 1', 'w4-4-4-4_bp2048_btb128t10_lsq32-32_fu2-1-2-1_mp2_i16k2_d32k4_l21024k8',
     "The estimator's own default config, every parameter set explicitly: 4-wide, 2 int ALUs, 2 memory ports, "
     "16 kB 2-way L1I, 32 kB 4-way L1D, 1 MB 8-way L2. Issue width 4 lets independent instructions overlap "
     "(CRf IPC 0.76 to 1.31), and the 4-way L1D cuts MC's miss rate from 95% to 63%. Area drops from 27.3 to "
     "11.0 mm² because the cache arrays go from 4 ports to 2."),
    ('Iteration 2', 'w4-4-4-4_bp2048_btb128t10_lsq32-32_fu2-1-2-1_mp2_i16k2_d32k8_l21024k8',
     "Iteration 1 with one change: an 8-way L1D. MC's arrays collide in the same cache sets and need at least "
     "8 ways, so its L1D miss rate falls from 63% to 16% and MC goes from 2065 to 2589 MIPS. No extra area."),
    ('Iteration 3', 'w12-8-8-4_bp2048_btb4096t16_lsq64-64_fu8-1-2-1_mp4_i64k8_d64k8_l2512k8',
     "From the width and memory grids: fetch 12, decode 8, issue 8, commit 4, 8 int ALUs, 4 memory ports, LQ=SQ=64, "
     "64 kB 8-way L1I and L1D, L2 cut to 512 kB, BTB 4096. The wider front end feeds more independent work each "
     "cycle (CCe IPC 0.99 to 1.18, CRf 1.31 to 1.65). The 512 kB L2 performs the same as 1 MB, and the freed area "
     "pays for 4 memory ports. Decode stays at 8 because gem5's rename width is fixed at 8 and decode 12 was slower."),
]
BEST_NOTE = ("Found by hill-climbing from Iteration 3: a second integer mult/div unit (+24 MIPS, as EM5's dependency "
             "chains contain multiplies: 1243 to 1329), a 4096-entry local predictor (+8, CRf mispredicts 1199 to 1003), "
             "SQ 96 (+1.7), then BTB 16384, issue 10 and commit 5 (+0.1 to 0.2 each). From here no single-knob "
             "change gains more than 0.05 MIPS.")


def phase_of():
    m = {}
    for ph in PHASE_ORDER:
        f = os.path.join(HERE, f'designs_{ph}.json')
        if os.path.exists(f):
            for d in json.load(open(f)):
                m.setdefault(d['id'], ph)
    return m


def pname(ph):
    return PHASE_NAME.get(ph) or re.sub(r'p3r(\d+)', r'Phase 3 round \1', ph)


def main(best_id):
    rows, ph = load(), phase_of()
    report = dict((i, n) for n, i, _ in REPORT)
    report[best_id] = 'Best design'
    cols = (['id', 'phase', 'role', 'status', 'overall_mips', 'overall_mips_printed'] +
            [f'{b}_mips' for b in BENCHES] + ['area_mm2', 'transistors_M'] + ORDER +
            [f'{b}_{k}' for b in BENCHES for k in ('ipc', 'l1d_miss', 'l1i_miss', 'l2_miss', 'br_mispred')] + ['error'])
    with open(os.path.join(OUT, 'designs.csv'), 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(cols)
        for r in rows:
            p, b = r['params'], r['bench']
            err = '' if r['ok'] else next((b[x].get('err', '') for x in BENCHES if b[x].get('rc')), '')
            w.writerow([r['id'], pname(ph.get(r['id'], 'p0')), report.get(r['id'], ''),
                        'ran' if r['ok'] else 'gem5 crash',
                        round(r['overall'], 2) if r['ok'] else '', round(r['overall_printed'], 2) if r['ok'] else ''] +
                       [round(b[x]['mips'], 2) if r['ok'] else '' for x in BENCHES] +
                       [round(r['area'], 3), round(r['trans'] / 1e6, 2)] + [p[k] for k in ORDER] +
                       [(round(b[x][k], 4) if r['ok'] and b[x].get(k) is not None else '')
                        for x in BENCHES for k in ('ipc', 'l1d_miss', 'l1i_miss', 'l2_miss', 'br_mispred')] +
                       [err.replace('\n', ' ')[:200]])
    # report table (ordered)
    by = {r['id']: r for r in rows}
    with open(os.path.join(OUT, 'report.csv'), 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['order', 'role', 'id', 'overall_mips', 'overall_mips_printed'] + [f'{b}_mips' for b in BENCHES] +
                   ['area_mm2', 'transistors_M', 'what_changed', 'command'])
        for i, (name, rid, note) in enumerate(REPORT + [('Best design', best_id, BEST_NOTE)]):
            r = by[rid]
            cmd = 'build/RISCV/gem5.opt configs/example/se.py ' + ' '.join(
                (f"-P '{a}'" if a.startswith('system.') else a) for a in r['cmd_flags'] if a != '-P') + ' -c <benchmark>'
            w.writerow([i, name, rid, round(r['overall'], 2), round(r['overall_printed'], 2)] +
                       [round(r['bench'][x]['mips'], 2) for x in BENCHES] +
                       [round(r['area'], 3), round(r['trans'] / 1e6, 2), note, cmd])
    # rejected (over budget) from every phase's screen
    rej = []
    for f in sorted(glob.glob(os.path.join(HERE, 'rejected_*.json'))):
        for i, why in json.load(open(f)):
            rej.append((os.path.basename(f)[9:-5], i, why))
    hl = os.path.join(HERE, 'hillclimb_log.txt')
    if os.path.exists(hl):
        for line in open(hl):
            m = re.search(r'REJECT (\S+): (.*)', line)
            if m:
                rej.append(('p3', m.group(1), m.group(2)))
    seen = set()
    with open(os.path.join(OUT, 'rejected.csv'), 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['phase', 'id', 'reason'])
        for phs, i, why in rej:
            if i not in seen:
                seen.add(i)
                w.writerow([pname(phs) if phs != 'p3' else 'Phase 3', i, why])
    # sensitivity around best: neighbours differing in exactly one knob
    best = by[best_id]
    sens = []
    for r in rows:
        diff = [k for k in ORDER if r['params'][k] != best['params'][k]]
        if len(diff) == 1:
            k = diff[0]
            sens.append({'knob': k, 'value': r['params'][k], 'best_value': best['params'][k],
                         'overall_mips': round(r['overall'], 2) if r['ok'] else None,
                         'delta_pct': round(100 * (r['overall'] / best['overall'] - 1), 3) if r['ok'] else None,
                         'area_mm2': round(r['area'], 3), 'status': 'ran' if r['ok'] else 'gem5 crash'})
    sens.sort(key=lambda s: (ORDER.index(s['knob']), s['value']))
    code = open(os.path.abspath(__file__)).read()
    json.dump({'rows': sens, 'meta': [{'label': 'export.py', 'value': code, 'type': 'code', 'lang': 'python'},
                                      {'label': 'Input', 'value': 'results.jsonl (all gem5 runs)'},
                                      {'label': 'Centre', 'value': best_id}]},
              open(os.path.join(OUT, 'sensitivity.json'), 'w'))
    # phases summary
    phases = []
    for p_ in PHASE_ORDER:
        f = os.path.join(HERE, f'designs_{p_}.json')
        if not os.path.exists(f):
            continue
        ids = [d['id'] for d in json.load(open(f))]
        rs = [by[i] for i in ids if i in by]
        ok = [r for r in rs if r['ok']]
        nrej = sum(1 for x in rej if x[0] == p_[9:] or x[0] == p_)
        phases.append({'phase': pname(p_), 'ran': len(ok), 'crashed': len(rs) - len(ok),
                       'best_overall_mips': round(max(r['overall'] for r in ok), 2) if ok else None,
                       'best_id': max(ok, key=lambda r: r['overall'])['id'] if ok else None})
    json.dump({'rows': phases, 'meta': [{'label': 'export.py', 'value': code, 'type': 'code', 'lang': 'python'},
                                        {'label': 'Input', 'value': 'results.jsonl, designs_<phase>.json'}]},
              open(os.path.join(OUT, 'phases.json'), 'w'))
    print(f'{len(rows)} designs, {len(rej)} rejected, {len(sens)} sensitivity rows, {len(phases)} phases')


if __name__ == '__main__':
    main(sys.argv[1])
