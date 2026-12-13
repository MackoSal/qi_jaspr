# Jaspr: server-rendered website template

A ready starting point for company websites: landing pages, a blog, a shop with cart and online payment, and online courses, in Polish and English. Pages are rendered on the server by [Jaspr](https://jaspr.site) (Dart), so they are complete HTML for search engines and link previews, and they work without JavaScript. Small `@client` islands add interactivity where it helps.

All business logic lives in a separate backend behind one gateway API. The template includes a **stub** of that gateway (Python, FastAPI), so the site runs and is tested on its own.

To start a new website from this template, follow [docs/NEW_PROJECT.md](docs/NEW_PROJECT.md).

## Run the site

All commands run from the repository root.

### Option A: the whole site in Docker (only Docker needed)

```bash
docker compose -f deploy/docker-compose.yml --profile full up --build
```

Open <http://localhost:8080> and sign in with the demo account `demo@example.com` / `demo1234`. This builds and runs the same images as production: the proxy, the Jaspr server (compiled ahead of time), and the stub. The first build takes about 3 minutes. Stop it with `Ctrl+C`, or with `docker compose -f deploy/docker-compose.yml --profile full down` when it runs in the background (`up -d`).

### Option B: develop with hot reload

Needs Docker, Dart SDK 3.13, and the Jaspr CLI (`dart pub global activate jaspr_cli 0.23.5`), or the [Dev Container](docs/DEVELOPMENT_CONTAINER.md), which has everything.

```bash
docker compose -f deploy/docker-compose.yml --profile dev up --build   # terminal 1: proxy + stub
bash scripts/dev_web.sh                                                # terminal 2: site with hot reload
```

Open <http://localhost:8080>. After you save a Dart file, reload the page to see the change. Stop both with `Ctrl+C`.

**In VS Code with the debugger:** install the recommended extensions (VS Code offers them; the Jaspr extension is `schultek.jaspr-code`), run the task **Stub + proxy (dev)** (*Terminal → Run Task*), then press **F5** (*Site (Jaspr)*). It starts `jaspr serve` on port 8081 with breakpoints in server and browser code; open <http://localhost:8080>. The settings are in `.vscode/launch.json`.

| Address | What answers |
| --- | --- |
| <http://localhost:8080> | the site through the proxy: use this one, pages and `/api/*` on one origin |
| <http://localhost:8000/api/products?lang=pl> | the stub directly (API only) |
| <http://localhost:8081> | `jaspr serve` directly (option B); `/api/*` does not work here |

### Run the checks

```bash
git config core.hooksPath .githooks   # once: the fast checks run before every commit
bash scripts/check_web.sh             # site: format, analyze, tests (needs Dart and Chrome)
bash scripts/check_stub.sh            # stub and e2e code (needs uv)
bash scripts/check_contract.sh        # contract, fixtures, design tokens (needs uv)
bash scripts/check_e2e.sh             # whole stack in Docker + Playwright (needs Docker and uv)
```

What each layer checks: [testing/README.md](testing/README.md).

## Repository layout

```text
qi_jaspr/
├── app/jaspr/          The website: Jaspr (Dart), rendered on the server
│   ├── lib/app.dart        routes: /pl/..., /en/..., redirect of /, 404
│   ├── lib/src/pages/      one component per page (home, blog, shop, product, cart, account, ...)
│   ├── lib/src/components/ shared components; client/ = @client islands (cart badge, add to cart)
│   ├── lib/src/layout/     page frame: <html lang>, SEO tags, header, footer
│   ├── lib/src/i18n/       languages, interface texts PL/EN, money and date format, site paths
│   ├── lib/src/api/        client of the gateway API and its data models
│   ├── lib/src/theme/      global styles and design tokens (generated)
│   ├── test/               unit, gateway-client, and server-rendering tests; browser/ = island tests
│   └── web/                static files: favicon, images, robots.txt
├── stub/               Stand-in for the backend gateway (Python, FastAPI): data in memory, tests
├── contract/           openapi.yaml: the API between the site and the gateway
├── deploy/             Dockerfiles (site, stub), Caddy proxy, docker-compose.yml
├── e2e/                End-to-end tests in a real browser (Playwright, Python)
├── design/             Design tokens (tokens.json) and the design-tool workflow
├── scripts/            Check scripts for the hook and CI, generators, rename_project.py
├── docs/               Guides: START_HERE, NEW_PROJECT, DEVELOPMENT_CONTAINER
├── testing/            What each test layer checks
├── .devcontainer/      Toolchain image shared by the Dev Container and CI
├── .claude/            AI skills (skills/) and role agents (agents/) for Claude Code and Copilot
├── .github/            CI workflows, Dependabot, Copilot instructions, skills link
├── .githooks/          pre-commit hook
└── AGENTS.md           Architecture and rules for developers and AI agents
```

How the parts work together and where to make a typical change: [docs/START_HERE.md](docs/START_HERE.md).

## Architecture

```text
                         ┌──────────────────────────────┐
  Browser ──────────────►│ reverse proxy (deploy/Caddy) │
                         └───────┬──────────────┬───────┘
                         /api/*  │              │  all other paths (pages)
                                 ▼              ▼
                 ┌────────────────────┐   ┌────────────────────────────┐
                 │ gateway API        │◄──│ Jaspr server (app/jaspr)   │
                 │ stub/ here,        │   │ renders HTML on request,   │
                 │ real backend later │   │ forwards the browser's     │
                 └────────────────────┘   │ Cookie + Accept-Language   │
                           ▲              └────────────────────────────┘
                           │ both follow
                 contract/openapi.yaml
```

- The **site** renders pages and nothing else: no session, no prices, no payment state. It forwards the browser's cookies to the gateway, which decides who the user is.
- **Actions** (sign in, add to cart, check out) are HTML forms that post straight to `/api/...` on the same origin; the gateway answers with a redirect.
- **Payments** go through the provider's page and are confirmed only by the provider's signed webhook to the gateway. The stub imitates this with a fake provider page.
- The **contract** (`contract/openapi.yaml`) is the API both sides follow. The stub is tested against it, its answers become the site's test fixtures, and the end-to-end tests run the whole stack.

Details and rules are in [AGENTS.md](AGENTS.md); the research behind the choices is in [NOTATKI_JASPR.md](NOTATKI_JASPR.md) (Polish).

## What the demo shows

| Feature | Where |
| --- | --- |
| Language prefix routes (`/pl`, `/en`), redirect by `Accept-Language`, hreflang, canonical, Open Graph | `app/jaspr/lib/app.dart`, `lib/src/layout/shell.dart` |
| Content from the API (home page, blog, products), Markdown rendered safely on the server | `lib/src/pages/`, `lib/src/components/markdown.dart` |
| Atom feed per language, `sitemap.xml`, `robots.txt` | `blog_pages.dart`, `sitemap_page.dart`, `web/robots.txt` |
| Sign in and account with an HttpOnly session cookie set by the gateway | `account_pages.dart`, `stub/gateway_stub/app.py` |
| Cart: plain form without JavaScript, `@client` island with JavaScript, live cart badge | `lib/src/components/client/` |
| Checkout, fake payment provider, signed webhook, order status page | `cart_pages.dart`, stub |
| 404 and 503 pages with the right status, cache headers for public and personal pages | `page_base.dart`, `lib/src/http/` |
| Design tokens as CSS custom properties | `design/tokens/tokens.json`, `scripts/generate_tokens.py` |

## Markdown files

**Human** means primarily for developers; **AI** means primarily for coding agents; **Both** means useful to either audience.

| File | Audience | Purpose |
| --- | --- | --- |
| [`README.md`](README.md) | Both | Overview, start path, architecture, and this list. |
| [`AGENTS.md`](AGENTS.md) | Both | Source of truth for architecture, constraints, working rules, and quality checks. |
| [`CLAUDE.md`](CLAUDE.md) | AI (Claude Code) | Tells Claude Code to follow `AGENTS.md`. |
| [`GEMINI.md`](GEMINI.md) | AI (Gemini) | Tells Gemini to follow `AGENTS.md`; working rules for Gemini. |
| [`.github/copilot-instructions.md`](.github/copilot-instructions.md) | AI (GitHub Copilot) | Tells GitHub Copilot to follow `AGENTS.md`. |
| [`.claude/skills/commit-message/SKILL.md`](.claude/skills/commit-message/SKILL.md) | AI (Claude Code) | Guidance for Conventional Commit subjects. |
| [`AI_TOOLS_HELPERS.md`](AI_TOOLS_HELPERS.md) | Both | Skills and role agents for Claude Code and GitHub Copilot, and how to use them (EN/PL). |
| [`.claude/skills/`](.claude/skills/) | AI | Skills: `SKILL.md` per folder; also seen by Copilot through `.github/skills`. |
| [`.claude/agents/`](.claude/agents/) | AI | Role agents (architect, planner, critic, reviewer, ...). |
| [`NOTATKI_JASPR.md`](NOTATKI_JASPR.md) | Human | Research notes and decisions behind the template (Polish). |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Human | Contribution expectations and checks before a pull request. |
| [`SECURITY.md`](SECURITY.md) | Both | Reporting vulnerabilities; the stub is never deployed. |
| [`RELEASES_AND_BRANCHING.md`](RELEASES_AND_BRANCHING.md) | Both | Branching rules and the release state. |
| [`TEMPLATE_TODO.md`](TEMPLATE_TODO.md) | Both | Possible future improvements; not commitments. |
| [`docs/START_HERE.md`](docs/START_HERE.md) | Human | Repository map, request flow, and an example change. |
| [`docs/NEW_PROJECT.md`](docs/NEW_PROJECT.md) | Human | Creating a website repository from the template. |
| [`docs/DEVELOPMENT_CONTAINER.md`](docs/DEVELOPMENT_CONTAINER.md) | Human | The shared toolchain image and the Dev Container. |
| [`testing/README.md`](testing/README.md) | Both | Test layers, what they check, and how to run them. |
| [`scripts/README.md`](scripts/README.md) | Human | The helper and check scripts. |
| [`design/README.md`](design/README.md) | Both | Design tokens and the design workspace. |
| [`design/docs/agent-workflow.md`](design/docs/agent-workflow.md) | AI | Workflow for design-token and component changes. |
| [`design/penpot/README.md`](design/penpot/README.md) | Human | Using Penpot as the design source. |
| [`design/figma/README.md`](design/figma/README.md) | Human | Using Figma as the design source. |

## License

This template does not include a license. Choose and add one before distributing a website created from it; see [new project setup](docs/NEW_PROJECT.md).
