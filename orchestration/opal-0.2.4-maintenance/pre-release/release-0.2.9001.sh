# Pre-release opal 0.2.9001 from dev in three steps: bash release-0.2.9001.sh prepare | merge | publish. Run as N-DucharmeBarth-NOAA. Each step is safe to run twice.
set -eu
R=N-DucharmeBarth-NOAA/opal; O=N-DucharmeBarth-NOAA; F=N-DucharmeBarth; V=0.2.9001; B=pre-release-$V; HEAD_SHA=e8afbd077efef79beb58185ce82acd042a0b78bb
SB=repos/N-DucharmeBarth/opal-sandbox/contents/orchestration; BR=claude/opal-0.2.4-orchestrator
[ "$(gh api user --jq .login | tr -d '\r')" = "$O" ] || { echo "Wrong login. Run: gh auth switch --user $O (in a Codespace first: unset GITHUB_TOKEN)"; exit 1; }
raw() { gh api -H "Accept: application/vnd.github.raw" "$1" | tr -d '\r'; }
find_pr() { N=$(gh api "repos/$R/pulls?state=all&base=dev&head=$F:$B&per_page=100" --jq '[.[] | select(.state == "open" or .merged_at != null)][0].number // empty' | tr -d '\r'); }
need_pr() { find_pr; [ -n "$N" ] || { echo "Run 'prepare' first: there is no pull request yet"; exit 1; }; }
merged() { [ "$(gh api repos/$R/pulls/$N --jq .merged | tr -d '\r')" = true ]; }
case "${1:-}" in
prepare)
  [ "$(gh api repos/$F/opal/commits/$B --jq .sha | tr -d '\r')" = "$HEAD_SHA" ] || { echo "The branch on the fork is not at $HEAD_SHA; stopped"; exit 1; }
  raw "$SB/opal-0.2.4-maintenance/pre-release/pr-draft.md?ref=$BR" > pr-$V.md
  T=$(head -n 1 pr-$V.md | sed 's/^# //'); tail -n +3 pr-$V.md > pr-$V-body.md
  case "$T" in *"$V"*) ;; *) echo "Text of the pull request not downloaded; nothing done"; exit 1;; esac
  if grep -q '@[A-Z]*@' pr-$V.md; then echo "The text of the pull request is not finished; nothing done"; exit 1; fi
  find_pr
  if [ -z "$N" ]; then gh pr create --repo $R --base dev --head $F:$B --no-maintainer-edit --title "$T" --body-file pr-$V-body.md; find_pr
  elif merged; then echo "PR $N is merged already"
  else gh api -X PATCH repos/$R/pulls/$N -f title="$T" -F body=@pr-$V-body.md --jq '"Text of the pull request updated: \(.html_url)"'; fi;;
merge)
  need_pr
  if merged; then echo "PR $N is merged already"; exit 0; fi
  gh pr checks "$N" --repo $R > checks-$V.txt || { cat checks-$V.txt; echo "Some checks failed or still run; not merged"; exit 1; }
  gh pr merge "$N" --repo $R --merge --match-head-commit $HEAD_SHA
  merged && echo "PR $N is merged" || { echo "PR $N is not merged"; exit 1; };;
publish)
  need_pr; merged || { echo "PR $N is not merged yet"; exit 1; }
  SHA=$(gh api repos/$R/pulls/$N --jq .merge_commit_sha | tr -d '\r')
  raw "repos/$R/contents/DESCRIPTION?ref=$SHA" | grep -q "^Version: $V\$" || { echo "The merge commit does not have version $V; stopped"; exit 1; }
  if gh release view v$V --repo $R > /dev/null 2>&1; then echo "Release v$V exists already"
  else
    raw "repos/$R/contents/NEWS.md?ref=$SHA" | awk '/^# opal /{n++} n==1' | tail -n +2 > notes-$V.md
    grep -q '#406' notes-$V.md && grep -q "opal@v$V" notes-$V.md || { echo "Notes incomplete; stopped"; exit 1; }
    gh release create v$V --repo $R --target "$SHA" --prerelease --latest=false --title "opal $V (pre-release)" --notes-file notes-$V.md
  fi
  echo "Latest release (must be v0.2.4): $(gh api repos/$R/releases/latest --jq .tag_name | tr -d '\r')"
  gh api "repos/$R/milestones?state=open&per_page=100" --jq '.[] | "\(.number)\t\(.open_issues)\t\(.title)"' | tr -d '\r' | while IFS="$(printf '\t')" read -r n open title; do
    case "$title" in "Configuration contract and stage 1a"*)
      if [ "$open" = 0 ]; then gh api -X PATCH "repos/$R/milestones/$n" -f state=closed > /dev/null < /dev/null; echo "Milestone closed: $title"
      else echo "Milestone left open, it has $open open: $title"; fi;;
    esac
  done
  echo "Done: https://github.com/$R/releases/tag/v$V";;
*) echo "say which: prepare, merge or publish"; exit 1;;
esac
