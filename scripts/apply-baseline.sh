#!/usr/bin/env bash
# Apply the Source Academy repository baseline to every active repository:
#   1. delete head branches after merge
#   2. a ruleset on the default branch: pull request required, no force push, no deletion
#
# Organisation-wide rulesets need GitHub Team, so this script does it per repository.
# Run it from time to time (and after creating a repository) to cover new repositories.
#
# Usage:
#   scripts/apply-baseline.sh                 # dry run: only prints what it would do
#   scripts/apply-baseline.sh --apply         # make the changes
#   scripts/apply-baseline.sh --apply repo1 repo2   # only these repositories
#
# Needs: gh (logged in as an organisation owner), jq.
# Repositories that already have branch protection or any ruleset are left alone.
# Repositories in EXCLUDE (deployment repositories that may push to their default
# branch) are skipped; review them by hand. Override with EXCLUDE="" or EXCLUDE="a b".

set -euo pipefail

ORG="${ORG:-source-academy}"
EXCLUDE="${EXCLUDE-sourceacademy.org docs.sourceacademy.org source-academy.github.io}"
RULESET_NAME="Default branch baseline"

apply=false
if [ "${1:-}" = "--apply" ]; then apply=true; shift; fi
if [ "$#" -gt 0 ]; then repos="$*"
else repos=$(gh repo list "$ORG" --no-archived --limit 500 --json name --jq '.[].name'); fi

ruleset_json=$(jq -n --arg name "$RULESET_NAME" '{
  name: $name, target: "branch", enforcement: "active",
  conditions: {ref_name: {include: ["~DEFAULT_BRANCH"], exclude: []}},
  bypass_actors: [{actor_id: 1, actor_type: "OrganizationAdmin", bypass_mode: "pull_request"}],
  rules: [
    {type: "deletion"},
    {type: "non_fast_forward"},
    {type: "pull_request", parameters: {
      required_approving_review_count: 0, dismiss_stale_reviews_on_push: false,
      require_code_owner_review: false, require_last_push_approval: false,
      required_review_thread_resolution: false}}
  ]}')

say() { if $apply; then echo "$1"; else echo "[dry run] $1"; fi; }

for r in $repos; do
  api="repos/$ORG/$r"
  branch=$(gh api "$api" --jq .default_branch)

  if [ "$(gh api "$api" --jq .delete_branch_on_merge)" != "true" ]; then
    say "$r: enable delete-branch-on-merge"
    $apply && gh api -X PATCH "$api" -F delete_branch_on_merge=true >/dev/null
  fi

  case " $EXCLUDE " in *" $r "*) echo "$r: excluded, review by hand"; continue;; esac
  if gh api "$api/branches/$branch/protection" >/dev/null 2>&1; then
    echo "$r: $branch already has branch protection, skipped"; continue; fi
  if [ "$(gh api "$api/rulesets" --jq length)" != "0" ]; then
    echo "$r: already has a ruleset, skipped"; continue; fi

  say "$r: create ruleset '$RULESET_NAME' on $branch"
  $apply && echo "$ruleset_json" | gh api -X POST "$api/rulesets" --input - >/dev/null
done
