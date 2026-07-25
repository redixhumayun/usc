# CSCI 570 Cheat Sheet Pipeline

Markdown-first workflow for generating printable 3-column cheat sheet PDFs. There are two independent cheat sheets, one per exam, each with its own source file, template, and output — building one never touches the other.

## Files

**Exam 1** (stable matching, asymptotics, graphs, greedy, heaps, amortized analysis, shortest paths, MST, master theorem):
- `exam_1_cheatsheet.md`: source content to edit
- `cheatsheet-template.tex`: Pandoc LaTeX template (7pt body, `\small` headings, 3-column layout)
- `exam_1_cheatsheet.pdf`: generated output

**Exam 2** (dynamic programming, network flow):
- `exam_2_cheatsheet.md`: source content to edit
- `cheatsheet-template-2.tex`: Pandoc LaTeX template (8pt body, 11pt/9.5pt headings, otherwise same 3-column layout as exam 1's template)
- `exam_2_cheatsheet.pdf`: generated output

Both templates include `tikz` for diagrams and `amsmath` for symbols like `\iff`.

## Prerequisites (macOS)

```bash
brew install pandoc tectonic
```

Verify:

```bash
pandoc --version
tectonic --version
```

`tectonic` auto-fetches individual LaTeX packages (e.g. `tikz`) on demand from its bundle the first time they're used — no manual LaTeX package installation needed beyond the two brew packages above.

## Build PDF

From this directory (`/Users/zaidhumayun/Desktop/Development.nosync/usc/CSCI 570`), run:

**Exam 1:**

```bash
pandoc exam_1_cheatsheet.md \
  --from markdown-smart+raw_tex \
  --template cheatsheet-template.tex \
  --pdf-engine=tectonic \
  -o exam_1_cheatsheet.pdf
```

**Exam 2:**

```bash
pandoc exam_2_cheatsheet.md \
  --from markdown-smart+raw_tex \
  --template cheatsheet-template-2.tex \
  --pdf-engine=tectonic \
  -o exam_2_cheatsheet.pdf
```

**Note on the `--from` flag**: this is `markdown-smart+raw_tex`, not plain `gfm` or `markdown`.
- `raw_tex` is required so raw LaTeX/TikZ blocks (fenced with ` ```{=latex} ... ``` `) in the `.md` source pass through to the PDF instead of being stripped. `gfm` doesn't support `raw_tex` at all; plain `markdown` does, but only when combined with `-smart`.
- `-smart` disables pandoc's default "smart typography" conversion (straight quotes/apostrophes/`--` into curly Unicode quotes/en-dashes/etc.), which the small cheat-sheet fonts can't render and silently drop. Without `-smart`, output loses apostrophes, quotes, and dashes. For the same reason, avoid literal Unicode em-dashes (`—`) in the markdown source — use `--` instead (stays literal since smart typography is off).

## Adding a diagram

Diagrams use TikZ, embedded as a raw LaTeX block directly in the markdown:

````markdown
```{=latex}
\begin{center}
\begin{tikzpicture}[scale=0.85, every node/.style={circle,fill=black,inner sep=1.2pt}]
  \node[label=left:$a$] (a) at (0,0) {};
  \node[label=right:$b$] (b) at (1.5,0) {};
  \draw[thick] (a) -- (b);
\end{tikzpicture}
\end{center}
```
````

Keep diagrams small (`scale=0.6`-`1` depending on label count) given the narrow column width in the 3-column layout. Give labels their own vertical space — cramming multiple labels at the same height (or same position as a node) is the most common cause of overlapping/garbled text in the rendered diagram.

## Adding a table

**Don't use markdown pipe tables** (`| a | b |`) — pandoc converts those to a `longtable` environment, which errors with "not in 1-column mode" inside `multicols`. Instead, write a plain `tabular` as a raw LaTeX block:

````markdown
```{=latex}
\begin{center}
\small
\begin{tabular}{lcc}
\textbf{Col1} & \textbf{Col2} & \textbf{Col3} \\
\hline
row & $O(1)$ & $O(\log n)$ \\
\end{tabular}
\end{center}
```
````

Keep column headers/content short (a word or two) — a `lcc`/`lcl`/`lll` table with verbose headers easily overflows a one-third-page column width and triggers an "Overfull \hbox" warning. Drop to `\scriptsize` instead of `\small` if a table still doesn't fit.

## Update Workflow

1. Edit `exam_1_cheatsheet.md` or `exam_2_cheatsheet.md` with new/updated content.
2. Keep headings and bullets clean; use raw `{=latex}` fenced blocks only for TikZ diagrams and tables.
3. Re-run the corresponding build command above.
4. Review the generated PDF for readability in 3 columns, and check the build output for `error` or `missing` (missing-character warnings usually mean an unescaped smart-typography character slipped in — e.g. a literal `—`, or the `-smart` flag was dropped).
5. To sanity-check rendering without opening a PDF viewer, rasterize to PNG and inspect directly: `pdftoppm -png -r 200 exam_2_cheatsheet.pdf /tmp/render && open /tmp/render-1.png` (swap in the exam 1 filename as needed).

## Notes

- Both templates use `multicols*` to force 3 columns, `letter` size, tight margins for cheat-sheet density.
- Minor LaTeX warnings (underfull/overfull boxes) can happen in dense multi-column layouts and usually do not block PDF generation. An underfull hbox is cosmetic (a loosely-spaced line) and safe to ignore; an overfull hbox usually means content (a table or diagram) is too wide for the column and needs shortening.
- A heading containing inline math (e.g. `## Residual Graph $G_f$`) breaks the build with an "Undefined control sequence" error on `\texorpdfstring`, since that pandoc-generated command requires the `hyperref` package, which these templates don't load. Keep headings plain text (no `$...$`).
- `cheatsheet-template-2.tex` is a standalone copy, not a shared include — font-size or heading tweaks made to one template do not affect the other.
