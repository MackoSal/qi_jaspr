# Creating a website from the template

These steps turn a copy of the `qi_jaspr` template into a website project. This guide always describes the template, so the rename script leaves it unchanged.

## 1. Create a repository from the template

On GitHub, open the template repository and choose **Use this template → Create a new repository**. Clone the new repository.

Set the git identity for this repository (ask the owner which one to use):

```bash
git config --local user.name "Name"
git config --local user.email "name@example.com"
```

## 2. Choose a name

The project name becomes the Dart package name and the Docker Compose project name. It must be lowercase letters, digits, and underscores, starting with a letter, for example `my_site`.

## 3. Rename the project

Preview, then rename:

```bash
python3 scripts/rename_project.py qi_jaspr <new_name> --dry-run
python3 scripts/rename_project.py qi_jaspr <new_name>
```

Optionally run the script's own tests first: `python3 -m unittest discover -s scripts/tests -v`.

The script keeps the shared toolchain image name (`ghcr.io/mackosal/qi_jaspr-devcontainer`), this guide, and the template's research notes unchanged.

## 4. Check the result

```bash
git grep -n qi_jaspr -- ':!docs/NEW_PROJECT.md' ':!NOTATKI_JASPR.md' ':!scripts/'
git config core.hooksPath .githooks
bash scripts/check_web.sh && bash scripts/check_stub.sh && bash scripts/check_contract.sh
bash scripts/check_e2e.sh
```

The only `qi_jaspr` left should be the shared toolchain image.

## 5. Make it your website

- **Content and texts:** replace the demo pages in `app/jaspr/lib/src/pages/`, the interface texts in `lib/src/i18n/strings_*.dart`, and the design tokens in `design/tokens/tokens.json`.
- **Real backend:** move `contract/openapi.yaml` to the backend repository, which owns it from now on, and implement it there. Keep the stub as the site's test double, and update it when the contract changes.
- **Configuration of the site in production:**
  - `GATEWAY_URL`: the gateway as seen from the Jaspr server (internal network).
  - `PUBLIC_BASE_URL`: the public address, used in canonical, hreflang, feed, and sitemap URLs.
- **Proxy:** route `/api/*` to the gateway and everything else to the Jaspr server on one domain, so the session cookie reaches both. Use HTTPS; the gateway should then set `__Host-` cookies with `Secure` (the stub does with `STUB_SECURE_COOKIES=1`).
- **Payments:** the stub's `/api/fake-pay` stands in for the provider's page. The real gateway redirects to the provider (Stripe, Przelewy24, PayU) and confirms orders only from the provider's signed webhook.
- **Choose a license** and add a `LICENSE` file before distributing the website.
- **Dev Container image:** keep the shared image, and remove the `docker` entry for `/.devcontainer` from `.github/dependabot.yml`. To publish a project image instead, see [docs/DEVELOPMENT_CONTAINER.md](DEVELOPMENT_CONTAINER.md).
- **Ownership:** replace `.github/CODEOWNERS`.
- **Documentation:** update `README.md` and section 6 of `AGENTS.md` with the product's goals.
- **CI:** decide which checks stay; see step 6.

## 6. Decide what stays in CI

The template's CI and hook check more than a website usually needs: some checks protect the template itself. Go through the table with the project owner and decide for each row. **An AI agent doing this step must ask the user about every row and must not remove or keep a check on its own.**

| Check | Where it runs | Purpose | Suggestion for a website |
| --- | --- | --- | --- |
| `scripts/check_web.sh` | hook, CI job `web` | the site: format, analyze, tests | keep |
| `scripts/check_stub.sh` | hook, CI job `stub` | the stub and the e2e code | keep while the stub is the site's test double |
| `scripts/check_contract.sh`: contract, fixtures, design tokens | hook, CI job `stub` | generated files are up to date | keep |
| `scripts/check_contract.sh`: `scripts/check_agent_files.py` | hook, CI job `stub` | the template's AI skills and role agents load correctly | **template-oriented**: usually remove the line from `check_contract.sh` (keep the script for local use, or delete it); keep it if the project edits `.claude/skills/` or `.claude/agents/` often |
| `scripts/check_e2e.sh` | CI job `e2e` | the whole stack in Docker + Playwright | keep; later point it at the real backend instead of the stub |
| `.github/workflows/publish-devcontainer.yml` | CI, on Dockerfile changes | builds and (in the template repository only) publishes the shared toolchain image | remove when the project keeps the shared image; keep and adapt when it publishes its own (see [docs/DEVELOPMENT_CONTAINER.md](DEVELOPMENT_CONTAINER.md)) |
| `scripts/tests/` (rename tests) | by hand only | `scripts/rename_project.py` | delete together with the script once the project is renamed, or keep for reference |

After the decisions, keep `.githooks/pre-commit`, `.github/workflows/ci.yml`, `AGENTS.md` ("Quality gates"), `testing/README.md`, and `scripts/README.md` consistent with what was kept, and run the remaining checks once to confirm they pass.
