# Development container

The toolchain image `ghcr.io/mackosal/qi_jaspr-devcontainer:1` is shared by the VS Code Dev Container and the `web` and `stub` CI jobs, so local checks run with the same tools as CI.

Pinned versions (`.devcontainer/Dockerfile`):

| Tool | Version | Also pinned in |
| --- | --- | --- |
| Dart SDK | 3.13.4 | `app/jaspr/pubspec.yaml` (`<3.14.0`), `deploy/Dockerfile.web` |
| Jaspr CLI | 0.23.5 | `deploy/Dockerfile.web`, `app/jaspr/pubspec.yaml` (Jaspr packages) |
| uv | 0.11.6 | `deploy/Dockerfile.stub`, `.github/workflows/ci.yml` |
| Python | 3.12 (installed by uv) | `stub/.python-version`, `e2e/.python-version`, `deploy/Dockerfile.stub` |
| Google Chrome | current stable at image build | used by `dart test -p chrome` |

Keep a version change in all listed places in one commit.

## Open the repository in the container

1. Install Docker and the VS Code **Dev Containers** extension.
2. Open the repository and choose **Reopen in Container**.
3. `postCreateCommand` fetches the Dart and Python dependencies and generates the Jaspr options files.
4. Docker commands (`scripts/check_e2e.sh`, Compose) use the host's Docker through the `docker-outside-of-docker` feature.

## Image maintenance

`.github/workflows/publish-devcontainer.yml` builds the image and runs a smoke test (`scripts/build_devcontainer_image.sh`) on pull requests that touch the Dockerfile or the image scripts. On `master` of the template repository it also publishes `:1` and a `:<commit-sha>` tag. `:1` is a moving tag; pin the SHA tag or a digest for a fixed environment.

The workflow publishes only when the repository ID matches the one in `PUBLISH`. Set it once after creating the template repository on GitHub: `gh api repos/<owner>/<repo> -q .id`. Until the image exists, the `web` and `stub` CI jobs cannot pull it; publish it once (push to `master` or run the workflow by hand), then re-run CI.

## Publishing a project-specific image

A website created from the template normally keeps the shared image. To publish its own:

1. Put the project's repository ID in `PUBLISH` in `publish-devcontainer.yml`.
2. Point `.devcontainer/devcontainer.json` and the `container.image` of `.github/workflows/ci.yml` at `ghcr.io/<owner>/<repo>-devcontainer:1` (lowercase).
3. Add the `docker` entry for `/.devcontainer` back to `.github/dependabot.yml`.
4. Run the workflow and make the package public in the GitHub package settings, or give the repository access to it.
