"""Analysis helpers. usage: python3 analyze.py top [N] | sens <center-id> | fails"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import load, fmt, did, ORDER, BENCHES


def by_id():
    return {r['id']: r for r in load()}


def top(n=15, rows=None):
    rows = [r for r in (rows or load()) if r['ok']]
    rows.sort(key=lambda r: -r['overall'])
    print(f"{'overall':>8} | {'CCe':>7} {'CRf':>7} {'EM5':>7} {'MC':>7} | area trans | id")
    for r in rows[:n]:
        print(fmt(r))


def sens(center_id):
    """One-at-a-time sensitivity: every successful design differing from centre in exactly one knob
    (or in all four widths together)."""
    rows = load()
    c = next(r for r in rows if r['id'] == center_id)
    cp = c['params']
    print(f"centre: {c['overall']:.1f}  ({c['area']:.1f} mm2)")
    groups = {}
    for r in rows:
        diff = [k for k in ORDER if r['params'][k] != cp[k]]
        if not diff:
            continue
        if diff == ['lq', 'sq']:
            key = 'lsq(lq=sq)'
        elif set(diff) <= {'fetch', 'decode', 'issue', 'commit'} and len(diff) == 4 and \
                len({r['params'][k] for k in diff}) == 1:
            key = 'all widths'
        elif len(diff) == 1:
            key = diff[0]
        else:
            continue
        groups.setdefault(key, []).append(r)
    for key, rs in groups.items():
        k0 = 'lq' if key.startswith('lsq') else 'fetch' if key == 'all widths' else key
        rs.sort(key=lambda r: r['params'][k0])
        cells = []
        for r in rs:
            v = r['params'][k0]
            if r['ok']:
                d = 100 * (r['overall'] / c['overall'] - 1)
                b = r['bench']
                cells.append(f"{v}: {r['overall']:.0f} ({d:+.1f}%) [" +
                             "/".join(f"{b[x]['mips']:.0f}" for x in BENCHES) + f"] {r['area']:.1f}mm2")
            else:
                err = next((r['bench'][x].get('err', '') for x in BENCHES if r['bench'][x].get('rc')), '')
                cells.append(f"{v}: CRASH ({err[:60]})")
        print(f"\n{key} (centre={cp[k0]}):")
        for cl in cells:
            print("   " + cl)


def fails():
    for r in load():
        if not r['ok']:
            errs = {x: r['bench'][x].get('err', '')[:120] for x in BENCHES if r['bench'][x].get('rc')}
            print(r['id'], errs)


if __name__ == '__main__':
    cmd = sys.argv[1]
    if cmd == 'top':
        top(int(sys.argv[2]) if len(sys.argv) > 2 else 15)
    elif cmd == 'sens':
        sens(sys.argv[2])
    elif cmd == 'fails':
        fails()
