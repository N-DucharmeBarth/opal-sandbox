#!/usr/bin/env bash
# Run by the user in Git Bash. Merges 354, posts one issue and one comment,
# updates the text of PR 367 and opens PR 356. Stops at the first error.
set -euo pipefail
R=N-DucharmeBarth-NOAA/opal
get() { gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/$1?ref=claude/opal-milestone-1-orchestrator" > "$2"; }
D=$(mktemp -d)
get opal-0.2.4-maintenance/issue-draft-dm-rounding-message.md "$D/issue.md"
get opal-milestone-1/posting-2026-12-22/comment-348.md "$D/c348.md"
get opal-milestone-1/prs/design-wave-3/pr-draft.md "$D/pr367.md"
get opal-milestone-1/schedule/open-pr.sh "$D/open-pr.sh"
sed -i '1{/^# /d}' "$D/pr367.md"
if [ "$(gh pr view 354 --repo $R --json state --jq .state)" = OPEN ]; then
  gh pr merge 354 --repo $R --merge; echo "354 merged"
else echo "354 is already merged or closed"; fi
T="Say when Dirichlet-multinomial rounding distorts composition samples"
N=$(gh issue list --repo $R --state all --limit 100 --json title,number --jq ".[] | select(.title==\"$T\") | .number")
if [ -z "$N" ]; then gh issue create --repo $R --title "$T" --body-file "$D/issue.md"; else echo "The rounding issue is already posted: #$N"; fi
if gh issue view 348 --repo $R --json comments --jq '.comments[].body' | grep -q "Naming decision (2026-12-22)"; then
  echo "The comment on 348 is already posted"
else gh issue comment 348 --repo $R --body-file "$D/c348.md"; fi
gh pr edit 367 --repo $R --body-file "$D/pr367.md"
bash "$D/open-pr.sh" 356
echo "Done."
