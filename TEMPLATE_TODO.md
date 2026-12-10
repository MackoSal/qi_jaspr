# Potential template improvements

This list records possible follow-up work. These items are not commitments or current requirements.

1. **Upgrade to Jaspr 0.24 when it is stable.** It brings Server Components (less JavaScript for islands with server-rendered children) and renames `Component.wrapElement()` to `Component.apply()`. Upgrade `jaspr`, `jaspr_router`, `jaspr_builder`, `jaspr_test`, `jaspr_lints`, and the Dart SDK pin (3.14 needs the newer `jaspr_builder`) together, in `pubspec.yaml`, `.devcontainer/Dockerfile`, and `deploy/Dockerfile.web`.
2. **Backend template `qi_backend`.** Rust gateway and services (Python where it has the better tools, for example the CMS), owning `contract/openapi.yaml`. Then a `qi_stack` repository (or Compose profile) that runs the site against the real backend for full-stack end-to-end tests.
3. **CMS and admin panel for non-technical editors** in the backend (for example Django admin or Wagtail), with preview of unpublished content.
4. **Courses section:** access granted by a paid order, lessons, video from an external host with signed URLs, progress.
5. **Translated path segments** (`/pl/sklep` and `/en/shop`) if SEO needs them; today the segments are English in both languages and only content slugs are translated. Optionally remember the chosen language in a cookie for `/`.
6. **Caching on the proxy** for public pages (they already send `Cache-Control: public, max-age=60`), and measuring the Jaspr server under load (k6 or wrk) before production.
7. **Accessibility and performance gates:** axe checks in the end-to-end tests and Lighthouse CI for SEO and performance budgets.
8. **Release process:** publish the site image to a registry on tags and document a deployment (reverse proxy with HTTPS, `__Host-` cookies, environment variables).
9. **Security headers:** a Content Security Policy for the site (scripts only from the site's origin) and HSTS on the proxy.
10. **Shared Dart code with `qi_flutter`:** a package with models and validation that both the site and the Flutter apps use.
