# Deletes finished branches of the fork (merged-fork-branches.tsv, made 2026-12-27; to be made again at the close): merged into upstream, or replaced tmp-* branches.
# Not in the list: branches of open work, tmp-298-spec-tests (stage 6), tmp-340-reference-results (until #340 part B), Length-dim-dynamics, copilot/dev, explore/*.
# A branch that has moved since is left. Needs the fork owner's login: gh auth switch --user N-DucharmeBarth. Safe to run twice.
set -eu
F=N-DucharmeBarth/opal
[ "$(gh api user --jq .login | tr -d '\r')" = N-DucharmeBarth ] || { echo "Wrong login. Run: gh auth switch --user N-DucharmeBarth"; exit 1; }
gh api "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/schedule/merged-fork-branches.tsv?ref=claude/opal-milestone-1-orchestrator" -H "Accept: application/vnd.github.raw" | tr -d '\r' > merged.tsv
[ -s merged.tsv ] || { echo "List not downloaded; nothing deleted"; exit 1; }
n=0
while IFS="$(printf '\t')" read -r b sha; do
  case $b in dev|main|gh-pages|release-*|"") continue;; esac
  now=$(gh api "repos/$F/git/ref/heads/$b" --jq .object.sha 2>/dev/null < /dev/null | tr -d '\r') || true
  if [ "$now" != "$sha" ]; then echo "left: $b (gone or changed)"; continue; fi
  gh api -X DELETE "repos/$F/git/refs/heads/$b" < /dev/null && n=$((n+1))
done < merged.tsv
echo "deleted $n branches"
