# Posts, or updates, the issue on opal_osa() with random effects (milestone 0.2.4, board: in progress). Run as N-DucharmeBarth-NOAA. Safe to run twice.
set -eu
R=N-DucharmeBarth-NOAA/opal
[ "$(gh api user --jq .login | tr -d '\r')" = N-DucharmeBarth-NOAA ] || { echo "Wrong login. Run: gh auth switch --user N-DucharmeBarth-NOAA"; exit 1; }
gh api "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/issue-draft-41-osa-random-effects.md?ref=claude/opal-milestone-1-orchestrator" -H "Accept: application/vnd.github.raw" | tr -d '\r' > issue-text.md
grep -q 'exact range' issue-text.md || { echo "Text not downloaded; nothing posted"; exit 1; }
T=$(head -n 1 issue-text.md | sed 's/^# //')
gh issue list --repo $R --state all --limit 1000 --json title,number --jq '.[] | "\(.number)\t\(.title)"' | tr -d '\r' > issue-titles.txt
[ -s issue-titles.txt ] || { echo "Issue list not read; nothing posted"; exit 1; }
N=$(awk -F'\t' -v t="$T" '$2 == t {print $1; exit}' issue-titles.txt)
tail -n +3 issue-text.md > issue-body.md
if [ -n "$N" ]; then
  gh issue edit "$N" --repo $R --body-file issue-body.md > /dev/null
else
  U=$(gh issue create --repo $R --title "$T" --body-file issue-body.md | tr -d '\r'); N=${U##*/}
fi
gh issue edit "$N" --repo $R --milestone "0.2.4 maintenance" > /dev/null
gh project item-add 1 --owner N-DucharmeBarth-NOAA --url "https://github.com/$R/issues/$N" > /dev/null || echo "#$N: not added to the board"
echo "#$N $T [0.2.4 maintenance]"
