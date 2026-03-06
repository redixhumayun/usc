# CSCI 585 Exam 1 Cheat Sheet Pipeline

This repo includes a Markdown-first workflow for generating a printable 3-column cheat sheet PDF.

## Files

- `exam_1_cheatsheet.md`: source content to edit
- `cheatsheet-template.tex`: Pandoc LaTeX template (forces compact 3-column layout)
- `exam_1_cheatsheet.pdf`: generated output

## Prerequisites (macOS)

Install tools:

```bash
brew install pandoc tectonic
```

Verify:

```bash
pandoc --version
tectonic --version
```

## Build PDF

From this directory (`/Users/zaidhumayun/Desktop/Development.nosync/usc/CSCI-585`), run:

```bash
pandoc exam_1_cheatsheet.md \
  --from gfm \
  --template cheatsheet-template.tex \
  --pdf-engine=tectonic \
  -o exam_1_cheatsheet.pdf
```

## Update Workflow

1. Edit `exam_1_cheatsheet.md` with new/updated lecture content.
2. Keep headings and bullets clean (Pandoc parses these directly).
3. Re-run the build command above.
4. Review the generated `exam_1_cheatsheet.pdf` for readability in 3 columns.

## Notes

- The template uses `multicols*` to force 3 columns.
- Output is `letter` size with tight margins for cheat-sheet density.
- Minor LaTeX warnings (underfull/overfull boxes) can happen in dense multi-column layouts and usually do not block PDF generation.

