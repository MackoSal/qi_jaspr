"""Regression tests against a temporary copy of this repository checkout.

Run by hand: python3 -m unittest discover -s scripts/tests -v
"""

from __future__ import annotations

import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

SOURCE_ROOT = Path(__file__).resolve().parents[2]
OLD_NAME = "qi_jaspr"
NEW_NAME = "my_site"
IMAGE = "ghcr.io/mackosal/qi_jaspr-devcontainer"


class RenameProjectTests(unittest.TestCase):
    def setUp(self) -> None:
        self.temp_dir = tempfile.TemporaryDirectory()
        self.root = Path(self.temp_dir.name) / "checkout"
        self.root.mkdir()
        result = subprocess.run(
            # The checkout can be owned by another UID in CI containers; mark
            # only this source checkout as safe for this read-only command.
            ["git", "-c", f"safe.directory={SOURCE_ROOT}", "ls-files", "-co",
             "--exclude-standard", "-z"],
            cwd=SOURCE_ROOT, check=True, capture_output=True,
        )
        for item in result.stdout.decode().split("\0"):
            source = SOURCE_ROOT / item
            if not item or not source.is_file():
                continue
            destination = self.root / item
            destination.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(source, destination)
        # A tracked path with the name in it, to test moves and conflicts.
        (self.root / "docs/qi_jaspr_extra.md").write_text("qi_jaspr extra\n", encoding="utf-8")
        subprocess.run(["git", "init", "-q"], cwd=self.root, check=True)
        subprocess.run(["git", "add", "."], cwd=self.root, check=True)

    def tearDown(self) -> None:
        self.temp_dir.cleanup()

    def _run(self, *args: str) -> subprocess.CompletedProcess[str]:
        return subprocess.run(
            ["python3", "scripts/rename_project.py", *args],
            cwd=self.root, check=False, text=True, capture_output=True,
        )

    def _files(self) -> list[Path]:
        return [p for p in self.root.rglob("*") if p.is_file() and ".git" not in p.parts]

    def test_dry_run_reports_changes_without_writing(self) -> None:
        before = {p: p.read_bytes() for p in self._files()}
        result = self._run(OLD_NAME, NEW_NAME, "--dry-run")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("Paths to move: 1", result.stdout)
        self.assertEqual({p: p.read_bytes() for p in self._files()}, before)

    def test_rename_updates_the_project(self) -> None:
        result = self._run(OLD_NAME, NEW_NAME)
        self.assertEqual(result.returncode, 0, result.stderr)
        pubspec = (self.root / "app/jaspr/pubspec.yaml").read_text(encoding="utf-8")
        self.assertIn(f"name: {NEW_NAME}", pubspec)
        render = (self.root / "app/jaspr/test/support/render.dart").read_text(encoding="utf-8")
        self.assertIn(f"package:{NEW_NAME}/", render)
        compose = (self.root / "deploy/docker-compose.yml").read_text(encoding="utf-8")
        self.assertIn(f"name: {NEW_NAME}", compose)
        self.assertTrue((self.root / "docs/my_site_extra.md").is_file())
        for path in (".devcontainer/devcontainer.json", ".github/workflows/ci.yml"):
            self.assertIn(f"{IMAGE}:1", (self.root / path).read_text(encoding="utf-8"), path)
        for unchanged in ("docs/NEW_PROJECT.md", "NOTATKI_JASPR.md"):
            self.assertEqual(
                (self.root / unchanged).read_bytes(), (SOURCE_ROOT / unchanged).read_bytes()
            )
        self.assertIn(
            f"rename_project.py {OLD_NAME} <new_name>",
            (self.root / "AGENTS.md").read_text(encoding="utf-8"),
        )
        leftovers = []
        for path in self._files():
            rel = path.relative_to(self.root)
            if rel.as_posix() in {"scripts/rename_project.py", "docs/NEW_PROJECT.md",
                                  "NOTATKI_JASPR.md"} or rel.parts[:2] == ("scripts", "tests"):
                continue
            try:
                text = path.read_text(encoding="utf-8")
            except UnicodeDecodeError:
                continue
            text = text.replace(IMAGE, "").replace(f"rename_project.py {OLD_NAME}", "")
            if OLD_NAME in text:
                leftovers.append(rel.as_posix())
        self.assertEqual(leftovers, [])

    def test_rejects_invalid_names(self) -> None:
        for args in ((OLD_NAME, "MySite"), ("QiJaspr", NEW_NAME), (OLD_NAME, OLD_NAME)):
            with self.subTest(args=args):
                self.assertEqual(self._run(*args).returncode, 2)

    def test_refuses_path_conflict_before_modifying_files(self) -> None:
        (self.root / "docs/my_site_extra.md").write_text("exists\n", encoding="utf-8")
        before = (self.root / "app/jaspr/pubspec.yaml").read_bytes()
        result = self._run(OLD_NAME, NEW_NAME)
        self.assertEqual(result.returncode, 1)
        self.assertIn("Refusing to overwrite existing paths", result.stderr)
        self.assertEqual((self.root / "app/jaspr/pubspec.yaml").read_bytes(), before)


if __name__ == "__main__":
    unittest.main()
