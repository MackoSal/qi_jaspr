# Start here

A map of the repository for your first changes.

## Main directories

| Location | Contents | Work here when |
| --- | --- | --- |
| `app/jaspr/lib/app.dart` | Routes of the site | adding or moving a page |
| `app/jaspr/lib/src/pages/` | One component per page | changing what a page shows |
| `app/jaspr/lib/src/components/` | Shared components; `client/` holds the `@client` islands | building reusable or interactive parts |
| `app/jaspr/lib/src/i18n/` | Languages, interface texts, formatting, `SitePaths` | adding a text, a language, or a path |
| `app/jaspr/lib/src/api/` | Gateway client and models | calling a new API endpoint |
| `app/jaspr/lib/src/layout/` | Page frame, SEO tags, header, footer | changing what every page has |
| `app/jaspr/test/` | VM tests (unit, gateway client, server rendering); `browser/` for islands; `fixtures/` exported from the stub | testing the site |
| `contract/openapi.yaml` | The API between site and gateway | changing the API |
| `stub/` | The gateway stand-in and its tests | the site needs new API behaviour |
| `e2e/` | Playwright tests of the whole stack | testing a user journey |
| `deploy/` | Dockerfiles, proxy, Compose | changing how it runs |
| `design/tokens/` | Design tokens | changing colours, spacing, fonts |

## How a page request works

```text
GET /pl/shop/herbata-zielona
  ► proxy (deploy/Caddyfile)               not /api/*, so to the Jaspr server
  ► Router in app.dart                     /:lang/shop/:slug → ProductPage(locale: pl, slug)
  ► GatewayPage.build (page_base.dart)     GatewayClient with the browser's Cookie + Accept-Language
  ► GET {GATEWAY_URL}/api/products/herbata-zielona?lang=pl
  ► ProductPage.load                       Shell (lang, title, canonical, hreflang) + content
  ► HTML with <!--@add_to_cart_form ...--> markers, Cache-Control: public, max-age=60
Browser
  ► shows the page at once, loads main.client.dart.js, hydrates the islands
  ► "Add to cart": the island POSTs JSON to /api/cart/items; without JS the form posts itself
```

## Example: add a field to the product page

1. Add the field to the `Product` schema in `contract/openapi.yaml`.
2. Return it from the stub (`stub/gateway_stub/app.py`, `get_product`) and its seed data (`stub/gateway_stub/data/catalog.json`); run `cd stub && uv run pytest`.
3. Export the fixtures: `cd stub && uv run python tools/export_fixtures.py`.
4. Read it in `Product.fromJson` (`app/jaspr/lib/src/api/models.dart`) and show it in `ProductPage` (`app/jaspr/lib/src/pages/shop_pages.dart`). Add any new label to `Strings` and both languages.
5. Assert it in `app/jaspr/test/ssr_test.dart`.
6. Run `bash scripts/check_web.sh`, `bash scripts/check_stub.sh`, `bash scripts/check_contract.sh`, and, for a visible change, `bash scripts/check_e2e.sh`.

## Develop with hot reload

```bash
docker compose -f deploy/docker-compose.yml --profile dev up --build   # proxy + stub
bash scripts/dev_web.sh                                                # jaspr serve on :8081
```

Open <http://localhost:8080>. The proxy sends `/api/*` to the stub and pages to `jaspr serve`; a saved Dart file shows up after a reload of the page.

In VS Code, the same with the debugger: run the task **Stub + proxy (dev)**, then **F5** (*Site (Jaspr)*, needs the `schultek.jaspr-code` extension). The Jaspr extension passes arguments but no environment variables, so `.vscode/launch.json` gives the settings as `--dart-define-server=GATEWAY_URL=...`; `AppConfig` reads them when the environment variables are not set. The extension also shows *component scopes* (which components run on the server only and which also in the browser) and converts pasted HTML into Jaspr code.

## Files not to edit by hand

- `app/jaspr/lib/*.options.dart` (git-ignored; `dart run build_runner build`)
- `app/jaspr/lib/src/theme/tokens.g.dart` (`python3 scripts/generate_tokens.py`)
- `app/jaspr/test/fixtures/*.json` (`cd stub && uv run python tools/export_fixtures.py`)
- `app/jaspr/pubspec.lock`, `stub/uv.lock`, `e2e/uv.lock` (package managers)

## Other guides

- [AGENTS.md](../AGENTS.md): architecture and rules.
- [testing/README.md](../testing/README.md): tests.
- [scripts/README.md](../scripts/README.md): scripts.
