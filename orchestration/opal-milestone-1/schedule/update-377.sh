# Replaces the title and text of issue 377 (sigma_r). Run as N-DucharmeBarth-NOAA. Safe to run twice.
set -eu
R=N-DucharmeBarth-NOAA/opal
[ "$(gh api user --jq .login | tr -d '\r')" = N-DucharmeBarth-NOAA ] || { echo "Wrong login. Run: gh auth switch --user N-DucharmeBarth-NOAA"; exit 1; }
gh api "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/issue-draft-38-sigma-r-penalty.md?ref=claude/opal-milestone-1-orchestrator" -H "Accept: application/vnd.github.raw" > issue-377.md
grep -q "both methods" issue-377.md || { echo "Text not downloaded; nothing changed"; exit 1; }
gh issue edit 377 --repo $R --title "Estimate sigma_r in penalised fits: one function, updating it between refits or with the Stock Synthesis weighting" --body-file issue-377.md
