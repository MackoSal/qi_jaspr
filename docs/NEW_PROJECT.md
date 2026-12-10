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
