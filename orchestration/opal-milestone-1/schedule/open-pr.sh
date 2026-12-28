# Open one reviewed opal PR from the fork: bash open-pr.sh 369   (or 297, 348, 379 when I say they are ready). Run as N-DucharmeBarth-NOAA. Safe to rerun.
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
  369) b=369-dm-rounding-message; j=$M024;;
  297) b=297-form-registry; j=$S1B;;
  298) b=298-engine-inputs; j=$S1B;;
  298b) b=298-engine-records; j=$S1B;;
  299) b=299-engine-core; j=$S1B;;
  main-into-dev) b=main-into-dev-0.2.4; j=$M024; d=main-into-dev; m="Configuration contract and stage 1a";;
  build-check) b=benchmark-build-check; j=$M1; m="Stage 1b: new engine";;
  baseline) b=benchmark-baseline-2026-12; j=$M1; m="Stage 1b: new engine";;
  300) b=300-likelihoods; j=$S1B;;
  close) b=stage-1a-close; j=$M1; m="Stage 1b: new engine";;
  test-times) b=300-test-times; j=$S1B;;
  9002) b=dev-9002-bet-article; j=$M024; m="Stage 1b: new engine";;
  348) b=348-fit-outputs-by-name; j=$M1;;
  379) b=379-silent-changes; j=$M1;;
  peak-memory-gate) b=peak-memory-gate; j=$M1;;
  388) b=388-no-standard-errors; j=$M1;;
  stage-1a-cleanup) b=stage-1a-cleanup; j=$M1;;
  benchmark-bet-fit) b=benchmark-bet-fit; j=$M1;;
  prior-moved-message) b=prior-moved-message; j=$M1;;
  340) b=340-random-effects-reference; j=$M1; m="Stage 1b: new engine";;
  credit) b=credit-borrowed-work; j=$M1; d=credit-audit;;
  380) b=380-truncate-warning; j=$M024;;
  320) b=320-article-named-outputs; j=$M1; d=320-article;;
  *) echo "say which: close"; exit 1;;
esac
who=$(gh api user --jq .login | tr -d '\r')
[ "$who" = "$O" ] || { echo "logged in as $who; run: gh auth switch --user $O"; exit 1; }
old=$(gh api "repos/$R/pulls?state=open&head=N-DucharmeBarth:$b" --jq '.[0].number // empty' | tr -d '\r')
[ -z "$old" ] || { echo "already open: https://github.com/$R/pull/$old"; exit 0; }
M=${m:-${j%%|*}}; j=${j#*|}; F=${j%%|*}; REF=${j#*|}
if [ "$1" = 296 ] && [ "$(gh api repos/$R/pulls/367 --jq .merged | tr -d '\r')" != true ]; then echo "PR 367 is not merged yet; open 296 after it"; exit 1; fi
if [ "$1" = 299 ] && [ "$(gh api "repos/$R/compare/dev...N-DucharmeBarth:298-engine-records" --jq .ahead_by | tr -d '\r')" != 0 ]; then echo "part 2 of 298 is not merged yet; open 299 after it"; exit 1; fi
if [ "$1" = 348 ] && [ "$(gh api repos/$R/issues/297 --jq .state | tr -d '\r')" != closed ] && [ "$(gh api "repos/$R/compare/dev...N-DucharmeBarth:297-form-registry" --jq .ahead_by | tr -d '\r')" != 0 ]; then echo "297 is not merged yet; open 348 after it"; exit 1; fi
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/$F/prs/${d:-$b}/pr-draft.md?ref=$REF" > pr.md
tail -n +3 pr.md > body.md
pr=$(gh api repos/$R/pulls -f title="$(head -1 pr.md | sed 's/^# //')" -f head="N-DucharmeBarth:$b" -f base=dev -F maintainer_can_modify=false -F body=@body.md --jq .number | tr -d '\r')
echo "PR $pr: https://github.com/$R/pull/$pr"
gh issue edit "$pr" --repo $R --milestone "$M" > /dev/null
gh project item-add 1 --owner $O --url "https://github.com/$R/pull/$pr" > /dev/null && echo "added to the milestone and the board"
