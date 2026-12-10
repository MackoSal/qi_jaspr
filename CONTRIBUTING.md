# Contributing

Thanks for contributing. This repository is a reusable template for server-rendered websites built with Jaspr; keep changes broadly useful to projects created from it.

## Before opening a pull request

1. Read [AGENTS.md](AGENTS.md) for the architecture and repository rules.
2. Run the checks from [Testing](testing/README.md). The pre-commit hook runs the fast ones; run `bash scripts/check_e2e.sh` when a change affects pages, the stub, or the deployment files.
3. Keep [the API contract](contract/openapi.yaml), the stub, and the test fixtures in step: change the contract first, then the stub, then export the fixtures.
4. Update the beginner guides when a command, workflow, or template setup changes.

Pull requests should explain the user-visible change and the checks performed. Keep unrelated formatting and generated-file changes out of the diff.

## Development environment

The recommended environment is the [Dev Container](docs/DEVELOPMENT_CONTAINER.md), which shares its pinned toolchain with CI.
