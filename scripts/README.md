# scripts

Helper scripts, run from the repository root. Some also run in the pre-commit hook and in CI (`.github/workflows/ci.yml`), but every script works locally too. A script either changes files on purpose or only checks; a check never changes tracked files. Each script describes itself at the top of the file and is listed here. Tests of the scripts themselves (`tests/`) are run by hand only, never in CI or the pre-commit hook.

| File | Purpose |
| --- | --- |
| `check_web.sh` | Checks the site in `app/jaspr`: format, analyze, VM tests, browser tests. Only checks. Hook and the `web` CI job. |
| `check_stub.sh` | Checks `stub/` and `e2e/` code: ruff, stub tests with contract validation and fuzzing. Only checks. Hook and the `stub` CI job. |
| `check_contract.sh` | Checks that the contract is valid, the fixtures and design tokens are up to date, and the AI agent files are valid. Only checks. Hook and the `stub` CI job. |
| `check_e2e.sh` | Starts the Docker stack and runs the Playwright tests. Only checks. `e2e` CI job. |
| `dev_web.sh` | Runs the site with hot reload (`jaspr serve` on port 8081) behind the `dev` Compose profile. |
| `check_agent_files.py` | Checks the skills in `.claude/skills/` and role agents in `.claude/agents/` (frontmatter, names, the `.github/skills` link). Only checks. Called by `check_contract.sh`. |
| `log_ai_tool_use.py` | Appends a line to `.claude/AI_tools_register.log` for each skill, agent, or slash command use. Changes only that git-ignored file. Run by the hooks in `.claude/settings.json` and `.github/hooks/ai-tools-register.json`. |
| `generate_tokens.py` | Writes `app/jaspr/lib/src/theme/tokens.g.dart` from `design/tokens/tokens.json`; `--check` only compares. |
| `build_devcontainer_image.sh` | Builds the Dev Container image and checks its tools. Used by `publish-devcontainer.yml`. |
| `publish_devcontainer_image.sh` | Pushes that image to GHCR. Used by `publish-devcontainer.yml`. |
| `rename_project.py` | Renames the template for a new project, see [docs/NEW_PROJECT.md](../docs/NEW_PROJECT.md). |
| `tests/` | Tests for `rename_project.py`: `python3 -m unittest discover -s scripts/tests -v`. |

The stub has one more generator, `stub/tools/export_fixtures.py`, which writes the site's test fixtures (`--check` only compares; `check_contract.sh` uses it).

Directories that may appear here are ignored by git and safe to delete:

| Directory | Created by |
| --- | --- |
| `__pycache__/` | Python |
