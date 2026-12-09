# Skills

Custom Claude Code skills. Each folder holds one skill, with its instructions in `SKILL.md`.

| Skill | What it does | How it runs |
|---|---|---|
| [onboard-contributor](onboard-contributor/SKILL.md) | Explains a codebase to a new contributor: what it does, the stack, a map of the code, one traced request path, setup and test commands, and where to start. Takes an optional focus path, feature, or question. | Claude picks it up from phrases like "onboard me" or "explain this repo", or you run `/onboard-contributor [focus]`. Ships with [`scripts/inventory.sh`](onboard-contributor/scripts/inventory.sh), a read-only repo sizing script. |
| [socratic-tutor](socratic-tutor/SKILL.md) | Teaches a topic by questioning. Runs a diagnostic, tracks subskills on a 0 to 5 skill map, uses spaced review, and ends with a final assessment. In a repo dedicated to the topic, such as `learn-c`, it builds a `CHEATSHEET.md` from what the user has shown they understand. | Claude picks it up from "teach me", "tutor me", "quiz me", "drill me", or "help me master". |
| [unslop](unslop/SKILL.md) | Edits text to remove common AI writing patterns, using a numbered rule list. | Manual only (`disable-model-invocation: true`). Run `/unslop`. |

## Install

Claude Code loads personal skills from `~/.claude/skills/<name>/SKILL.md`. Copy or symlink each folder there:

```bash
for s in onboard-contributor socratic-tutor unslop; do ln -sfn "$PWD/$s" ~/.claude/skills/$s; done
```

If a real folder with the same name is already in `~/.claude/skills`, move it away first. Otherwise `ln` puts the link inside that folder.

`onboard-contributor` calls its script at `~/.claude/skills/onboard-contributor/scripts/inventory.sh`, so it must live at that path.
