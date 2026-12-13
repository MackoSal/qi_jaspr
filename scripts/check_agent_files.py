#!/usr/bin/env python3
"""Check the AI agent files: skills in .claude/skills and role agents in .claude/agents.

Every skill is a folder with a SKILL.md whose frontmatter has `name` (lowercase
letters, digits, hyphens, at most 64 characters, equal to the folder name) and
`description` (at most 1024 characters); a wrong name makes Claude Code and
GitHub Copilot skip the skill silently. Every agent file has `name` (equal to
the file name) and `description`. `.github/skills` must be a symbolic link to
`../.claude/skills`, so GitHub Copilot in VS Code finds the same skills.

Only checks; never changes files.

Usage (from the repository root): python3 scripts/check_agent_files.py
Exit codes: 0 all valid, 1 a file is invalid.
Used by: scripts/check_contract.sh.
"""

from __future__ import annotations

import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKILLS = ROOT / ".claude" / "skills"
AGENTS = ROOT / ".claude" / "agents"
NAME = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")


def frontmatter(path: Path) -> dict[str, str]:
    text = path.read_text(encoding="utf-8")
    match = re.match(r"---\n(.*?)\n---\n", text, re.S)
    if not match:
        return {}
    fields = {}
    for line in match.group(1).splitlines():
        key, sep, value = line.partition(":")
        if sep and not line.startswith((" ", "\t")):
            fields[key.strip()] = value.strip().strip('"').strip("'")
    return fields


def main() -> int:
    errors: list[str] = []
    skills = sorted(p for p in SKILLS.iterdir() if p.is_dir()) if SKILLS.is_dir() else []
    for folder in skills:
        skill = folder / "SKILL.md"
        rel = skill.relative_to(ROOT)
        if not skill.is_file():
            errors.append(f"{folder.relative_to(ROOT)}: no SKILL.md")
            continue
        fields = frontmatter(skill)
        name, description = fields.get("name", ""), fields.get("description", "")
        if name != folder.name:
            errors.append(f"{rel}: name '{name}' must equal the folder name '{folder.name}'")
        if not NAME.match(name) or len(name) > 64:
            errors.append(f"{rel}: name must be lowercase letters, digits, hyphens (max 64)")
        if not description or len(description) > 1024:
            errors.append(f"{rel}: description must be 1-1024 characters")
    agents = sorted(AGENTS.glob("*.md")) if AGENTS.is_dir() else []
    for agent in agents:
        rel = agent.relative_to(ROOT)
        fields = frontmatter(agent)
        if fields.get("name") != agent.stem:
            errors.append(f"{rel}: name must equal the file name '{agent.stem}'")
        if not fields.get("description"):
            errors.append(f"{rel}: missing description")
    link = ROOT / ".github" / "skills"
    if not link.is_symlink() or os.readlink(link) != "../.claude/skills":
        errors.append(".github/skills must be a symbolic link to ../.claude/skills")
    for error in errors:
        print(f"ERROR: {error}", file=sys.stderr)
    if errors:
        return 1
    print(f"Agent files valid ({len(skills)} skills, {len(agents)} agents).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
