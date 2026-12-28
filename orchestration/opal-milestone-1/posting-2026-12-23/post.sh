#!/usr/bin/env bash
# Posts the three issues and the comments of the audit of 2026-12-23. Needs the N-DucharmeBarth-NOAA login. Safe to run twice.
set -euo pipefail
R=N-DucharmeBarth-NOAA/opal
[ "$(gh api user --jq .login | tr -d '\r')" = N-DucharmeBarth-NOAA ] || { echo "Wrong login. Run: gh auth switch --user N-DucharmeBarth-NOAA"; exit 1; }
D=$(mktemp -d)
get() { gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-23/$1?ref=claude/opal-milestone-1-orchestrator" > "$D/$1"; }
gh issue list --repo $R --state all --limit 500 --json title,number --jq '.[] | "\(.number)\t\(.title)"' | tr -d '\r' > "$D/titles.txt"
issue() { # file, title, milestone or empty
  local n; n=$(awk -F'\t' -v t="$2" '$2 == t {print $1; exit}' "$D/titles.txt")
  if [ -n "$n" ]; then echo "Already posted: #$n $2"; return; fi
  get "$1"
  if [ -n "$3" ]; then gh issue create --repo $R --title "$2" --milestone "$3" --body-file "$D/$1"
  else gh issue create --repo $R --title "$2" --body-file "$D/$1"; fi
}
comment() {
  if gh issue view "$1" --repo $R --json comments --jq '.comments[].body' | grep -qF "From the audit of recorded follow-ups (2026-12-23)"; then echo "#$1: already posted"
  else get "comment-$1.md"; gh issue comment "$1" --repo $R --body-file "$D/comment-$1.md"; fi
}
issue issue-silent-changes.md "Say when opal changes a model: dropped initial state, bias adjustment of fixed deviations, default priors, bundled map" "Configuration contract and stage 1a"
issue issue-truncate-tails.md "Composition tails = \"truncate\" pools observed fish but drops predicted ones" "Stage 1b: new engine"
issue issue-interface-conveniences.md "Shorter ways to do common things in a configuration" ""
for n in 299 301 305 306 309 311 312 316 365; do comment $n; done
echo "All done."
