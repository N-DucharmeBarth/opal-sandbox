# Release opal 0.2.4 in three steps: bash release-0.2.4.sh prepare | merge | publish. Run as N-DucharmeBarth-NOAA. Each step is safe to run twice.
set -eu
R=N-DucharmeBarth-NOAA/opal; O=N-DucharmeBarth-NOAA; HEAD_SHA=1fe78a25e8ae5501c6dffa36f4e70a1d2820cb03
SB=repos/N-DucharmeBarth/opal-sandbox/contents/orchestration; M1=claude/opal-milestone-1-orchestrator
[ "$(gh api user --jq .login | tr -d '\r')" = "$O" ] || { echo "Wrong login. Run: gh auth switch --user $O"; exit 1; }
raw() { gh api -H "Accept: application/vnd.github.raw" "$1" | tr -d '\r'; }
raw "$SB/opal-milestone-1/issue-draft-45-mcmc-start-bounds.md?ref=$M1" > issue-text.md
T=$(head -n 1 issue-text.md | sed 's/^# //')
case "$T" in *opal_mcmc*) ;; *) echo "Issue text not downloaded; nothing done"; exit 1;; esac
find_issue() {
  gh issue list --repo $R --state all --limit 1000 --json title,number --jq '.[] | "\(.number)\t\(.title)"' | tr -d '\r' > issue-titles.txt
  [ -s issue-titles.txt ] || { echo "Issue list not read; stopped"; exit 1; }
  N=$(awk -F'\t' -v t="$T" '$2 == t {print $1; exit}' issue-titles.txt)
}
case "${1:-}" in
prepare)
  find_issue; tail -n +3 issue-text.md > issue-body.md
  if [ -n "$N" ]; then gh issue edit "$N" --repo $R --body-file issue-body.md > /dev/null
  else U=$(gh issue create --repo $R --title "$T" --body-file issue-body.md | tr -d '\r'); N=${U##*/}; fi
  gh project item-add 1 --owner $O --url "https://github.com/$R/issues/$N" > /dev/null || echo "#$N: not added to the board"
  echo "Issue #$N: https://github.com/$R/issues/$N"
  raw "$SB/opal-0.2.4-maintenance/release/pr-draft.md?ref=claude/opal-0.2.4-orchestrator" | tail -n +3 > pr-0.2.4.md
  grep -q 'Known limits of these residuals' pr-0.2.4.md || { echo "Text of PR 392 not downloaded; not updated"; exit 1; }
  gh api -X PATCH repos/$R/pulls/392 -F body=@pr-0.2.4.md --jq '"Text of PR 392 updated: \(.html_url)"';;
merge)
  if [ "$(gh api repos/$R/pulls/392 --jq .merged | tr -d '\r')" = true ]; then echo "PR 392 is merged already"; exit 0; fi
  gh pr merge 392 --repo $R --merge --match-head-commit $HEAD_SHA ${2:-}
  echo "PR 392 merged: $(gh api repos/$R/pulls/392 --jq .merged | tr -d '\r')";;
publish)
  [ "$(gh api repos/$R/pulls/392 --jq .merged | tr -d '\r')" = true ] || { echo "PR 392 is not merged yet"; exit 1; }
  SHA=$(gh api repos/$R/pulls/392 --jq .merge_commit_sha | tr -d '\r')
  raw "repos/$R/contents/DESCRIPTION?ref=$SHA" | grep -q '^Version: 0.2.4$' || { echo "The merge commit does not have version 0.2.4; stopped"; exit 1; }
  if gh release view v0.2.4 --repo $R > /dev/null 2>&1; then echo "Release v0.2.4 exists already"
  else
    find_issue; [ -n "$N" ] || { echo "Run 'prepare' first: the issue is missing"; exit 1; }
    raw "repos/$R/contents/NEWS.md?ref=$SHA" | awk '/^# opal /{n++} n==1' | tail -n +2 > notes-0.2.4.md
    raw "$SB/opal-milestone-1/schedule/known-problems-0.2.4.md?ref=$M1" | sed "s/#ISSUE/#$N/" >> notes-0.2.4.md
    grep -q "2026/12/24" notes-0.2.4.md && grep -q "repair follows (#$N)" notes-0.2.4.md || { echo "Notes incomplete; stopped"; exit 1; }
    gh release create v0.2.4 --repo $R --target "$SHA" --title "opal 0.2.4" --notes-file notes-0.2.4.md
  fi
  for i in 338 393; do
    [ "$(gh api repos/$R/issues/$i --jq .state | tr -d '\r')" = closed ] || gh issue close $i --repo $R --comment "Released in 0.2.4."
  done
  gh api "repos/$R/milestones?state=open&per_page=100" --jq '.[] | "\(.number)\t\(.open_issues)\t\(.title)"' | tr -d '\r' | while IFS="$(printf '\t')" read -r n open title; do
    case "$title" in *0.2.1*|*0.2.3*|*0.2.4*)
      if [ "$open" = 0 ]; then gh api -X PATCH "repos/$R/milestones/$n" -f state=closed > /dev/null < /dev/null; echo "Milestone closed: $title"
      else echo "Milestone left open, it has $open open: $title"; fi;;
    esac
  done
  echo "Done: https://github.com/$R/releases/tag/v0.2.4";;
*) echo "say which: prepare, merge or publish"; exit 1;;
esac
