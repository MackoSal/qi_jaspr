# qi_jaspr - System Knowledge Base

This document is the single source of truth for AI agents and developers working on this repository. It describes the architecture, the constraints, and the rules every change must follow.

## 1. Project Goal

This repository is a reusable template for **server-rendered websites** built with **Jaspr (Dart)**: company pages, a blog, a shop with cart and online payment, and online courses, in **Polish and English**, with content edited by non-technical people in a CMS that belongs to the backend.

The site only renders HTML. All business logic (accounts, prices, carts, orders, payments, content) lives in a separate backend behind one **gateway** API. This template ships a **stub** of that gateway, so the site can be developed and tested without the real backend.

## 2. Constraints

- **Jaspr 0.23.5, server mode (SSR).** `jaspr`, `jaspr_router`, `jaspr_builder`, and `jaspr_test` are pinned together; upgrade them together (see `TEMPLATE_TODO.md`).
- **Dart SDK 3.13.x.** `jaspr_builder` 0.23.5 does not resolve on Dart 3.14. The SDK is pinned in `pubspec.yaml`, `.devcontainer/Dockerfile`, and `deploy/Dockerfile.web`; keep them in sync.
- **The site has no business logic and no session of its own.** It forwards the browser's `Cookie` and `Accept-Language` headers to the gateway and renders what the gateway answers. Never compute prices, totals, stock, or payment state in the site.
- **The browser never talks to anything but the site's own origin.** A reverse proxy sends `/api/*` to the gateway and everything else to the Jaspr server.
- **Pages work without JavaScript.** Every action (sign in, add to cart, check out) is a plain HTML form posting to `/api/...`. `@client` islands only enhance it.
- **The stub is never deployed.** It keeps everything in memory and uses demo credentials.

## 3. Architecture

```text
Browser ──► reverse proxy (deploy/Caddyfile)
              ├─ /api/*  ──► gateway        (here: stub/, FastAPI)
              └─ rest    ──► Jaspr server   (app/jaspr, SSR)
                                │ REST, forwards Cookie + Accept-Language
                                └──────────► gateway
```

- **Contract - `contract/openapi.yaml`:** the API between site and gateway. It is the source of truth for both sides; the real backend repository will own it later.
- **Site - `app/jaspr/`:**
  - `lib/app.dart`: routes. `/` redirects by `Accept-Language`; every page lives under `/:lang` (`pl`, `en`); unknown paths render a 404 page with status 404.
  - `lib/src/pages/`: one component per page. Pages that need data extend `GatewayPage` (`page_base.dart`), which maps gateway errors to responses: 404 page, 303 to login on 401, 503 page otherwise.
  - `lib/src/api/`: `GatewayClient` and hand-written models that follow the contract.
  - `lib/src/i18n/`: `AppLocale`, interface texts (`Strings` implemented per language, so a missing translation is a compile error), money and date formatting, and `SitePaths` (never build links by hand).
  - `lib/src/layout/shell.dart`: `<html lang>`, title, description, canonical, hreflang, Open Graph, header, footer.
  - `lib/src/components/client/`: `@client` islands (cart badge, add-to-cart form). They must compile for the server and the browser: browser-only code goes behind a conditional import (`cart_events.dart`).
  - `lib/src/theme/`: global styles and `tokens.g.dart`, generated from `design/tokens/tokens.json`.
  - `lib/src/site.dart`: the whole document; used by `main.server.dart` and by the tests.
- **Stub - `stub/`:** every endpoint of the contract, with in-memory state, the cookie and `Origin` rules, signed payment webhooks, and failure scenarios (`down@example.com`, `slow@example.com`). `tools/export_fixtures.py` writes its answers as test fixtures for the site.
- **Deployment files - `deploy/`:** `Dockerfile.web` (AOT server on `scratch`), `Dockerfile.stub`, `Caddyfile`, `docker-compose.yml` (profiles `full` and `dev`).
- **End-to-end tests - `e2e/`:** Playwright (Python) against the whole stack.

### Caching

Public pages send `Cache-Control: public, max-age=60` and contain nothing personal: the cart count is filled in by an island. Personal pages (account, cart, login, checkout) send `private, no-store`. Keep this split when adding pages.

## 4. Working Rules

### Adding or changing an API call

1. Change `contract/openapi.yaml` first.
2. Implement it in the stub (`stub/gateway_stub/app.py`) with tests that validate the response against the contract (`check` fixture in `stub/tests/conftest.py`).
3. Export the fixtures: `cd stub && uv run python tools/export_fixtures.py`.
4. Add the model and method in `app/jaspr/lib/src/api/`, and a test in `app/jaspr/test/gateway_client_test.dart` that reads the fixture.

