# kiwi-skills

Agent skills for Claude Code and Antigravity CLI (`agy`). A skill is a folder with a `SKILL.md` file that the agent
loads when a task matches it.

_One joke per skill, zero in the instructions._

| Skill | What it does | Who starts it | Source |
|---|---|---|---|
| [find-the-cause](skills/find-the-cause/SKILL.md) | Debug in plain words, cause before fix | Claude | own |
| [lean](skills/lean/SKILL.md) | Cut repeats, filler and extra code while keeping every fact | Claude | own |
| [retro](skills/retro/SKILL.md) | Review a session and write each lesson as a note in `.worker/notes.md` | Claude or you | own |
| [brief-compliance-check](skills/brief-compliance-check/SKILL.md) | Check finished work against its brief | Claude | own |
| [grammar-check](skills/grammar-check/SKILL.md) | Grammar, logic and flow fixes without rewriting | Claude | [phuryn/pm-skills](https://github.com/phuryn/pm-skills), MIT |
| [writing-for-agents](skills/writing-for-agents/SKILL.md) | Write skills, CLAUDE.md and AGENTS.md that agents follow the same way every run | Claude | [mattpocock/skills](https://github.com/mattpocock/skills), MIT |
| [onboarding-and-teaching](skills/onboarding-and-teaching/SKILL.md) | How a game teaches its mechanics | Claude | [rondorkerin/gamestack](https://github.com/rondorkerin/gamestack), MIT |
| [why](skills/why/SKILL.md) | A cited answer to why something is the way it is | You | [backnotprop/pstack](https://github.com/backnotprop/pstack), MIT |
| [unslop](skills/unslop/SKILL.md) | Cut AI tells from writing | You | pstack, MIT |
| [bro](skills/bro/SKILL.md) | Say the last reply again in plain words | You | pstack, MIT |
| [ketchup](skills/ketchup/SKILL.md) | Catch up on a chat and every decision waiting on you | You | pstack, MIT |
| [sharpen](skills/sharpen/SKILL.md) | Make a task deeper, not bigger, then rewrite the prompt | You | pstack, MIT |
| [handover](skills/handover/SKILL.md) | A handover note for the next session, plus its lessons in `.worker/notes.md` | You | Matt Pocock's handoff, MIT |

"You" means a type-only skill: in Claude Code it runs only when you type its name, such as `/ketchup`. Other agents
may load it on their own.

Some skills mention things only the author has: a work log in a private home repo (`~/kiwi-home`), OpenCode workers
and an overnight "night shift". Point those lines at your own setup.

## Install for Claude Code

```bash
git clone https://github.com/Rathtakrit/kiwi-skills ~/kiwi-skills
mkdir -p ~/.claude/skills
for d in ~/kiwi-skills/skills/*/; do ln -s "${d%/}" ~/.claude/skills/; done
```

Update with `git -C ~/kiwi-skills pull`.

## Install or update for Antigravity CLI (`agy`)

```bash
curl -fsSL https://raw.githubusercontent.com/Rathtakrit/kiwi-skills/main/gemini/setup.sh | bash
```

[gemini/setup.sh](gemini/setup.sh) works on macOS and Linux and needs `git`. It:

- clones this repo into `~/kiwi-skills`, or updates it
- links each skill into `~/.gemini/config/skills/`
- links [the rules](gemini/kiwi-skills-rules.md) as `~/.gemini/GEMINI.md`, or tells you to add them by hand if you already have one
- leaves your files and links alone and removes old links from this setup

It no longer edits `~/.gemini/settings.json`. `agy` reads each repo's `AGENTS.md` and `GEMINI.md` by default.

Run it again to update. `bash ~/kiwi-skills/gemini/setup.sh --dry-run` only prints what it would do.

## Licences
Each copied skill keeps its author's licence in its folder (`LICENSE`), with `SOURCE.md` naming the source and what
changed. No licence has been chosen yet for the skills marked "own".
