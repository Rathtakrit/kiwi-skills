# Rules for editing kiwi-skills

**This repo is public.** Write and edit everything here with the writing-for-agents skill. Claude writes the
instruction files; a script goes to a worker, like any other code.

## Keep it public-safe
- Add only generic skills. Private project names, machine names, addresses, paths under a home folder other than `~`,
  key names, emails and anything about a person stay out. A skill that needs them lives in `~/kiwi-home/private-skills/`.
- Before every push, scan what is committed:
  `d=$(mktemp -d) && git -C ~/kiwi-skills archive HEAD | tar -x -C "$d" && ~/kiwi-home/tools/scan-public/scan-public.sh "$d"`
  It must print `OK`; a `FAIL` line stops the push. It matches known strings only, so also read
  `git log -p origin/main..HEAD`, messages included.
- Commits use the GitHub no-reply address set in this repo's git config.
- A lesson that names a private project goes in the private work log, not into a skill here.

## Layout
- One folder per skill under `skills/<name>/` with a `SKILL.md`. `name` in the frontmatter matches the folder name.
- Every skill has a row in README.md. Add a new one to `~/.claude/skills` with a link.
- A copied skill keeps its author's text and voice (no tagline added), and its folder gets `SOURCE.md` (source,
  commit, licence, what changed) and the author's `LICENSE`.
- `gemini/` holds the Antigravity CLI (`agy`) setup script and its rules.

## House style
- **Description:** main use first, then the phrases that should start the skill (one per distinct case), then
  "For X, use Y" pointers to every skill it could be confused with.
- **Body:** the title, one tagline line in italics (the humour lives there and in names), then short steps in plain
  words, each ending on a bold "**Done when** …" that is checkable and exhaustive. Instructions stay literal.
- Say what to do. Hard safety lines (secrets, deleting, ask-first, force-push, merges) stay as "never".
- Point to a rules file or another skill instead of repeating it. A template that gets pasted into a worker brief, an
  issue or a PR stays self-contained: workers can't follow those pointers.
- **Type-only** (`disable-model-invocation: true`): for a skill only the user starts. Its description is one line for
  the user.
- Frontmatter must parse as YAML: quote a description that holds ": " or " #".

## Git
- Commit each working change with a clear message. Never force-push.
- Commit on `main`; don't branch here. `~/.claude` links to this folder, so switching branches swaps the live skills.
