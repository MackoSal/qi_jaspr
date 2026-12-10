# Jaspr: server-rendered website template

A ready starting point for company websites: landing pages, a blog, a shop with cart and online payment, and online courses, in Polish and English. Pages are rendered on the server by [Jaspr](https://jaspr.site) (Dart), so they are complete HTML for search engines and link previews, and they work without JavaScript. Small `@client` islands add interactivity where it helps.

All business logic lives in a separate backend behind one gateway API. The template includes a **stub** of that gateway (Python, FastAPI), so the site runs and is tested on its own.

## Start here

1. [Create a repository from the template](docs/NEW_PROJECT.md) and clone it.
2. Open it in the [Dev Container](docs/DEVELOPMENT_CONTAINER.md), or install Dart 3.13, `jaspr_cli` 0.23.5, `uv`, Docker, and Chrome.
3. Run the whole site: `docker compose -f deploy/docker-compose.yml --profile full up --build`, then open <http://localhost:8080>. Demo account: `demo@example.com` / `demo1234`.
4. Enable the pre-commit hook: `git config core.hooksPath .githooks`.
5. [Explore the repository](docs/START_HERE.md) and change the first page.

## Architecture

```mermaid
flowchart LR
    browser["Browser"]
    proxy["Reverse proxy<br/>deploy/Caddyfile"]
    site["Jaspr server (SSR)<br/>app/jaspr"]
    gateway["Gateway API<br/>stub/ here, real backend later"]
    contract[("contract/openapi.yaml")]
    browser --> proxy
    proxy -->|"/api/*"| gateway
    proxy -->|"pages"| site
    site -->|"REST + forwarded Cookie"| gateway
    contract -.->|"defines"| gateway
    contract -.->|"defines"| site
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

## Quality and testing

- `bash scripts/check_web.sh`, `bash scripts/check_stub.sh`, `bash scripts/check_contract.sh` run in the pre-commit hook and in CI.
- `bash scripts/check_e2e.sh` builds the Docker stack and runs Playwright against it; CI runs it on every push.

What each layer checks: [testing/README.md](testing/README.md).

## Markdown files

**Human** means primarily for developers; **AI** means primarily for coding agents; **Both** means useful to either audience.

| File | Audience | Purpose |
| --- | --- | --- |
| [`README.md`](README.md) | Both | Overview, start path, architecture, and this list. |
| [`AGENTS.md`](AGENTS.md) | Both | Source of truth for architecture, constraints, working rules, and quality checks. |
| [`CLAUDE.md`](CLAUDE.md) | AI (Claude Code) | Tells Claude Code to follow `AGENTS.md`. |
| [`GEMINI.md`](GEMINI.md) | AI (Gemini) | Gemini-specific instructions and links to task workflows. |
| [`.github/copilot-instructions.md`](.github/copilot-instructions.md) | AI (GitHub Copilot) | Tells GitHub Copilot to follow `AGENTS.md`. |
| [`.claude/skills/commit-message/SKILL.md`](.claude/skills/commit-message/SKILL.md) | AI (Claude Code) | Guidance for Conventional Commit subjects. |
| [`AI_TOOLS_HELPERS.md`](AI_TOOLS_HELPERS.md) | Both | The AI roles and skills under `.gemini/` and how to use them. |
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
