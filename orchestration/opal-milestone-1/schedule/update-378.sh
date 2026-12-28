# Replaces the text of issue 378 (readability). Run as N-DucharmeBarth-NOAA. Safe to run twice.
set -eu
R=N-DucharmeBarth-NOAA/opal
[ "$(gh api user --jq .login | tr -d '\r')" = N-DucharmeBarth-NOAA ] || { echo "Wrong login. Run: gh auth switch --user N-DucharmeBarth-NOAA"; exit 1; }
gh api "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/issue-draft-39-readability.md?ref=claude/opal-milestone-1-orchestrator" -H "Accept: application/vnd.github.raw" > issue-378.md
grep -q "single_value()" issue-378.md || { echo "Text not downloaded; nothing changed"; exit 1; }
gh issue edit 378 --repo $R --body-file issue-378.md
