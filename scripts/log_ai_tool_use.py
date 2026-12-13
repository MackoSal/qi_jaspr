#!/usr/bin/env python3
"""Append one line to .claude/AI_tools_register.log for each use of a skill,
an agent/subagent, or a slash command. Run by agent hooks, never by hand.

Called by:
  - Claude Code hooks in .claude/settings.json
    (PostToolUse on Skill|Agent|Task, UserPromptSubmit);
  - GitHub Copilot hooks in .github/hooks/ai-tools-register.json
    (subagentStart, userPromptSubmitted). Copilot does not report skill use
    to hooks, so Copilot skill uses are not registered.

Reads the hook's JSON input on stdin; both the Claude Code format (snake_case:
tool_name, tool_input, prompt) and the Copilot format (camelCase: toolName,
toolArgs, agentType, prompt) are understood. Ignores every other event.

Line format:
  <ISO 8601 time> | skill|agent|command | <name> | requested-by: user|agent | <client>

`requested-by: user` means the person typed a slash command; `agent` means the
model started the skill or agent itself (possibly because the person asked for
it in words).

Changes one file on purpose (the git-ignored register). Never blocks the agent:
it always exits 0 and prints nothing.

Usage: <hook JSON> | python3 scripts/log_ai_tool_use.py [--client claude-code|copilot]
"""

from __future__ import annotations

import json
import sys
from datetime import datetime
from pathlib import Path

REGISTER = Path(__file__).resolve().parent.parent / ".claude" / "AI_tools_register.log"
HEADER = (
    "# Register of skill and agent uses in this repository (written by hooks, see AGENTS.md).\n"
    "# <ISO 8601 time> | skill|agent|command | <name> | requested-by: user|agent | <client>\n"
)
AGENT_TOOLS = {"Agent", "Task", "task"}


def entry(data: dict, client: str) -> tuple[str, str, str] | None:
    """Return (kind, name, requested_by) for a use worth registering."""
    tool = data.get("tool_name") or data.get("toolName")
    args = data.get("tool_input") or data.get("toolArgs") or {}
    if isinstance(args, str):
        try:
            args = json.loads(args)
        except ValueError:
            args = {}
    if tool == "Skill":
        return "skill", str(args.get("skill") or args.get("name") or "?"), "agent"
    if tool in AGENT_TOOLS:
        return "agent", str(args.get("subagent_type") or args.get("agent") or "general-purpose"), "agent"
    event = data.get("hook_event_name") or data.get("hookEventName") or ""
    if event in {"subagentStart", "SubagentStart"} and client == "copilot":
        return "agent", str(data.get("agentType") or data.get("agent_type") or "?"), "agent"
    prompt = data.get("prompt")
    if isinstance(prompt, str) and prompt.lstrip().startswith("/"):
        name = prompt.lstrip()[1:].split(maxsplit=1)[0] if prompt.strip() != "/" else ""
        if name:
            return "command", name, "user"
    return None


def main() -> int:
    client = "claude-code"
    if "--client" in sys.argv[1:]:
        index = sys.argv.index("--client")
        if index + 1 < len(sys.argv):
            client = sys.argv[index + 1]
    try:
        data = json.loads(sys.stdin.read() or "{}")
        found = entry(data, client) if isinstance(data, dict) else None
        if found is None:
            return 0
        kind, name, requested_by = found
        stamp = datetime.now().astimezone().replace(microsecond=0).isoformat()
        line = f"{stamp} | {kind} | {name} | requested-by: {requested_by} | {client}\n"
        REGISTER.parent.mkdir(parents=True, exist_ok=True)
        new = not REGISTER.exists()
        with REGISTER.open("a", encoding="utf-8") as register:
            if new:
                register.write(HEADER)
            register.write(line)
    except Exception:  # noqa: BLE001 - a logging hook must never break the agent
        return 0
    return 0


if __name__ == "__main__":
    sys.exit(main())
