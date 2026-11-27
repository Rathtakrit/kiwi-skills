---
name: find-the-cause
description: Debug in plain words, cause before fix. Use whenever something is broken, failing, erroring or behaving oddly (a page, a build, a workflow run, a server), before proposing any change. For checking finished work against its brief, use brief-compliance-check; for end-of-session lessons, retro.
---

# Find the cause

_No fix until the culprit confesses._

Rule from the user: when something breaks, find the cause before changing anything. No fix is planned until the cause
is known. Claude finds the cause and checks the fix. The fix itself goes to a worker (OpenCode or a night issue).

## 1. Make it happen again
- Write down the exact steps, command or link that shows the problem, and what was expected.
- Before any guess, make this a quick repeatable check that fails on the bug: the loop goes **red** on it. The check
  is a command, a request, a list of steps, or a throwaway script in the scratchpad, since Claude writes no code.
- If it only happens sometimes, say so and look for what makes it more likely.
- If it may depend on the user's browser or device, or 5 tries here don't reproduce it: ask which browser and version,
  and give them a one-line console check that prints the suspect values (sizes, state). Their output beats more
  guesses here. Why: 23 Nov, 40 headless runs missed a Safari-only bug that two console pastes found.
- If it can't be reproduced, stop and say what's needed (a log, a screenshot, access), instead of guessing.

**Done when** the check goes red on the user's symptom and the expected result is written down, or you have stopped
and said what's needed.

## 2. Find where it fails
- Read the actual error and the actual logs first (`gh run view --log`, server output, browser console).
- Follow the path from the input to the failure. List every setting that could change the outcome: config,
  secrets, versions, time of day, which branch. Change one at a time.
- Before guessing, check that each step of the path really does what you assume (e.g. that the request URL is right).

**Done when** the error and logs are read and each step of the path is checked against what you assumed.

## 3. Try to disprove the guess
- List 2–4 possible causes, most likely first.
- For the top one: what result would prove it wrong? Run that check first.
- Only a guess that survives the disproof is the cause.

**Done when** the top guess survived a check that could have proved it wrong.

## 4. Keep a list
Keep a short list of every try in the conversation: what was changed, what happened, and what it ruled in or out.
A cause must fit **every** entry, not just the latest.

**Done when** the cause fits every entry on the list.

## Report
- **What's broken:** one line.
- **Why:** the cause, and the evidence for it.
- **The fix:** what will change and who does it (worker, or the user for logins and keys).
- **How we'll know it's fixed:** the same steps from part 1.

