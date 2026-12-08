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
2. Add a CI workflow if the repository has code, and add `dependabot.yml` for
   grouped version updates.
3. Check that the repository shows the organisation `SECURITY.md` (Security tab).
