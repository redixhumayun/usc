#!/usr/bin/env python3
"""Runs on the VM. Executes a list of designs (JSON) through gem5 se.py, 8 jobs at a time.

usage: vm_sweep.py designs.json results.jsonl [jobs]
Each design: {"id": str, "params": {...}}. Designs whose id already appears in
results.jsonl are skipped (resumable). One JSON line is appended per design.
Outputs: ~/gem5/m5out/p3/sweep/<id>/<bench>/{stats.txt.gz, config.ini.gz, run.log}
"""
import gzip, json, os, re, shutil, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor

GEM5 = os.path.expanduser('~/gem5')
BENCH_DIR = 'configs/ee557/project3'
OUT_ROOT = 'm5out/p3/sweep'
BENCHES = ['CCe', 'CRf', 'EM5', 'MC']

STAT_KEYS = {
    'simInsts': r'^simInsts\s+(\S+)',
    'simTicks': r'^simTicks\s+(\S+)',
    'simSeconds': r'^simSeconds\s+(\S+)',
    'cycles': r'^system\.cpu\.numCycles\s+(\S+)',
    'ipc': r'^system\.cpu\.ipc\s+(\S+)',
    'l1d_miss': r'^system\.cpu\.dcache\.overallMissRate::total\s+(\S+)',
    'l1i_miss': r'^system\.cpu\.icache\.overallMissRate::total\s+(\S+)',
    'l2_miss': r'^system\.l2\.overallMissRate::total\s+(\S+)',
    'l1d_acc': r'^system\.cpu\.dcache\.overallAccesses::total\s+(\S+)',
    'l1d_misses': r'^system\.cpu\.dcache\.overallMisses::total\s+(\S+)',
    'l1i_misses': r'^system\.cpu\.icache\.overallMisses::total\s+(\S+)',
    'l2_misses': r'^system\.l2\.overallMisses::total\s+(\S+)',
    'br_mispred': r'^system\.cpu\.commit\.branchMispredicts\s+(\S+)',
    'branches': r'^system\.cpu\.commit\.branches\s+(\S+)',
    'host_s': r'^hostSeconds\s+(\S+)',
}


def flags(p):
    P = lambda k, v: ['-P', f'system.cpu[:].{k}={v}']
    f = ['--cpu-type=RiscvO3CPU', '--mem-size=8192MB', '--caches', '--l2cache', '--cacheline_size=64',
         f"--l1d_size={p['l1d_kb']}kB", f"--l1d_assoc={p['l1d_assoc']}",
         f"--l1i_size={p['l1i_kb']}kB", f"--l1i_assoc={p['l1i_assoc']}",
         f"--l2_size={p['l2_kb']}kB", f"--l2_assoc={p['l2_assoc']}"]
    f += P('fetchWidth', p['fetch']) + P('decodeWidth', p['decode'])
    f += P('issueWidth', p['issue']) + P('commitWidth', p['commit'])
    f += P('branchPred.localPredictorSize', p['lp'])
    f += P('branchPred.BTBEntries', p['btb']) + P('branchPred.BTBTagSize', p['btb_tag'])
    f += P('LQEntries', p['lq']) + P('SQEntries', p['sq'])
    f += P('fuPool.FUList[0].count', p['ialu']) + P('fuPool.FUList[1].count', p['imul'])
    f += P('fuPool.FUList[2].count', p['fpalu']) + P('fuPool.FUList[3].count', p['fpmul'])
    f += P('fuPool.FUList[8].count', p['memport'])
    return f


def run_one(did, p, bench):
    try:
        return _run_one(did, p, bench)
    except Exception as e:  # never let one job kill the sweep
        return {'rc': -999, 'err': f'runner exception: {e!r}'}


def _run_one(did, p, bench):
    out = os.path.join(OUT_ROOT, did, bench)
    os.makedirs(os.path.join(GEM5, out), exist_ok=True)
    cmd = ['build/RISCV/gem5.opt', '-d', out, 'configs/example/se.py'] + flags(p) + ['-c', f'{BENCH_DIR}/{bench}']
    with open(os.path.join(GEM5, out, 'run.log'), 'w') as log:
        rc = subprocess.call(cmd, cwd=GEM5, stdout=log, stderr=subprocess.STDOUT, timeout=1800)
    res = {'rc': rc}
    st = os.path.join(GEM5, out, 'stats.txt')
    if rc == 0 and os.path.exists(st):
        txt = open(st).read()
        for k, rx in STAT_KEYS.items():
            m = re.search(rx, txt, re.M)
            res[k] = float(m.group(1)) if m and m.group(1) not in ('nan', 'inf') else None
    else:
        txt = open(os.path.join(GEM5, out, 'run.log')).read()
        m = re.search(r'(Assertion .*|fatal: .*|panic: .*)', txt)
        res['err'] = m.group(1)[:300] if m else txt[-300:]
    # shrink disk use: compress what we must submit, drop the rest
    for fn in ('stats.txt', 'config.ini'):
        src = os.path.join(GEM5, out, fn)
        if os.path.exists(src):
            with open(src, 'rb') as a, gzip.open(src + '.gz', 'wb') as b:
                shutil.copyfileobj(a, b)
            os.remove(src)
    for fn in ('config.json',):
        if os.path.exists(os.path.join(GEM5, out, fn)):
            os.remove(os.path.join(GEM5, out, fn))
    shutil.rmtree(os.path.join(GEM5, out, 'fs'), ignore_errors=True)
    return res


def main():
    designs = json.load(open(sys.argv[1]))
    results_path = sys.argv[2]
    jobs = int(sys.argv[3]) if len(sys.argv) > 3 else 8
    done = set()
    if os.path.exists(results_path):
        for line in open(results_path):
            done.add(json.loads(line)['id'])
    todo = [d for d in designs if d['id'] not in done]
    print(f'{len(designs)} designs, {len(todo)} to run', flush=True)
    t0 = time.time()
    with ThreadPoolExecutor(jobs) as ex:
        futs = {}
        for d in todo:
            for b in BENCHES:
                futs[(d['id'], b)] = ex.submit(run_one, d['id'], d['params'], b)
        for i, d in enumerate(todo):
            row = {'id': d['id'], 'params': d['params'], 'cmd_flags': flags(d['params']), 'bench': {}}
            for b in BENCHES:
                row['bench'][b] = futs[(d['id'], b)].result()
            with open(results_path, 'a') as f:
                f.write(json.dumps(row) + '\n')
            print(f'[{i + 1}/{len(todo)}] {d["id"]} ({time.time() - t0:.0f}s)', flush=True)
    print('DONE', flush=True)


if __name__ == '__main__':
    main()
