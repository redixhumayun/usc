# CSCI 570 Exam 1 Cheat Sheet Pipeline

Markdown-first workflow for generating a printable 3-column cheat sheet PDF.

## Files

- `exam_1_cheatsheet.md`: source content to edit
- `cheatsheet-template.tex`: Pandoc LaTeX template (compact 3-column layout, includes `tikz` for diagrams and `amsmath` for symbols like `\iff`)
- `exam_1_cheatsheet.pdf`: generated output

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

```bash
pandoc exam_1_cheatsheet.md \
  --from markdown-smart+raw_tex \
  --template cheatsheet-template.tex \
  --pdf-engine=tectonic \
  -o exam_1_cheatsheet.pdf
```

**Note on the `--from` flag**: this is `markdown-smart+raw_tex`, not plain `gfm` or `markdown`.
- `raw_tex` is required so raw LaTeX/TikZ blocks (fenced with ` ```{=latex} ... ``` `) in the `.md` source pass through to the PDF instead of being stripped. `gfm` doesn't support `raw_tex` at all; plain `markdown` does, but only when combined with `-smart`.
- `-smart` disables pandoc's default "smart typography" conversion (straight quotes/apostrophes/`--` into curly Unicode quotes/en-dashes/etc.), which the current font (`lmodern` at 7pt) can't render and silently drops. Without `-smart`, output loses apostrophes, quotes, and dashes.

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

Keep diagrams small (`scale=0.8`-`1`) given the narrow column width in the 3-column layout.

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

## Update Workflow

1. Edit `exam_1_cheatsheet.md` with new/updated lecture content.
2. Keep headings and bullets clean; use raw `{=latex}` fenced blocks only for TikZ diagrams.
3. Re-run the build command above.
4. Review the generated `exam_1_cheatsheet.pdf` for readability in 3 columns, and check the build output for `error` or `missing` (missing-character warnings usually mean an unescaped smart-typography character slipped in, or the `-smart` flag was dropped).

## Notes

- The template uses `multicols*` to force 3 columns, `letter` size, tight margins for cheat-sheet density.
- Minor LaTeX warnings (underfull/overfull boxes) can happen in dense multi-column layouts and usually do not block PDF generation.
