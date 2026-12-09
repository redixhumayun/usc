"""Bar chart for the report: MIPS of the 4 report designs on each benchmark, read from submission/*/stats.txt."""
import os, re
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

HERE = os.path.dirname(os.path.abspath(__file__))
DESIGNS = [('iteration1', 'Iteration 1'), ('iteration2', 'Iteration 2'), ('iteration3', 'Iteration 3'), ('iteration4', 'Iteration 4 (best design)')]
BENCHES = ['CCe', 'CRf', 'EM5', 'MC']
COLORS = ['#257de0', '#f47230', '#00b894', '#f2a600']  # validated categorical slots 1-4


def mips(d, b):
    t = open(os.path.join(HERE, 'submission', d, b, 'stats.txt')).read()
    insts = float(re.search(r'^simInsts\s+(\S+)', t, re.M)[1])
    secs = float(re.search(r'^simSeconds\s+(\S+)', t, re.M)[1])
    return insts / (secs * 1e6)


fig, ax = plt.subplots(figsize=(7.2, 3.6), dpi=200)
w = 0.2
for i, ((d, label), c) in enumerate(zip(DESIGNS, COLORS)):
    xs = [j + (i - 1.5) * w for j in range(len(BENCHES))]
    ax.bar(xs, [mips(d, b) for b in BENCHES], width=w - 0.02, color=c, label=label, zorder=2)
ax.set_xticks(range(len(BENCHES)), BENCHES)
ax.set_ylabel('MIPS')
ax.yaxis.grid(True, color='#e6e6e6', zorder=0)
for s in ('top', 'right', 'left'):
    ax.spines[s].set_visible(False)
ax.spines['bottom'].set_color('#9c9c9c')
ax.tick_params(axis='y', length=0, colors='#555555')
ax.tick_params(axis='x', colors='#222222')
ax.legend(ncol=4, frameon=False, loc='upper center', bbox_to_anchor=(0.5, 1.12), fontsize=8.5)
fig.tight_layout()
fig.savefig(os.path.join(HERE, 'mips_chart.png'))
print('wrote mips_chart.png')
