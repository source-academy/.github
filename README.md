# source-academy/.github

Documentation: <https://docs.sourceacademy.org>.

Organisation profile (`profile/README.md`) and default community health files
(`SECURITY.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, issue and pull-request templates) for every
repository that has none of its own.

## Checklist for a new repository

A new repository inherits the organisation security configuration
("Source Academy baseline": Dependabot, CodeQL, secret scanning, push protection,
private vulnerability reporting). The rest is manual, because organisation-wide
rulesets and organisation-wide merge settings are not available on our plan:

1. Run `scripts/apply-baseline.sh --apply <repo>`. It enables **Automatically delete
   head branches** and creates the default-branch ruleset (pull request required,
   no force push, no deletion).
2. Add a CI workflow if the repository has code. For dependency updates add a
   `renovate.json` that extends the shared preset (see below), and no
   `dependabot.yml`: Dependabot is kept for security updates only.
3. Check that the repository shows the organisation `SECURITY.md` (Security tab).

## Dependency updates

Renovate opens the version updates; Dependabot (part of the baseline above) handles
security updates and alerts only. The shared Renovate preset is `default.json`: one pull
request a week for all minor and patch updates, a five-day wait after a release, and major
updates only when someone ticks them on the repository's Dependency Dashboard issue.

A repository uses it with this `renovate.json`, adding only what is its own:

```json
{
  "$schema": "https://docs.renovatebot.com/renovate-schema.json",
  "extends": ["github>source-academy/.github"]
}
```

The Renovate GitHub App must be installed on the repository by an organisation owner.

## Stale pull requests and issues

`.github/workflows/stale.yml` is shared. A pull request with no activity for six months,
or an issue with none for a year, gets a comment, and is closed 30 days later unless
somebody responds. It can be reopened, and no branch is deleted. The label `pinned`
exempts either one.

A repository uses it with this `.github/workflows/stale.yml`:

```yaml
name: Stale

on:
  schedule:
    - cron: '17 3 * * *'
  workflow_dispatch:
    inputs:
      debug-only:
        description: Only log what would happen, without commenting, labelling or closing
        type: boolean
        default: true

permissions:
  actions: write
  issues: write
  pull-requests: write

jobs:
  stale:
    uses: source-academy/.github/.github/workflows/stale.yml@main
    with:
      debug-only: ${{ inputs.debug-only || false }}
```

A manual run only logs what would happen, unless you untick `debug-only`.
