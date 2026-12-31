# Post the drafted comments on opal's stage 1b issues, one per issue: bash post-comments.sh
# Run as N-DucharmeBarth-NOAA. Safe to rerun: an issue that has its comment is left alone.
set -eu
R=N-DucharmeBarth-NOAA/opal; O=N-DucharmeBarth-NOAA; REF=claude/opal-1b-orchestrator-2
P=repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-stage-1b-2/prs/plan-check-comments
mark='<!-- opal 1b plan check 2026-12-30 -->'
who=$(gh api user --jq .login | tr -d '\r')
[ "$who" = "$O" ] || { echo "logged in as $who; run: gh auth switch --user $O"; exit 1; }
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT; cd "$t"
for n in 281 302 303 306 308 309 310 311 314 360 361 362 373 398; do
  gh api -H "Accept: application/vnd.github.raw" "$P/$n.md?ref=$REF" | tr -d '\r' > body.md
  grep -qF "$mark" body.md || { echo "$n: could not read the draft; stopped"; exit 1; }
  gh api "repos/$R/issues/$n/comments?per_page=100" --jq '.[].body' > old.txt
  if grep -qF "$mark" old.txt; then echo "$n: already there"; continue; fi
  gh api "repos/$R/issues/$n/comments" -F body=@body.md --jq .html_url
done
echo "all done"
