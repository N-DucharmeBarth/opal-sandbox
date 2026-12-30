# Replaces the title-less body of an open PR by its current draft: bash update-pr-text.sh 402. Run as N-DucharmeBarth-NOAA. Safe to rerun.
set -eu
R=N-DucharmeBarth-NOAA/opal
case "${1:-}" in
  402) f=orchestration/opal-stage-1b/prs/298-engine-inputs/pr-draft.md; ref=claude/opal-stage-1b-orchestrator; b=298-engine-inputs;;
  404) f=orchestration/opal-milestone-1/prs/388-no-standard-errors/pr-draft.md; ref=claude/opal-milestone-1-orchestrator; b=388-no-standard-errors;;
  *) echo "say which: 402, 404"; exit 1;;
esac
who=$(gh api user --jq .login | tr -d '\r')
[ "$who" = N-DucharmeBarth-NOAA ] || { echo "logged in as $who; run: gh auth switch --user N-DucharmeBarth-NOAA"; exit 1; }
[ "$(gh api "repos/$R/pulls/$1" --jq .head.ref | tr -d '\r')" = "$b" ] || { echo "PR $1 is not $b; nothing changed"; exit 1; }
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/$f?ref=$ref" | tr -d '\r' > pr.md
grep -q '^## What this changes' pr.md || { echo "Text not downloaded; nothing changed"; exit 1; }
tail -n +3 pr.md > body.md
gh api -X PATCH "repos/$R/pulls/$1" -F body=@body.md --jq .html_url
