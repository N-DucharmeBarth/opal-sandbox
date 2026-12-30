# Gives PR 423 its new title and text (documentation only). Run as N-DucharmeBarth-NOAA. Safe to rerun.
set -eu
R=N-DucharmeBarth-NOAA/opal
[ "$(gh api user --jq .login | tr -d '\r')" = N-DucharmeBarth-NOAA ] || { echo "run: gh auth switch --user N-DucharmeBarth-NOAA"; exit 1; }
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/prs/benchmark-build-check/pr-draft.md?ref=claude/opal-milestone-1-orchestrator" | tr -d '\r' > pr423.md
[ -s pr423.md ] || { echo "text not downloaded"; exit 1; }
tail -n +3 pr423.md > body423.md
gh pr edit 423 --repo $R --title "$(head -1 pr423.md | sed 's/^# //')" --body-file body423.md
