# ENGR 492 folder — working conventions

This folder holds course administration material (rosters, grading, correspondence), not a software project. Scripts written here are throwaway utilities for one-off tasks (reading/writing xlsx, csv, docx), not a maintained codebase.

## Python packages

Never install packages globally or into the pyenv/system Python (`pip install <pkg>` with no environment active). Use `uv` instead, which is already installed:

```
uv run --with openpyxl python script.py
uv run --with openpyxl python -c "..."
```

This creates an isolated, ephemeral environment per invocation — cached by `uv`, so repeat runs are fast — without touching global site-packages. Add more `--with <pkg>` flags as needed for other dependencies.

Do not create a persistent `.venv` for this folder unless a real recurring project justifies it. For ad hoc scripts, ephemeral `uv run --with` is preferred over a committed virtual environment.

## Timesheets

Biweekly TA timesheets live in `Timesheets/`, named `Biweekly Timesheet - <M.D>-<M.D>.<YY>.docx` (e.g. `Biweekly Timesheet - 10.8-10.21.26.docx`). The template is Bridget Conley's Word doc. Do not rebuild it from scratch, because that would lose its formatting.

- **Pay period**: two weeks, each running Thursday to Wednesday, with the next period starting the day after the last one ended. Only weekdays get lines (5 per week); weekends are omitted.
- **How to generate**: copy the most recent timesheet with python-docx (`uv run --with python-docx`) and rewrite the existing `w:t` text nodes in place, saving as a new file. Never edit the previous sheet itself. The paragraphs to change:
  - Week headers: `Week 1   (<start> – <end>)` and `Week 2  (<start> – <end>)`
  - One `Date:\t<M/D/YY>\t\t\tHours: N` line per workday, each followed by a blank spacer paragraph. Change only the date and `Hours: N` text nodes so the tabs and run formatting stay intact.
  - The three totals: `Total hours for week one: N`, `Total hours for week two: N`, `Total for week one and two: N`. Recompute these from the daily hours rather than typing them in.
- **Blank template from Bridget**: if Bridget sends a blank timesheet for the period (e.g. `Biweekly Timesheet - November.docx`), fill that in instead of copying the previous sheet, and save it under the usual name, leaving her file untouched. Her template has `Date:` followed by four tabs and `Hours:` on each line, and no date: put the date after the first tab and remove one tab so the line reads `Date:\t<date>\t\tHours: N`, which keeps the Hours column aligned.
- **Holidays/breaks**: before generating, check the official USC academic calendar for days that fall in the period (e.g. Fall Recess Oct 8-9, 2026). Those days get no hours, so delete their Date paragraph and its spacer. Don't list them with 0 hours.
- **Hours**: the usual load is ~10 hrs/week, spread over the workdays (e.g. 1/3/2/2/2). Confirm the target with Zaid each time, since it changes (e.g. 9/week for a period with a break).
- After saving, re-read the new file with python-docx and print its text to check the dates, hours and totals.

## Grading essays

### Grading scale

Confirmed directly from the course instructor (relayed by Zaid):

- **10** = nothing missing
- **9** = solid/default, no significant gap
- **8** = one genuinely significant, specific, named gap
- **7** = reserved only for duplication or genuinely incoherent/disconnected writing

### Rules for applying the scale

- **Be very careful not to repeat past mistakes: if feedback knocks off points, it must be for something significant.** Every score below 10 needs a concrete, specific, named reason tied directly to the actual essay prompt — never a vague or unstated deduction.
- Never deduct for missing citations on essays that are pure personal narrative with no external claims needing attribution.
- Never deduct for citing in-class lecture content informally (e.g. "discussed in class," "the lecture mentioned") — that's not a formal citation requirement, unlike paraphrasing a specific named external reading.
- Never deduct for cosmetic-only issues (a pasted assignment prompt left in the document, a header typo, one stray typo) unless genuinely significant or part of a real pattern.
- Never frame feedback relative to what other students did ("most of the class...") — feedback must stand on the prompt's own terms.
- Don't flag very minor issues in feedback at all if they're not worth a deduction — no backhanded "nitpick" bullets.
- No em dashes anywhere in written feedback or emails.
- Tone should be casual, not exuberant — avoid overly enthusiastic language.
- If AI-use is suspected but there's no real evidence, don't mention it in feedback. If genuine evidence is provided (e.g. an AI-detector screenshot), treat it as real-but-imperfect (detectors have false-positive rates); default to a light, non-accusatory suggestive note only, no score deduction, and don't escalate beyond the student unless explicitly asked to.

### Process

- Before grading a new essay, confirm the actual grading standard/instructions for that specific essay with Zaid rather than assuming the previous essay's standard carries over, and don't build out rubric infrastructure before that's confirmed.
- Read every submission's full text fresh before scoring — never grade from memory of a prior summary or conversation recap. Re-extract and re-read via tool calls each time.
- After drafting scores for a batch, do a self-consistency pass across every student: check that the same kind of gap is scored the same way everywhere, and that no non-10 score lacks a concretely stated reason.
- When asked "are you sure" / "did you actually check again," perform a genuine fresh re-read, not a recall from memory — and be honest if a prior claim wasn't actually re-verified.
- Never extend a correction beyond exactly what was asked, even if it seems logically consistent to apply elsewhere — fix only the specific thing flagged, and check in before doing more.

### Delivery mechanism

- **Community College students**: generate one PDF per student (original submission with an appended feedback page containing the score and bullet-point feedback, via pymupdf — ASCII `-` bullets, not `•`, which renders as `?` in the `helv` font) saved into `Essay N/Grader Feedback/Community College/`, named `Essay N Feedback - <Student Name>.pdf`. These get emailed back as Gmail drafts (subject `ENGR 492 - Essay N Feedback`, body "Hi <first name>, Your feedback on Essay N is attached. Best, Zaid") with the PDF already attached, and Zaid reviews and sends. Attach it with a file reference, not base64: set the attachment content to `sha256:<64-char lowercase hex of the file>:<absolute path>` (get the hash with `shasum -a 256`) and set `filename`. Confirmed working 2026-11-24. Reading the draft back with `get_draft` does not list attachments even when they are there, so don't treat an empty attachment list as a failure; ask Zaid to check in Gmail if in doubt.
- **USC students**: no PDF is generated — feedback is delivered by Zaid manually copy-pasting from the Excel tracker into Brightspace, so `Essay N/Grader Feedback/USC/` stays empty.

### Tracker format

- One Excel workbook per essay: `Essay N/Essay N Grading Tracker.xlsx`, with two sheets — `"Essay N Grades"` (Community College) and `"Essay N Grades - USC"`.
- CC sheet columns: Student Name, Email, Status, Score (out of 10), Feedback Given.
- USC sheet columns: Student Name, Status, Score (out of 10), Feedback Given (no email column — USC students are reached via Brightspace, not email).
- Students who haven't submitted yet still get a row with Status = "Not Submitted" and blank score/feedback, so the full roster stays visible.
- The USC sheet should be ordered to match Brightspace's exact alphabetical-by-last-name display order, for easy manual copy-paste into each student's grade box.
- Formatting: header row bold white text on blue fill (`#4472C4`), centered; data rows top-aligned with wrapped text, 60pt row height; Score cell color-coded — green `#C6EFCE` for 9-10, yellow `#FFEB9C` for 8, orange `#FFD9B3` for 7; entire row grey `#D9D9D9` for "Not Submitted" rows. Keep both sheets' formatting identical.
