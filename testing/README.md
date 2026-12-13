# Testing

Four layers, from fast to slow. The first three run in the pre-commit hook and in CI; the end-to-end tests run in CI and by hand.

## 1. Site: `bash scripts/check_web.sh`

Runs in `app/jaspr`: `build_runner` (generates the git-ignored options files), `dart format`, `dart analyze --fatal-infos`, then:

| Tests | Runs on | Checks |
| --- | --- | --- |
| `test/unit_test.dart` | VM | language negotiation, money and date formatting, `SitePaths`, safe Markdown (no raw HTML, no `javascript:` links), configuration errors |
| `test/gateway_client_test.dart` | VM | every model parses the fixtures exported from the stub; only `Cookie` and `Accept-Language` are forwarded; gateway errors become `ApiException` with the right status; an unreachable gateway is a 503 |
| `test/ssr_test.dart` | VM | server rendering of whole pages: redirects, 404s, `<html lang>`, canonical, hreflang, Open Graph, island markers, cache headers, login redirect, personal pages with a session cookie, the 503 page, the Atom feed and sitemap parsed as XML |
| `test/browser/` | headless Chrome | the `@client` islands render and keep a working plain form |

The server-rendering tests call `renderComponent` with request headers, because `testServer` of `jaspr_test` 0.23.5 cannot send headers or cookies. The gateway is a `MockClient` that answers from `test/fixtures/`, which are the stub's real responses.

Chrome comes from `CHROME_EXECUTABLE`, or `google-chrome`/`chromium` on `PATH`. Without one, the browser tests are skipped with a warning; in CI a missing browser fails the check.

## 2. Stub and e2e code: `bash scripts/check_stub.sh`

`ruff` lint and format for `stub/` and `e2e/`, then the stub's `pytest` suite:

- flows: login with an HttpOnly cookie, wrong password, unavailable and slow accounts, no open redirects, logout, the `Origin` check, cart by JSON and by form, quantity validation, checkout rules, payment and cancellation, webhook signature and idempotency, private orders;
- every JSON response is validated against the schema in `contract/openapi.yaml`;
- `test_contract_fuzz.py`: [schemathesis](https://schemathesis.readthedocs.io/) generates requests for every read-only operation of the contract and checks status codes and response schemas.

## 3. Generated files: `bash scripts/check_contract.sh`

- `contract/openapi.yaml` is a valid OpenAPI document;
- `app/jaspr/test/fixtures/*.json` equal what the stub answers now;
- `app/jaspr/lib/src/theme/tokens.g.dart` matches `design/tokens/tokens.json`;
- the skills and role agents in `.claude/` have valid frontmatter, and `.github/skills` links to `.claude/skills`.

## 4. End to end: `bash scripts/check_e2e.sh`

Builds and starts the `full` Compose profile (proxy + production site image + stub), then runs `e2e/tests/` with Playwright (Chromium):

- `/` redirects by language; the switcher changes path and `lang`;
- **with JavaScript turned off**, product and blog pages show their content (proof of server rendering), and "add to cart" works through the plain form;
- sign in with a wrong and a right password, sign out;
- an unavailable account shows a friendly message;
- "add to cart" with JavaScript stays on the page and updates the cart badge;
- checkout → fake provider → paid or cancelled order; checkout asks for sign-in and returns to the cart;
- unknown pages answer 404;
- no console errors or uncaught exceptions on the main pages.

`--keep` leaves the stack running at <http://localhost:8080>. Each test starts from the stub's seed data (`POST /api/__test/reset`).

## Scripts' own tests

`python3 -m unittest discover -s scripts/tests -v` tests `scripts/rename_project.py` on a temporary copy of the repository. Run it by hand after changing the script; it is not part of CI or the hook.
