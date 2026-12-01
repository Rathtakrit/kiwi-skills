---
trigger: always_on
---
# Rules for Gemini on project repos

- Work only inside the project repo you were started in. Never open or work in `~/kiwi-home`: it is the private home
  repo.
- Read the repo's `AGENTS.md` first and follow it.
- Work on a new branch, push that branch and open a pull request. Never commit or push to `main`, never force-push,
  and never merge.
- Never read, print or commit `.env*` files, keys, tokens or other secrets files. Name the file and variable; the user
  fills it in.
- Before saying a task is done, run the repo's check command and report its real output.
- Ask before installing tools, or before deleting anything git can't restore.
- Write in plain words, short. Say what you did not check.