### Adding a page

1. Add a path to `SitePaths` and a route in `lib/app.dart` under `/:lang`.
2. Write the page in `lib/src/pages/`; extend `GatewayPage` if it loads data. Wrap it in `Shell` with the right `alternates`, and set the cache policy (`context.cachePublicly()` or `context.cacheNothing()`).
3. Add every new interface text to `Strings` and both languages.
4. Test it in `app/jaspr/test/ssr_test.dart` (status, content, SEO tags, cache header) and, when it has behaviour, in `e2e/tests/`.

### Generated files

Never edit them by hand; regenerate them:

| File | Source | Command |
| --- | --- | --- |
| `app/jaspr/lib/*.options.dart` (git-ignored) | `@client` components | `dart run build_runner build` (also done by `jaspr serve`/`jaspr build`) |
| `app/jaspr/lib/src/theme/tokens.g.dart` | `design/tokens/tokens.json` | `python3 scripts/generate_tokens.py` |
| `app/jaspr/test/fixtures/*.json` | the stub | `cd stub && uv run python tools/export_fixtures.py` |

`scripts/check_contract.sh` fails when a tracked generated file is stale.

### Skills and role agents

- Skills live in `.claude/skills/<name>/SKILL.md`; `.github/skills` is a symbolic link to that folder, so GitHub Copilot in VS Code reads the same files. Role agents live in `.claude/agents/<name>.md`. Both are listed in [AI_TOOLS_HELPERS.md](AI_TOOLS_HELPERS.md).
- Prefixes: `omx-` marks skills that were written for oh-my-codex; they carry `disable-model-invocation: true`, so only a person starts them. Role agents keep their original names (they came from crispy-tivi `.codex/prompts/`). Names use only lowercase letters, digits, and hyphens.
- Skills and agents must work in any agent: they may only rely on reading the repository, asking the user, and running commands. `scripts/check_agent_files.py` (part of `check_contract.sh`) validates their frontmatter.
- Agents write plans, specs, and drafts to `tmp_ai_tools/` (git-ignored), not to tool-specific hidden folders.
- Models: `architect` and `critic` always run on Claude Opus 5.5 (`model: claude-opus-5-5` in their frontmatter). The other role agents have no fixed model; the delegating agent chooses one per task and should pick a cheaper model (for example Sonnet or Haiku) when the task is simple, such as a search or a small edit.
- Each role agent has a `<repository>` section with the rules of this repository that matter for its role; update it when those rules change. Role agents run as subagents: they cannot ask the person, so they report open questions to the main agent.
- The `jaspr-*` skills are official Jaspr skills copied at the pinned Jaspr version; copy them again when Jaspr is upgraded.

### AI tool-use register

Hooks append one line per use of a skill, an agent/subagent, or a slash command to `.claude/AI_tools_register.log` (git-ignored), so it can later be analysed what is really used:

```text
<ISO 8601 time> | skill|agent|command | <name> | requested-by: user|agent | <client>
```

- Claude Code: `.claude/settings.json` (PostToolUse on `Skill|Agent|Task`, UserPromptSubmit). Personal settings, such as enabled plugins, belong in `.claude/settings.local.json`.
- GitHub Copilot (VS Code, CLI, cloud agent): `.github/hooks/ai-tools-register.json` (`subagentStart`, `userPromptSubmitted`). Copilot does not report skill use to hooks, so Copilot skill uses are not registered.
- Both call `scripts/log_ai_tool_use.py`, which never blocks the agent. Agents must not write register entries by hand.

### Documentation language

- Preserve the existing language of each documentation file when editing it. Do not translate a file or change its language unless the user explicitly asks for that change.
- Write new repository documentation in English by default, unless the user requests another language. `NOTATKI_JASPR.md` holds the template's research notes in Polish.

### Git identity

- When a new repository is created from this template, ask the user which git account (name and e-mail) to use for its commits, and set it with `git config --local user.name` and `git config --local user.email`. Do not assume an identity.
- Before creating or amending a commit, verify the repository-local identity with `git config --local user.name` and `git config --local user.email`.

### Generic fixes belong in the template

- In a repository created from this template, a fix or improvement that is not specific to the product (for example CI, scripts, hooks, build setup, or generic documentation) should also reach the original template, so other projects get it too.
- When an agent makes such a change, it must ask the user whether to open a pull request or an issue in the template repository.

### Commit and push policy

