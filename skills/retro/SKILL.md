---
name: retro
description: End-of-session review. Finds the user's corrections, failures and repeated tries in this session and writes each real lesson as a note in the repo's .worker/notes.md, for the wiki to collect. Use when the user types /retro or says "retro", and offer it after a big session. For something broken right now, use find-the-cause.
---

# Retro

_Learn from this session before /clear eats it._

## 1. Look back
Work from this conversation alone. List:
- the user's corrections, in their own words
- what failed or took several tries
- what worked well and should stay the same

For sessions this one started: ask each to write its own steps 1 to 4 to a file, changing nothing, and merge those
files into one list here. Read the files, not long answers in the pane.

Then read the home repo's `wiki/index.md`, if there is one, for lessons already known.

**Done when** the list holds every correction, failure and keeper, and the wiki index is read.

## 2. Keep real lessons only
Each lesson needs evidence from this session. A one-off slip is not a rule, unless it could do serious harm or it's
already in the wiki.

**Done when** every lesson left points to something that happened in this session.

## 3. Write notes
Add each lesson as one line to `.worker/notes.md` at the root of the repo's git repo, creating the file if needed.
Add `.worker/` to `.git/info/exclude` if it isn't listed there. Kind is `lesson`, `decision` or `fact`:

```
- 2026-12-02 | lesson | <repo name> | What happened, and what to do instead.
```

Say what to do, so the line works as a rule. Name the file, command or skill it touches. Redact keys, passwords and
personal details. The home session's `/self-improve` files the notes into the wiki and proposes any skill or
CLAUDE.md change from there.

A lesson that could do serious harm before then (lost data, a leaked secret, money spent) also gets a direct fix:
show the exact wording and where it goes, and change nothing until the user says yes.

**Done when** every lesson is a line in `.worker/notes.md`.

## 4. Report
List the notes written, and any direct fix with what the user decided. If the work goes on in a new session, suggest
`/handover`.
