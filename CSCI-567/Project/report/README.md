# CSCI 567 final report (D-BAT)

- `main.tex`: preamble, title and authors. It inputs `sections/*.tex` (one file per report section plus the appendix).
- `neurips_2025.sty`: the official NeurIPS style, used with the `[preprint]` option (single column, 10pt, no line numbers).
- `figures/`: Series 2 figures extracted from Aditeya's notes, and Series 1 samples from the outline doc.
- `references.bib`: bibliography (natbib/plainnat).

Red boxes and [TODO] notes are drafting aids. Set `\showtodosfalse` in `main.tex` to hide them and check the real
page count. The limit is 4 pages before References.

Build locally: `tectonic -X compile main.tex`
Overleaf: upload this whole folder (zip it) and compile with pdfLaTeX.
