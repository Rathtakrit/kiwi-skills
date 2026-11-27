---
name: retro
description: End-of-session review. Finds the user's corrections, failures and repeated tries in this session and proposes up to 5 small fixes to memory, CLAUDE.md, skills or repo rules; nothing changes until the user approves each one. Use when the user types /retro or says "retro", and offer it after a big session. For something broken right now, use find-the-cause.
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

Then read the **Repeat mistakes** list in `~/kiwi-home/config/WORKLOG.md`.

**Done when** the list holds every correction, failure and keeper, and Repeat mistakes is read.

## 2. Keep real lessons only
Each lesson needs evidence from this session. A one-off slip is not a rule, unless it could do serious harm or it's
already on the Repeat mistakes list.

**Done when** every lesson left points to something that happened in this session.

## 3. Sort each lesson
| It's about | It goes in |
|---|---|
| The user | Memory |
| How we work in every session | `~/.claude/CLAUDE.md`. Keep it short: when adding, look for something to remove |
| How a job is done | That job's skill: `~/kiwi-skills` (public, nothing private goes in) or `~/kiwi-home/private-skills` |
| One project | That repo's `AGENTS.md` or `CLAUDE.md`, through a PR |
| A mistake that came back, which a script or test could catch | An automatic check, written by OpenCode, instead of another rule line |

**Done when** every lesson has exactly one home.

## 4. Propose
Give a numbered list of up to 5 changes. Each one shows the exact wording, where it goes, and what happened to
justify it.

## 5. The user decides
The user approves, edits or rejects each one. **Write nothing before that.** Deleting anything git can't bring back
shows the full text first and needs its own clear yes.

## 6. Apply and log
- Save what was approved. Commit each change in the repo it went into, and push only if the user says so.
- Update Repeat mistakes: add a new mistake, or raise its count if it came back. A mistake that keeps returning means
  the last fix didn't work, so say so.
- Report what was applied and what was rejected.
- If the work goes on in a new session, suggest `/handover`.

**Done when** every approved change is saved and committed, Repeat mistakes is current, and the report is given.
