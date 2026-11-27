---
name: lean
description: Cut what the reader doesn't need (repeats, filler, facts already kept somewhere else, files or code with no job) and keep every fact. Use whenever Claude writes or updates notes (memory, the work log, CLAUDE.md, issues, PR text, Doc notes), plans, briefs, chat answers, a project setup or a worker brief, when reviewing code, and as a pass over an existing file ("/lean <file>", "make this leaner", "cut the duplicates"). For grammar, use grammar-check; for work against its brief, brief-compliance-check.
---

# Lean

_Every line pays rent or moves out._

Lean cuts repeats, filler and extras, in lines, files and code. It never cuts a fact.

**Done when** every line passes both tests below and nothing on the Never cut list is gone.

## Two tests
Ask these of every line, file or block of code:
1. **Would the reader do anything differently without it?** If not, cut it.
2. **Is it already written somewhere this reader will look?** If so, point to that place instead of copying it.

The reader is whoever reads it next: the user, a fresh Claude session, OpenCode or the night shift. Copying is right
only when the reader can't follow a pointer. The night shift sees only its own repo, and a worker brief has to work
on its own.

## The reader sets the style
- **The user reads it** (chat, PR descriptions, issue titles, Doc notes): plain words and full sentences, as the
  profile asks. Short, but complete. unslop's rules apply too: read `~/kiwi-skills/skills/unslop/SKILL.md` once per
  session, since only the user can start that skill.
- **Only Claude or a worker reads it** (work log, memory, worker briefs): compact is fine. Use short phrases, tables
  and `file:line` instead of quoting, but keep every fact.
- **An agent follows it** (skills, CLAUDE.md, AGENTS.md): load writing-for-agents too. It decides where each piece
  goes; the two tests and Never cut still apply.

## Never cut
- The user's own words (story text, quotes, raw answers). Copy them exactly.
- Numbers, dates, names, paths, URLs, commands, versions and error text.
- The **why** behind a rule. A rule without its reason gets broken or applied too widely. Memory files keep their
  **Why** and **How to apply** lines.
- What was **not checked**, and the risks. Short reports tend to drop these first.
- Safety rules (secrets, ask-first, deleting) and anything the user asked for.
- In code: checks on outside input, error handling that prevents data loss, security, accessibility, and a test for
  risky logic.

## Notes (memory, work log, CLAUDE.md, issues, PR text)
- Before adding a fact, find where it already lives (`grep -ri` the memory folders, the log and the CLAUDE.md files).
  Update it there instead of adding a second copy.
- Keep the current state, not the story of how it got there. **Now** and **Open tasks** hold only what is true today.
  A History entry gives the result and the lesson in one or two lines, not every step.
- A lesson that still applies goes to its home (a skill, a memory, a CLAUDE.md), not only into History.
- Replace a long explanation with a link to the file, issue or commit that holds it.

## Plans and briefs
- Open with the decision or the first step, not the request read back.
- Leave out options you won't take. Recommend one, with a one-line reason.
- Keep only steps that change what someone does. Drop "make sure to" and steps any worker would do anyway.
- Name each thing once and keep that name throughout.

## Answers to the user
Follow the profile's Talking, Summaries and Links lines; they are the home for this. List only the sources the answer
relies on.

## Setting up a project
Every file, folder, package and setting needs a job today, or it doesn't get made.
- Use the tools' defaults. Write config only for a setting that differs from the default.
- One rules file per repo: `AGENTS.md`, which OpenCode and the night shift read. `CLAUDE.md` holds `@AGENTS.md` plus
  only the lines just for Claude.
- README: what it is and how to run it, in a few lines. No template sections, badges, CONTRIBUTING or CHANGELOG
  nobody asked for.
- No empty folders, placeholder or example files, or scripts and packages "for later".
- A brief records the decisions, not the interview. Issues link to the brief's section and copy only what the worker
  must act on.
- When setup is done, list each file made and its job in one line. Delete any file without a job.

## Code
Claude writes no code (see `~/.claude/CLAUDE.md`), so these rules go into worker briefs and code reviews.
- Use the first option that works: (1) can the code be avoided entirely, (2) does it already exist in this codebase,
  (3) is it built into the language or platform, (4) does an installed library do it, (5) only then write the smallest
  new code.
- No "for later" code, meaning no options, wrappers, layers or settings nobody asked for. Removing code beats adding
  it. Keep the existing structure.
- Keep the solution small but finish the whole job, including the callers, tests and config the change affects.
- Comments say why, in one line. A known shortcut gets `shortcut: <limit>, <when to upgrade>`.
- In a review, lean findings (dead code, duplicate helpers, packages nobody needs) come after bugs and risks.

## Lean pass on an existing file
For "/lean <file>" or "make this leaner". Files read at every session start (the work log, CLAUDE.md, memory) are
the best targets: their cost repeats every session, while trimming one chat reply saves very little.
1. Read the whole file. If it's linked into `~/.claude`, edit the real file the link points to (see that repo's
   CLAUDE.md or AGENTS.md).
2. Before changing anything, list the proposed cuts in a table: Where | Cut / Merge / Move / Point to | Why. Flag any
   cut that removes a fact kept nowhere else. Moving text word for word into a file that isn't read at session start
   (an archive) counts as keeping it.
3. Change nothing until the user approves. Text git can't bring back follows the delete rule in `~/.claude/CLAUDE.md`.
4. After the edit, check nothing was lost. Every path, URL, number, date and command in the old text must still
   appear in the new text, or in the place it now points to. A throwaway script in the scratchpad can compare them.
   Report the sizes before and after.

**Done when** the approved cuts are in, every fact from the old text is accounted for, and both sizes are reported.
