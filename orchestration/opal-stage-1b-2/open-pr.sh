# Open one reviewed opal pull request from the fork: bash open-pr.sh 409   (or 301a)
# Run as N-DucharmeBarth-NOAA. Safe to rerun.
set -eu
R=N-DucharmeBarth-NOAA/opal; O=N-DucharmeBarth-NOAA; REF=claude/opal-1b-orchestrator-2
# On hold until the tests skipped as "on CRAN" have run.
echo "on hold: I am running more tests on these branches first"; exit 1
case "${1:-}" in
  409) b=409-len-mid-workspace; sha=bc6ecfb2;;
  301a) b=301-one-tape-builder; sha=03ba3807;;
  *) echo "say which: 409 or 301a"; exit 1;;
esac
who=$(gh api user --jq .login | tr -d '\r')
[ "$who" = "$O" ] || { echo "logged in as $who; run: gh auth switch --user $O"; exit 1; }
old=$(gh api "repos/$R/pulls?state=all&head=N-DucharmeBarth:$b" --jq '.[0].html_url // empty' | tr -d '\r')
[ -z "$old" ] || { echo "already opened: $old"; exit 0; }
head=$(gh api "repos/N-DucharmeBarth/opal/commits/$b" --jq .sha | tr -d '\r')
case "$head" in $sha*) ;; *) echo "the branch is at $head, not at the checked $sha; ask me first"; exit 1;; esac
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT; cd "$t"
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-stage-1b-2/prs/$b/pr-draft.md?ref=$REF" > pr.md
tail -n +3 pr.md > body.md
pr=$(gh api repos/$R/pulls -f title="$(head -1 pr.md | tr -d '\r' | sed 's/^# //')" -f head="N-DucharmeBarth:$b" -f base=dev -F maintainer_can_modify=false -F body=@body.md --jq .number | tr -d '\r')
echo "opened: https://github.com/$R/pull/$pr"
gh issue edit "$pr" --repo $R --milestone "Stage 1b: new engine" > /dev/null
gh project item-add 1 --owner $O --url "https://github.com/$R/pull/$pr" > /dev/null
echo "added to the milestone and the board"
