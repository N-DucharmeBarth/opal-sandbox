# Posts the "add your own form" issue, or updates its text when it is there. Run as N-DucharmeBarth-NOAA. Safe to run twice.
set -eu
R=N-DucharmeBarth-NOAA/opal
[ "$(gh api user --jq .login | tr -d '\r')" = N-DucharmeBarth-NOAA ] || { echo "Wrong login. Run: gh auth switch --user N-DucharmeBarth-NOAA"; exit 1; }
T="Tutorial: add your own form (selectivity, growth, stock-recruit, natural mortality)"
N=$(gh issue list --repo $R --state all --limit 500 --json title,number --jq ".[] | select(.title==\"$T\") | .number" | tr -d '\r')
gh api "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/issue-draft-40-add-your-own-form.md?ref=claude/opal-milestone-1-orchestrator" -H "Accept: application/vnd.github.raw" > issue-own-form.md
grep -q "decided 2026-12-23" issue-own-form.md || { echo "Text not downloaded; nothing changed"; exit 1; }
if [ -n "$N" ]; then gh issue edit "$N" --repo $R --body-file issue-own-form.md; exit 0; fi
gh issue create --repo $R --title "$T" --label documentation --body-file issue-own-form.md
