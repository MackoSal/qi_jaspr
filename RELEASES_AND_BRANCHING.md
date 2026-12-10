# Release and Branching Strategy

This document describes the collaboration rules using Git and the current release state of the `qi_jaspr` template.

## 1. Branching Strategy (GitHub Flow)

We use a simplified **GitHub Flow** model. This is a good compromise between safety and avoiding excessive bureaucracy in a small team.

### Main Rules:
- **`master` is sacred**: The `master` branch must always be in a state that builds and passes all CI checks. The repository maintainer can work directly on `master`, but for larger changes, feature branches are highly recommended.
- **Other Developers (Collaborators)**: Anyone else contributing to the project must **NEVER** push code directly to `master`.
- **Feature Branches**: Every new feature or bug fix is created on a new branch from `master` (e.g., `git checkout -b feature/course-pages` or `fix/cart-badge`).
- **Pull Requests (PR)**: When the work on a branch is ready, the developer opens a Pull Request to `master`. GitHub Actions then runs all checks, including the end-to-end tests.
- **Code Review**: The branch is merged into `master` only after the Pull Request is approved by the repository maintainer and the CI pipeline is green.

## 2. Releases

The template does not publish releases yet. CI builds the production web image (`deploy/Dockerfile.web`) and the stub image on every push and pull request, so a broken build is caught early, but the images are not pushed to a registry.

How a website made from this template is released and deployed (image registry, hosting, environments, secrets) is decided per project. The open work is tracked in [TEMPLATE_TODO.md](TEMPLATE_TODO.md).

The stub backend in `stub/` is a development and test tool and is never released or deployed.
