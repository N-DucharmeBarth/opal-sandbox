# Open one reviewed opal PR from the fork: bash open-pr.sh 307   (or 296). Run as N-DucharmeBarth-NOAA.
set -eu
R=N-DucharmeBarth-NOAA/opal; M="Stage 1b: new engine"; O=N-DucharmeBarth-NOAA
case "${1:-}" in 296) b=296-engine-spec;; 307) b=307-reference-harness;; *) echo "say which: 296 or 307"; exit 1;; esac
if [ "$1" = 296 ] && [ "$(gh api repos/$R/pulls/367 --jq .merged)" != true ]; then echo "PR 367 is not merged yet; open 296 after it"; exit 1; fi
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-stage-1b/prs/$b/pr-draft.md?ref=claude/opal-stage-1b-orchestrator" > pr.md
tail -n +3 pr.md > body.md
pr=$(gh api repos/$R/pulls -f title="$(head -1 pr.md | sed 's/^# //')" -f head="N-DucharmeBarth:$b" -f base=dev -F maintainer_can_modify=false -F body=@body.md --jq .number)
echo "PR $pr: https://github.com/$R/pull/$pr"
gh issue edit "$pr" --repo $R --milestone "$M" > /dev/null
gh project item-add 1 --owner $O --url "https://github.com/$R/pull/$pr" > /dev/null && echo "added to the milestone and the board"
