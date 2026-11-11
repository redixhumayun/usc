# CSCI 567 Cheat Sheet Pipeline

Markdown-first workflow for a printable 3-column cheat sheet PDF. Same setup as the CSCI 570 pipeline.

## Files

- `exam_1_cheatsheet.md`: source content to edit
- `cheatsheet-template.tex`: Pandoc LaTeX template (7pt body, `\small` headings, 3-column layout, letter size, tight margins)
- `exam_1_cheatsheet.pdf`: generated output

The template includes `tikz` for diagrams and `amsmath` for math.

## Prerequisites (macOS)

```bash
brew install pandoc tectonic
```

## Build PDF

From this directory (`/Users/zaidhumayun/Desktop/Development.nosync/usc/CSCI-567`):

```bash
pandoc exam_1_cheatsheet.md \
  --from markdown-smart+raw_tex \
  --template cheatsheet-template.tex \
  --pdf-engine=tectonic \
  -o exam_1_cheatsheet.pdf
```

If `tectonic` is not installed (or pandoc is an older 2.x that emits `\hypertarget` and fails with "Undefined control sequence"), use `--from markdown-smart-auto_identifiers+raw_tex --pdf-engine=xelatex`.

Notes on the `--from` flag:
- `raw_tex` lets raw LaTeX/TikZ blocks (fenced with ` ```{=latex} ... ``` `) pass through.
- `-smart` turns off smart typography so apostrophes, quotes and dashes are not converted to Unicode characters that the small fonts drop. Use `--` instead of a literal em-dash.

## Writing rules (from the 570 pipeline)

- No markdown pipe tables: pandoc turns them into `longtable`, which breaks inside `multicols`. Use a raw `{=latex}` block with a plain `tabular`.
- Keep headings plain text (no `$...$`), since inline math in a heading breaks the build.
- Math goes in `$...$`. Only `amsmath` is loaded: use `\mathbf 1` for the indicator, not `\mathbb` (needs `amssymb`). Avoid literal Unicode math symbols; write `$\lambda$`, `$\ge$`, etc.
- Keep diagrams small (`scale=0.6` to `1`).
