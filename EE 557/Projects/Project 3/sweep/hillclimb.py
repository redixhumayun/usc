"""Phase 3: coordinate-descent hill climb from a starting design.

usage: python3 hillclimb.py <start-id> [max_rounds]
Each round: generate single-knob neighbours of the current best (decode <= fetch, budget-screened),
run them on the VM, and move to the best neighbour if it beats the current best by > MIN_GAIN.
Writes progress to hillclimb_log.txt; exits 0 on convergence, nonzero on any failure.
"""
import json, os, subprocess, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import load, screen, push_and_launch, pull, fmt, did, VM, VM_DIR

HERE = os.path.dirname(os.path.abspath(__file__))
LOG = os.path.join(HERE, 'hillclimb_log.txt')
MIN_GAIN = 0.05  # MIPS; smaller differences are treated as ties

CHOICES = {
    'fetch': list(range(4, 13)), 'decode': list(range(4, 13)), 'issue': list(range(4, 13)),
    'commit': list(range(2, 13)),
    'lp': [512, 1024, 2048, 4096, 8192, 16384], 'btb': [512, 1024, 2048, 4096, 8192, 16384],
    'btb_tag': [8, 12, 16, 20], 'lq': [32, 48, 64, 96, 128, 192, 256], 'sq': [32, 48, 64, 96, 128, 192, 256],
    'ialu': [4, 5, 6, 7, 8, 10, 12, 16], 'imul': [1, 2, 3], 'fpalu': [1, 2], 'fpmul': [1, 2],
    'memport': [2, 3, 4, 5, 6],
    'l1i_kb': [16, 32, 64, 128, 256], 'l1i_assoc': [2, 4, 8, 16],
    'l1d_kb': [32, 64, 128, 256], 'l1d_assoc': [8, 16],
    'l2_kb': [128, 256, 512, 1024], 'l2_assoc': [4, 8, 16],
}


def log(msg):
    line = f"[{time.strftime('%H:%M:%S')}] {msg}"
    print(line, flush=True)
    with open(LOG, 'a') as f:
        f.write(line + '\n')


def neighbours(p):
    out = []
    for k, vals in CHOICES.items():
        cur = p[k]
        if cur in vals:
            i = vals.index(cur)
            cand = [vals[j] for j in (i - 2, i - 1, i + 1, i + 2) if 0 <= j < len(vals)]
        else:
            cand = vals
        for v in cand:
            q = {**p, k: v}
            if q['decode'] <= q['fetch']:
                out.append(q)
    # widths that move together, and LQ/SQ together
    for d in (-1, 1):
        q = {**p, 'lq': p['lq'], 'sq': p['sq']}
        for k in ('lq', 'sq'):
            vals = CHOICES[k]
            if p[k] in vals and 0 <= vals.index(p[k]) + d < len(vals):
                q[k] = vals[vals.index(p[k]) + d]
        out.append(q)
    return out


def vm_status(phase):
    """Labelled status of a phase's runner on the VM, or None if the VM is unreachable."""
    path = f'~/{VM_DIR}/log_{phase}.txt'
    cmd = (f"echo LAST=$(tail -1 {path} 2>/dev/null); echo TB=$(grep -c Traceback {path} 2>/dev/null || true); "
           f"echo ALIVE=$(pgrep -fc 'vm_sweep[.]py designs_{phase}[.]' || true)")
    try:
        out = subprocess.run(['ssh', '-o', 'BatchMode=yes', '-o', 'ConnectTimeout=8', VM, cmd],
                             capture_output=True, text=True, timeout=25, stdin=subprocess.DEVNULL).stdout
    except subprocess.TimeoutExpired:
        return None
    kv = dict(l.split('=', 1) for l in out.splitlines() if '=' in l)
    if not {'LAST', 'TB', 'ALIVE'} <= kv.keys():
        return None
    return {'last': kv['LAST'], 'tb': kv['TB'].strip() or '0', 'alive': kv['ALIVE'].strip() or '0'}


def wait_phase(phase, timeout_s=3 * 3600):
    time.sleep(15)  # let a just-launched runner start before the first check
    t0, last, same = time.time(), None, 0
    path = f'~/{VM_DIR}/log_{phase}.txt'
    while time.time() - t0 < timeout_s:
        st = vm_status(phase)
        if st:
            if st['last'].startswith('DONE'):
                return
            if st['tb'] != '0':
                raise RuntimeError(f'{phase}: runner traceback')
            if st['alive'] == '0':
                raise RuntimeError(f'{phase}: runner died (last: {st["last"]})')
            same = same + 1 if st['last'] == last else 0
            last = st['last']
        else:
            same += 1
        if same >= 10:
            raise RuntimeError(f'{phase}: stalled (last: {last})')
        time.sleep(30)
    raise RuntimeError(f'{phase}: timeout')


def main():
    start = sys.argv[1]
    max_rounds = int(sys.argv[2]) if len(sys.argv) > 2 else 10
    rows = {r['id']: r for r in load()}
    best = rows[start]
    log(f'START {best["overall"]:.2f} {start}')
    for rnd in range(1, max_rounds + 1):
        keep, rej = screen(neighbours(best['params']))
        todo = [d for d in keep if d['id'] not in rows]
        log(f'round {rnd}: {len(keep) + len(rej)} neighbours, {len(rej)} over budget, '
            f'{len(keep) - len(todo)} already run, {len(todo)} to run')
        for p, why in rej:
            log(f'   REJECT {did(p)}: {why}')
        if todo:
            phase = f'p3r{rnd}'
            st = vm_status(phase)
            if st and st['alive'] != '0':
                log(f'   {phase} runner already running on VM; attaching')
            else:
                push_and_launch(phase, todo)
            wait_phase(phase)
            pull()
        rows = {r['id']: r for r in load()}
        cands = [rows[d['id']] for d in keep if d['id'] in rows]
        fails = [r for r in cands if not r['ok']]
        for r in fails:
            log(f'   CRASH {r["id"]}')
        good = sorted([r for r in cands if r['ok']], key=lambda r: -r['overall'])
        for r in good[:5]:
            log('   top: ' + fmt(r))
        if good and good[0]['overall'] > best['overall'] + MIN_GAIN:
            ch = [k for k in good[0]['params'] if good[0]['params'][k] != best['params'][k]]
            log(f'MOVE +{good[0]["overall"] - best["overall"]:.2f} via {ch}: {good[0]["id"]}')
            best = good[0]
        else:
            log(f'CONVERGED at {best["overall"]:.2f} {best["id"]}')
            break
    log(f'FINAL {best["overall"]:.2f} {best["id"]}')


if __name__ == '__main__':
    try:
        main()
    except Exception as e:
        log(f'ERROR {e!r}')
        sys.exit(1)
