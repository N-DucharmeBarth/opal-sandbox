# Post one prepared comment on an opal issue: bash post-issue-comment.sh 312
# Run as N-DucharmeBarth-NOAA. Safe to rerun: a comment with the same first line is not posted twice.
set -eu
n=${1:?say which issue}
R=N-DucharmeBarth-NOAA/opal; O=N-DucharmeBarth-NOAA; REF=claude/opal-1b-orchestrator-2
who=$(gh api user --jq .login | tr -d '\r')
[ "$who" = "$O" ] || { echo "logged in as $who; run: gh auth switch --user $O"; exit 1; }
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT; cd "$t"
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-stage-1b-2/prs/issue-comments/$n.md?ref=$REF" > raw || { echo "$n: the draft could not be read; nothing was posted"; exit 1; }
tr -d '\r' < raw > body.md
mark=$(head -1 body.md)
case "$mark" in '<!-- opal '*) ;; *) echo "$n: the draft has no mark; stopped"; exit 1;; esac
gh api "repos/$R/issues/$n/comments?per_page=100" --jq '.[].body' > old.txt
if grep -qF -- "$mark" old.txt; then echo "$n: already there"; exit 0; fi
gh api "repos/$R/issues/$n/comments" -F body=@body.md --jq .html_url
