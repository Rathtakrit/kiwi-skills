---
name: handover
description: Write a handover note so a fresh session can pick up this work. It goes to the project's .worker/handover.md.
argument-hint: "What will the next session be used for?"
disable-model-invocation: true
---

Write a handover note summarising the current conversation so a fresh agent can continue the work. Save it to
`.worker/handover.md` at the root of the project's git repo (outside a repo, in the current folder), replacing any
older note. Add `.worker/` to `.git/info/exclude` if it isn't listed there. End your reply with the note's full path
on its own line, so the user can paste it into the next session.

Include a "suggested skills" section in the note, naming which skills the next agent should load with the Skill tool.

Do not duplicate content already kept elsewhere (briefs, the work log, issues, PRs, commits, diffs). Reference them
by path or URL instead.

Redact any sensitive information, such as API keys, passwords, or personally identifiable information.

If the user passed arguments, treat them as a description of what the next session will focus on and tailor the note
accordingly.
