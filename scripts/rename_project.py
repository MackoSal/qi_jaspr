#!/usr/bin/env python3
"""Rename a qi_jaspr template checkout for a new website project.

Replaces the template name in every tracked text file (Dart package name,
imports, Docker Compose project, local image tags, documentation) and renames
tracked paths that contain it. Kept as they are: the shared toolchain image
(ghcr.io/mackosal/qi_jaspr-devcontainer), the rename command itself, the guide
for creating a project (docs/NEW_PROJECT.md), and the template's research notes
(NOTATKI_JASPR.md).

Changes files on purpose. Use --dry-run to only list the planned changes.

Usage: python3 scripts/rename_project.py qi_jaspr <new_name> [--dry-run]
Exit codes: 0 done (or dry run), 1 git error or path conflict (nothing
written), 2 invalid arguments.
Used by: docs/NEW_PROJECT.md (by hand).
"""

from __future__ import annotations

import argparse
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SKIP_PARTS = {".git", ".dart_tool", "build", ".venv", "__pycache__"}
SHARED_TOOLCHAIN_IMAGE = "ghcr.io/mackosal/qi_jaspr-devcontainer"
# These keep describing the template, so the script never edits them.
UNCHANGED_FILES = {Path("docs/NEW_PROJECT.md"), Path("NOTATKI_JASPR.md")}


def project_files() -> list[Path]:
    """Return tracked files, without build output and the script's own tests."""
    result = subprocess.run(
        ["git", "-c", f"safe.directory={ROOT}", "ls-files", "-z"],
        cwd=ROOT,
        check=True,
        capture_output=True,
    )
    paths = []
    for item in result.stdout.decode().split("\0"):
        if not item:
            continue
        path = Path(item)
        if SKIP_PARTS.intersection(path.parts) or path.parts[:2] == ("scripts", "tests"):
            continue
        if (ROOT / path).is_file():
            paths.append(path)
    return paths


def main() -> int:
    parser = argparse.ArgumentParser(description="Rename the template's project name.")
    parser.add_argument("old_name", help="Current project name, usually qi_jaspr")
    parser.add_argument("new_name", help="New Dart package name, e.g. my_site")
    parser.add_argument(
        "--dry-run", action="store_true", help="Show planned edits without writing files"
    )
    args = parser.parse_args()

    for name, label in ((args.old_name, "old_name"), (args.new_name, "new_name")):
        if not re.fullmatch(r"[a-z][a-z0-9_]*", name):
            parser.error(f"{label} must be a lowercase Dart package name, e.g. my_site")
    if args.old_name == args.new_name:
        parser.error("old_name and new_name must be different")

    try:
        paths = project_files()
    except (FileNotFoundError, subprocess.CalledProcessError) as error:
        print(f"Could not list tracked project files: {error}", file=sys.stderr)
        return 1

    protected = {
        "__SHARED_TEMPLATE_TOOLCHAIN_IMAGE__": SHARED_TOOLCHAIN_IMAGE,
        "__TEMPLATE_RENAME_COMMAND__": f"rename_project.py {args.old_name}",
    }
    edits: list[tuple[Path, bytes]] = []
    moves: list[tuple[Path, Path]] = []
    for relative in paths:
        if relative == Path("scripts/rename_project.py") or relative in UNCHANGED_FILES:
            continue
        try:
            original = (ROOT / relative).read_bytes()
            text = original.decode("utf-8")
        except (UnicodeDecodeError, OSError):
            continue
        updated = text
        for token, value in protected.items():
            updated = updated.replace(value, token)
        updated = updated.replace(args.old_name, args.new_name)
        for token, value in protected.items():
            updated = updated.replace(token, value)
        if updated.encode("utf-8") != original:
            edits.append((relative, updated.encode("utf-8")))
        renamed = Path(str(relative).replace(args.old_name, args.new_name))
        if renamed != relative:
            moves.append((relative, renamed))

    print(f"Project name: {args.old_name} -> {args.new_name}")
    print(f"Text files to update: {len(edits)}")
    print(f"Paths to move: {len(moves)}")
    if args.dry_run:
        for relative, _ in edits:
            print(f"  edit {relative}")
        for old_path, new_path in moves:
            print(f"  move {old_path} -> {new_path}")
        return 0

    conflicts = [new for _, new in moves if (ROOT / new).exists()]
    if conflicts:
        print(
            "Refusing to overwrite existing paths: "
            + ", ".join(path.as_posix() for path in conflicts),
            file=sys.stderr,
        )
        return 1

    for relative, content in edits:
        (ROOT / relative).write_bytes(content)
    for old_path, new_path in moves:
        destination = ROOT / new_path
        destination.parent.mkdir(parents=True, exist_ok=True)
        (ROOT / old_path).rename(destination)

    print("Rename complete. Next: follow step 4 of docs/NEW_PROJECT.md.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
