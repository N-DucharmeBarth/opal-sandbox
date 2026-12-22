#!/usr/bin/env bash
# Deletes finished throwaway branches (tmp-*) on the fork N-DucharmeBarth/opal.
# Every one is contained in opal's dev or archived in this folder. A branch is
# deleted only if it still points at the commit recorded in branches-to-delete.txt.
# Needs the N-DucharmeBarth account:  gh auth switch --user N-DucharmeBarth
set -euo pipefail
F=N-DucharmeBarth/opal
who=$(gh api user --jq .login)
if [ "$who" != N-DucharmeBarth ]; then
  echo "gh is logged in as $who. Run: gh auth switch --user N-DucharmeBarth   (or gh auth login), then this script again."; exit 1
fi
L=$(mktemp)
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/fork-archive/branches-to-delete.txt?ref=claude/opal-milestone-1-orchestrator" | tr -d '\r' > "$L"
n=0
while read -r b sha <&3; do
  now=$(gh api "repos/$F/git/ref/heads/$b" --jq .object.sha 2>/dev/null </dev/null | tr -d '\r' || true)
  case "$now" in
    "$sha") gh api -X DELETE "repos/$F/git/refs/heads/$b" </dev/null >/dev/null && n=$((n+1)) && echo "deleted $b";;
    "$b"|""|*"Not Found"*) echo "already gone: $b";;
    *) echo "KEPT $b: it has moved since the list was made";;
  esac
done 3< "$L"
echo "Deleted $n branches."
