---
name: brief-compliance-check
description: Check finished work against the brief it was made from (a course assignment, a kickoff brief in docs/briefs/, an OpenCode worker brief, a night issue, a client or teacher request, a spec). Reads the real output in full, ticks every requirement, limit and deliverable, hunts for errors the brief implies, and reports a Meets table and a Problem → Fix table. Use before handing over or submitting anything, and when the user asks "does this match the brief?". For a night PR against its issue, use the night-pr-reviewer agent (this skill is its checklist); for debugging, find-the-cause; for grammar, grammar-check.
---

# Brief compliance check

_The summary says done. The PDF may disagree._

The question is always: does what was made do what the brief asked, and is it right? Scripts and worker summaries can't answer that.

## 1. Find every brief
- The main brief (assignment file, `docs/briefs/*.md`, the worker brief, the issue, the user's message).
- Anything it points to (rubric, AGENTS.md, a style guide), and any decision the user made later in the session.
  Later decisions override the brief.

**Done when** every brief and every later decision is named.

## 2. Turn the brief into a checklist
One line per item, in the brief's own words:
- **Musts:** content, sections, questions to answer, features.
- **Limits:** pages, slides, words, size, time, budget, deadline.
- **Deliverables and format:** file types, names, where they go, front page or credits.
- **Don'ts** and **done-means** lines.
- **Implied quality:** "good illustrations", "safe", "accessible" become a concrete test you write down.

**Done when** every Must, Limit, Deliverable, Don't and done-means line is on the list, and each implied quality has a
written test.

## 3. Get the real output and read all of it
Never judge from a summary, a log or a done file.
- PDF: `python -c "import fitz;[print(p.get_text()) for p in fitz.open('f.pdf')]"` (pymupdf).
- DOCX: `textutil -convert txt -stdout f.docx` on the Mac (or python-docx).
- PPTX: python-pptx, printing each slide's text **and its notes**.
- Code: `git diff` against the base, plus running it.
- A site: the page at the address the user will open.

If it's long, read it in parts, but read all of it. Doubt the way you read it before you trust the result: when a
check fails or looks too clean, suspect the reading method (a stale file, a cached page, a wrong address) before the
work.

**Done when** all of the real output is read and the reading method itself has been checked.

## 4. Mark each checklist line
Met / Partly / Missing / Wrong, each with the evidence (page, slide, file:line).

**Done when** every line has a mark and evidence.

## 5. Hunt for errors the brief implies
These are what self-reviews miss:
- **Consistency:** the same number has the same value everywhere (summary, tables, figures, slides, conclusion).
- **Stale references:** "see Section 5", tables of contents and mapping tables that were written before the rest
  changed.
- **Logic:** costs or counts that can't be true given the stated assumptions; claims stronger than the evidence.
- **Technical correctness:** check worked examples yourself (formulas, code, G-code, units).
- **Sources:** each citation supports the sentence it's attached to (and that it exists: look it up, e.g. Crossref for papers), not just a
  nearby one. Two slipped past a handover read on 2026-11-09.
- **Internal checklists** (objective maps, requirement ticks) that leaked into the deliverable when the brief didn't
  ask for them.
- **Images at real size:** compute pixels per displayed inch. A small render hides blur.

**Done when** every item above is checked against the output.

## 6. Report
Open with one bold verdict line. Then two tables:
1. **Meets the brief:** the checklist, grouped, short.
2. **Problems to fix:** `# | Problem | Fix`, most serious first. Each fix is specific enough to paste into a worker
   brief.

Change nothing until the user decides. Fixes go to the worker (OpenCode), not to Claude's own edits.

**Done when** the verdict and both tables are given and nothing is changed.