- Use a short, single-line Conventional Commit subject: `type(scope): imperative summary`. The scope is optional when the type makes the change clear; for example, `docs: clarify setup` or `fix(cart): keep the badge in sync`.
- Choose the subject from the staged diff and repository context. It must describe the change in the commit and make sense as a durable entry in the project history.
- Do not push commits or tags unless the user explicitly asks for the push.

For detailed commit-subject guidance, see [`.claude/skills/commit-message/SKILL.md`](.claude/skills/commit-message/SKILL.md).

### Scripts and CI

- CI workflow steps are one-line calls, for example `run: bash scripts/check_web.sh`. Anything with conditions, loops, or several commands belongs in a script under `scripts/`, not inline in `.github/workflows/`.
- Every script works the same locally and in CI: it is non-interactive, reports its result through the exit code, describes itself at the top of the file, and is listed in [`scripts/README.md`](scripts/README.md).
- A script either changes files on purpose or only checks them. A check never changes tracked files.
- Tests of the scripts themselves (`scripts/tests/`) are run by hand only. Do not add them to CI or the pre-commit hook.
- Keep scripts modular: the pre-commit hook calls the same scripts as CI.

### Quality gates

The pre-commit hook (`.githooks/pre-commit`) runs the fast checks that CI also runs. Enable it once per clone:

```bash
git config core.hooksPath .githooks
```

| Area | Command (repository root) | Hook | CI job |
| --- | --- | --- | --- |
| Site: format, analyze, VM and browser tests | `bash scripts/check_web.sh` | yes | `web` |
| Stub and e2e code: ruff, stub tests, contract fuzzing | `bash scripts/check_stub.sh` | yes | `stub` |
| Contract valid; fixtures, design tokens, and AI agent files valid | `bash scripts/check_contract.sh` | yes | `stub` |
| Whole stack in Docker + Playwright | `bash scripts/check_e2e.sh` | no (slow) | `e2e` |
| Rename script tests | `python3 -m unittest discover -s scripts/tests -v` | no | no (by hand) |
| Dev Container image | `bash scripts/build_devcontainer_image.sh` | no | `publish-devcontainer.yml` |

### Documentation layout

- `README.md` - overview, start path, architecture, and the list of Markdown files.
- `docs/START_HERE.md` - repository map and the request flow, with an example change.
- `docs/NEW_PROJECT.md` - creating a website repository from the template.
- `docs/DEVELOPMENT_CONTAINER.md` - toolchain image and Dev Container.
- `testing/README.md` - what each test layer checks and how to run it.
- `scripts/README.md` - helper and check scripts.
- `design/` - design tokens and the design workflow.
- `RELEASES_AND_BRANCHING.md`, `CONTRIBUTING.md`, `SECURITY.md`, `TEMPLATE_TODO.md`.
- `NOTATKI_JASPR.md` - research notes behind the template's decisions (Polish).
- `AI_TOOLS_HELPERS.md` - skills (`.claude/skills/`) and role agents (`.claude/agents/`) for Claude Code and GitHub Copilot.

## 5. Development Environment

- Required tools: Dart SDK 3.13.x, `jaspr_cli` 0.23.5 (`dart pub global activate jaspr_cli 0.23.5`), `uv`, Docker with Compose, and Chrome for the browser tests. Versions are pinned in `.devcontainer/Dockerfile`.
- Run the site with hot reload: `docker compose -f deploy/docker-compose.yml --profile dev up --build`, then `bash scripts/dev_web.sh`, and open <http://localhost:8080>.
- In VS Code (people): the task **Stub + proxy (dev)** and **F5** (*Site (Jaspr)*, extension `schultek.jaspr-code`) do the same with the debugger attached. The launch configuration passes `GATEWAY_URL` and `PUBLIC_BASE_URL` as `--dart-define-server`, because the extension cannot set environment variables; keep `.vscode/launch.json` in sync when settings change.
- Run the production build locally: `docker compose -f deploy/docker-compose.yml --profile full up --build`.
- Demo account of the stub: `demo@example.com` / `demo1234`.

## 6. Creating a New Project from This Template

1. Follow `docs/NEW_PROJECT.md`; preview and rename with `python3 scripts/rename_project.py qi_jaspr <new_name> --dry-run`.
2. Point the site at the real gateway (`GATEWAY_URL`, `PUBLIC_BASE_URL`) and move the contract to the backend repository.
3. Replace the demo pages, texts, and design tokens with the product's own.
4. Decide with the user which checks stay in CI and in the hook (`docs/NEW_PROJECT.md`, step 6). Some checks protect the template itself, for example `scripts/check_agent_files.py` in `check_contract.sh`. **Ask the user about each check; do not remove or keep one on your own.**
5. Replace this section of `AGENTS.md` with the product-specific goals and roadmap.
