"""Python re-implementation of estimator_v3_F26.xlsx (transistor count + area).

Validated against the spreadsheet's cached values for its default config.
Budget: <= 450e6 transistors, <= 45 mm^2 (lambda = 16 nm -> 1 lambda^2 = 2.56e-10 mm^2).
"""
from math import ceil, log2

TRANS_BUDGET = 450e6
AREA_BUDGET_MM2 = 45.0
LAMBDA2_TO_MM2 = (16e-6) ** 2  # 16 nm in mm, squared

# Basic Assumptions sheet
SRAM_T, RD_T, WR_T = 4, 1, 2
CELL_W, CELL_H, WIRE = 32, 24, 8
LOG_DENS = (0.0005209 + 0.00070331) / 2
SIZE = dict(fetch=32.5e6, decode=30e6, issue=40e6, wb=20e6, commit=22e6,
            ialu=75988500, imul=151977000, fpalu=100e6, fpmul=175e6, lsu=150e6)
NREG, REGBITS, ADDR, WORD, LINE = 256, 32, 32, 32, 64
RUU = 32  # ruu:size, fixed (not an allowed knob)
ITLB_SET, ITLB_ASS, DTLB_SET, DTLB_ASS, PAGE = 16, 4, 32, 4, 4096

DEFAULT = dict(fetch=4, decode=4, issue=4, commit=4, bimod=1024, btb=128, btb_tag=10,
               lsq=64, ialu=2, imul=1, fpalu=2, fpmul=1, memport=2,
               l1d_kb=32, l1d_assoc=4, l1i_kb=16, l1i_assoc=2, l2_kb=1024, l2_assoc=8)


def _cell(bits, r, w):
    t = bits * (SRAM_T + WR_T * w + RD_T * r)
    a = bits * (CELL_H + (r + w) * WIRE) * (CELL_W + (r + 2 * w) * WIRE)
    return t, a


def _cache_bits(kb, assoc):
    sets = kb * 1024 // (LINE * assoc)
    assert sets >= 1 and sets & (sets - 1) == 0, f"sets={sets} not a power of 2"
    data = sets * LINE * assoc * 8
    tag = (ADDR + ceil(log2(assoc)) - (log2(sets) + log2(LINE / 8))) * sets * assoc
    return data + tag


def estimate(**kw):
    p = {**DEFAULT, **kw}
    F, nI, nIM, nF, nFM, nM = p['fetch'], p['ialu'], p['imul'], p['fpalu'], p['fpmul'], p['memport']
    units = nI + nIM + nF + nFM + nM
    parts = {}
    # bimodal predictor table (bits = 2 * entries), ports = fetch width
    parts['bpred'] = _cell(2 * p['bimod'], F, F)
    parts['int_reg'] = _cell(NREG * REGBITS, (nI + nIM) * 2 + nM * 2, F)
    parts['fp_reg'] = _cell(NREG * REGBITS, (nF + nFM) * 2 + nM, F)
    parts['lsq'] = _cell((ceil(log2(RUU)) + 3 + ADDR + WORD) * p['lsq'], nM * 2 + F, units)
    ip = ceil(F * 4 / LINE)
    itlb = ((ADDR - 12) + (ADDR - 12 - log2(ITLB_SET))) * ITLB_ASS * ITLB_SET
    dtlb = ((ADDR - 12) + (ADDR - 12 - log2(DTLB_SET))) * DTLB_ASS * DTLB_SET
    parts['itlb'] = _cell(itlb, ip, ip)
    parts['dtlb'] = _cell(dtlb, nM, nM)
    parts['l1i'] = _cell(_cache_bits(p['l1i_kb'], p['l1i_assoc']), ip, ip)
    parts['l1d'] = _cell(_cache_bits(p['l1d_kb'], p['l1d_assoc']), nM, nM)
    parts['l2'] = _cell(_cache_bits(p['l2_kb'], p['l2_assoc']), nM, nM)
    logic = {'fetch': F, 'decode': p['decode'], 'issue': p['issue'], 'commit': p['commit'],
             'wb': units, 'ialu': nI, 'imul': nIM, 'fpalu': nF, 'fpmul': nFM, 'lsu': nM}
    for k, n in logic.items():
        parts[k] = (n * SIZE[k] * LOG_DENS, n * SIZE[k])
    # BTB: transistors use tag bits; area uses a fixed 21.5x cell-width multiplier
    btb_t = p['btb'] * (p['btb_tag'] + 32 + 1) * (SRAM_T + WR_T * F + RD_T * F)
    btb_a = p['btb'] * (CELL_H + 2 * F * WIRE) * (CELL_W + 3 * F * WIRE) * 21.5
    parts['btb'] = (btb_t, btb_a)
    T = sum(t for t, _ in parts.values())
    A = sum(a for _, a in parts.values()) * LAMBDA2_TO_MM2
    return dict(trans=T, area_mm2=A, ok=T <= TRANS_BUDGET and A <= AREA_BUDGET_MM2,
                parts={k: (t, a * LAMBDA2_TO_MM2) for k, (t, a) in parts.items()})


if __name__ == '__main__':
    r = estimate()
    print(f"default: {r['trans']:.5f} transistors (sheet 92686595.72817), "
          f"{r['area_mm2'] / LAMBDA2_TO_MM2:.0f} lambda^2 (sheet 42885132176), {r['area_mm2']:.3f} mm^2")
