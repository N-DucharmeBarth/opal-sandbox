# Replaces the description of PR 382 (says that the new engine does not round). Run as N-DucharmeBarth-NOAA. Safe to run twice.
set -eu
R=N-DucharmeBarth-NOAA/opal
[ "$(gh api user --jq .login | tr -d '\r')" = N-DucharmeBarth-NOAA ] || { echo "Wrong login. Run: gh auth switch --user N-DucharmeBarth-NOAA"; exit 1; }
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/prs/369-dm-rounding-message/pr-body.md?ref=claude/opal-milestone-1-orchestrator" > pr-382.md
grep -q "current engine only" pr-382.md || { echo "Text not downloaded; nothing changed"; exit 1; }
gh api -X PATCH repos/$R/pulls/382 -F body=@pr-382.md --jq '"updated: " + .html_url'
