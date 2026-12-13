# Claude Code Project Instructions

Read and follow [AGENTS.md](AGENTS.md) before working in this repository. It is the source of truth for the architecture, working rules, and quality checks.

Skills are in `.claude/skills/` and role agents in `.claude/agents/`; both are described in [AI_TOOLS_HELPERS.md](AI_TOOLS_HELPERS.md).

## Register of skill and agent uses

Every use of a skill, an agent/subagent, or a slash command is appended to `.claude/AI_tools_register.log` automatically by hooks (see "AI tool-use register" in `AGENTS.md`). Do not write entries by hand and do not edit or delete earlier lines.
