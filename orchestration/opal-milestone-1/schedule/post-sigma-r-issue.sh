# Posts the sigma_r issue once. Run as N-DucharmeBarth-NOAA. Safe to run twice.
set -eu
R=N-DucharmeBarth-NOAA/opal
[ "$(gh api user --jq .login | tr -d '\r')" = N-DucharmeBarth-NOAA ] || { echo "Wrong login. Run: gh auth switch --user N-DucharmeBarth-NOAA"; exit 1; }
T="Penalised fits underestimate sigma_r: weight log(sigma_r) by the bias adjustment, as Stock Synthesis does"
N=$(gh issue list --repo $R --state all --limit 500 --json title,number --jq ".[] | select(.title==\"$T\") | .number" | tr -d '\r')
if [ -n "$N" ]; then echo "Already posted: #$N"; exit 0; fi
D=$(mktemp -d)
gh api "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/issue-draft-38-sigma-r-penalty.md?ref=claude/opal-milestone-1-orchestrator" -H "Accept: application/vnd.github.raw" > "$D/i.md"
gh issue create --repo $R --title "$T" --milestone "Stage 1b: new engine" --body-file "$D/i.md"
