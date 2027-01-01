# Post one drafted opal issue: bash post-issue.sh fecundity   (or average-q, parallel, opaka, setup, length, workspace)
# Run as N-DucharmeBarth-NOAA. Safe to rerun: an issue with the same title is not posted twice.
set -eu
R=N-DucharmeBarth-NOAA/opal; O=N-DucharmeBarth-NOAA; REF=claude/opal-1b-orchestrator-2
case "${1:-}" in
  length) f=issue-draft-02-length-within-age.md; m="Stage 1b: new engine";;
  setup) f=issue-draft-03-setup-gaps.md; m="Stage 1b: new engine";;
  fecundity) f=issue-draft-05-default-fecundity.md; m="Stage 1b: new engine";;
  opaka) f=issue-draft-04-opaka-growth.md; m="Stage 1b: new engine";;
  workspace) f=issue-draft-01-fields-from-workspace.md; m="Stage 1b: new engine";;
  average-q) f=issue-draft-07-integrate-catchability.md; m="Stage 1b: new engine";;
  parallel) f=issue-draft-06-parallel.md; m="";;   # after stage 1b: no milestone
  *) echo "say which: average-q, parallel, fecundity, opaka, setup, length or workspace"; exit 1;;
esac
who=$(gh api user --jq .login | tr -d '\r')
[ "$who" = "$O" ] || { echo "logged in as $who; run: gh auth switch --user $O"; exit 1; }
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT; cd "$t"
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-stage-1b-2/$f?ref=$REF" | tr -d '\r' > issue.md
title=$(head -1 issue.md | sed 's/^# //')
[ -n "$title" ] || { echo "could not read the draft"; exit 1; }
tail -n +3 issue.md > body.md
gh issue list --repo $R --state all --limit 1000 --json title,url --jq '.[] | .url + " " + .title' | tr -d '\r' > all.txt
old=$(awk -v t="$title" '{u = $1; sub(/^[^ ]* /, ""); if ($0 == t) {print u; exit}}' all.txt)
if [ -n "$old" ]; then echo "already posted: $old"; url=$old; else
  url=$(gh issue create --repo $R --title "$title" --body-file body.md | tr -d '\r' | tail -1); echo "posted: $url"
fi
[ -z "$m" ] || gh issue edit "$url" --milestone "$m" > /dev/null
gh project item-add 1 --owner $O --url "$url" > /dev/null
echo "added to the board${m:+ and the milestone}"
