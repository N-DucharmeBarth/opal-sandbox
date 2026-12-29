# Post the yellowfin correction on #377: bash post-377-texts.sh
# With the word "bias" after it, also the issue on opal_bias_adjust().
# Run as N-DucharmeBarth-NOAA. Safe to rerun: nothing is posted twice.
set -eu
R=N-DucharmeBarth-NOAA/opal; O=N-DucharmeBarth-NOAA; REF=claude/opal-1b-orchestrator-2
RAW="repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-stage-1b-2"
who=$(gh api user --jq .login | tr -d '\r')
[ "$who" = "$O" ] || { echo "logged in as $who; run: gh auth switch --user $O"; exit 1; }
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT; cd "$t"
gh api "repos/$R/issues/377/comments?per_page=100" --jq '.[] | .html_url + " " + (.body | split("\n")[0])' | tr -d '\r' > old.txt
if grep -F 'Correction to the yellowfin result' old.txt; then echo "already posted, see above"; else
  gh api -H "Accept: application/vnd.github.raw" "$RAW/prs/377-tune-sigma-r/issue-comment-yellowfin.md?ref=$REF" | tr -d '\r' > c.md
  [ -s c.md ] || { echo "could not read the draft"; exit 1; }
  gh api "repos/$R/issues/377/comments" -F body=@c.md --jq '"posted: " + .html_url'
fi
[ "${1:-}" = bias ] || exit 0
gh api -H "Accept: application/vnd.github.raw" "$RAW/post-issue.sh?ref=$REF" > post-issue.sh
bash post-issue.sh bias
