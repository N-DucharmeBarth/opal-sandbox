#!/usr/bin/env bash
# Sets the README of the "opal roadmap" project and posts a status update.
# Run by the user as N-DucharmeBarth-NOAA in Git Bash (needs the project scope).
set -euo pipefail
O=N-DucharmeBarth-NOAA; P=1; REF=claude/opal-milestone-1-orchestrator
who=$(gh api user --jq .login)
[ "$who" = "$O" ] || { echo "gh is logged in as $who. Run: gh auth switch --user $O"; exit 1; }
D=$(mktemp -d)
for f in project-readme.md status-update.md; do
  gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/wave-3/$f?ref=$REF" | tr -d '\r' > "$D/$f"
done
gh project view $P --owner $O --format json --jq .readme > project-readme-before.md
echo "The old README is saved in $(pwd)/project-readme-before.md"
gh project edit $P --owner $O --readme "$(cat "$D/project-readme.md")" > /dev/null && echo "README updated"
ID=$(gh project view $P --owner $O --format json --jq .id | tr -d '\r')
gh api graphql -f query='mutation($id: ID!, $body: String!) { createProjectV2StatusUpdate(input: {projectId: $id, body: $body, status: ON_TRACK, startDate: "2026-12-17", targetDate: "2027-02-26"}) { statusUpdate { id } } }' -f id="$ID" -f body="$(cat "$D/status-update.md")" > /dev/null && echo "Status update posted"
