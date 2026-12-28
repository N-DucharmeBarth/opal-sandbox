# Replaces the text of issue 380 (composition tails). Run as N-DucharmeBarth-NOAA. Safe to run twice.
set -eu
R=N-DucharmeBarth-NOAA/opal
[ "$(gh api user --jq .login | tr -d '\r')" = N-DucharmeBarth-NOAA ] || { echo "Wrong login. Run: gh auth switch --user N-DucharmeBarth-NOAA"; exit 1; }
gh api "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-23/issue-truncate-tails.md?ref=claude/opal-milestone-1-orchestrator" -H "Accept: application/vnd.github.raw" > issue-380.md
grep -q "Decision (2026-12-23)" issue-380.md || { echo "Text not downloaded; nothing changed"; exit 1; }
gh issue edit 380 --repo $R --body-file issue-380.md
