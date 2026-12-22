# Open one reviewed opal PR from the fork: bash open-pr.sh 307   (or 296, 356, 357, 359, config-spec). Run as N-DucharmeBarth-NOAA.
set -eu
R=N-DucharmeBarth-NOAA/opal; O=N-DucharmeBarth-NOAA
S1B="Stage 1b: new engine|orchestration/opal-stage-1b|claude/opal-stage-1b-orchestrator"
M024="0.2.4 maintenance|orchestration/opal-0.2.4-maintenance|claude/opal-0.2.4-orchestrator"
M1="Configuration contract and stage 1a|orchestration/opal-milestone-1|claude/opal-milestone-1-orchestrator"
case "${1:-}" in
  config-spec) b=config-spec-wave-3; j=$M1;;
  296) b=296-engine-spec; j=$S1B;;
  307) b=307-reference-harness; j=$S1B;;
  356) b=356-recruitment-deviations; j=$M024;;
  357) b=357-raw-inputs-osa-include; j=$M024;;
  359) b=359-bias-adjustment; j=$M024;;
  *) echo "say which: 296, 307, 356, 357, 359 or config-spec"; exit 1;;
esac
M=${j%%|*}; j=${j#*|}; F=${j%%|*}; REF=${j#*|}
if [ "$1" = 296 ] && [ "$(gh api repos/$R/pulls/367 --jq .merged)" != true ]; then echo "PR 367 is not merged yet; open 296 after it"; exit 1; fi
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/$F/prs/$b/pr-draft.md?ref=$REF" > pr.md
tail -n +3 pr.md > body.md
pr=$(gh api repos/$R/pulls -f title="$(head -1 pr.md | sed 's/^# //')" -f head="N-DucharmeBarth:$b" -f base=dev -F maintainer_can_modify=false -F body=@body.md --jq .number)
echo "PR $pr: https://github.com/$R/pull/$pr"
gh issue edit "$pr" --repo $R --milestone "$M" > /dev/null
gh project item-add 1 --owner $O --url "https://github.com/$R/pull/$pr" > /dev/null && echo "added to the milestone and the board"
