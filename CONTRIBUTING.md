# Contributing to Source Academy

Thank you for your interest! The contributor guide is at https://docs.sourceacademy.org/developer/contributing (the language documentation is at https://docs.sourceacademy.org).

In short:
1. Open an issue (or comment on an existing one) before starting larger work.
2. Fork the repository, create a branch in your fork, and make your change.
3. Open a pull request that explains what changed and why. Make sure the CI checks pass.

A repository may have its own `CONTRIBUTING.md`; if so, that one takes precedence.

## Dependency updates

Renovate opens the version updates (one pull request a week for all minor and patch updates; a major update waits for a tick on the Dependency Dashboard issue), and Dependabot opens security updates.

The repository's maintainer team (`<repository>-maintain`) merges both, once the required CI jobs pass and the release notes show nothing breaking. Where there is no such team, an organisation owner does.

Everyone who takes part is expected to follow our [code of conduct](CODE_OF_CONDUCT.md). To report a security problem, see our [security policy](SECURITY.md).
