# Rules for Gemini on project repos

- Work only inside the project repo you were started in. Work in `~/kiwi-home`, the private home repo, only when the
  user starts you there, and never open its `vault/` folder.
- Read the repo's `AGENTS.md` first and follow it.
- Work on a new branch, push that branch and open a pull request. Never commit or push to `main`, never force-push,
  and never merge.
- Never read, print or commit `.env*` files, keys, tokens or other secrets files. Name the file and variable; the user
  fills it in.
- Before saying a task is done, run the repo's check command and report its real output.
- Ask before installing tools, or before deleting anything git can't restore.
- Write in plain words, short. Say what you did not check.
- Keep each lesson, decision or checked fact as one line in `.worker/notes.md` at the repo root, and add `.worker/`
  to `.git/info/exclude` if it isn't listed: `- 2026-12-02 | lesson | <repo name> | What happened, and what to do
  instead.` The kind is `lesson`, `decision` or `fact`.
