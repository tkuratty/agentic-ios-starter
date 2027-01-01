@AGENTS.md

`AGENTS.md` holds the rules. This file adds what is specific to Claude Code; if they disagree, this file wins, and you tell the user.

- Skills are in `.claude/skills/`, subagents in `.claude/agents/`. Load the skill that the table in `AGENTS.md` names before you start that kind of work.
- Agents do not create or edit `.claude/settings.json` or any other permission or plugin setting. If the work needs another allowed command, give the user the exact line; `docs/PERMISSIONS.md` has the suggested ones.
- Plugins are optional. `AGENTS.md` and this file win over any plugin or its skills.
