# Posts the four issues found by the #320 replication. Run as N-DucharmeBarth-NOAA. Safe to run twice: one that is there only gets its milestone and board entry.
set -eu
R=N-DucharmeBarth-NOAA/opal
[ "$(gh api user --jq .login | tr -d '\r')" = N-DucharmeBarth-NOAA ] || { echo "Wrong login. Run: gh auth switch --user N-DucharmeBarth-NOAA"; exit 1; }
gh issue list --repo $R --state all --limit 1000 --json title,number --jq '.[] | "\(.number)\t\(.title)"' | tr -d '\r' > issue-titles.txt
[ -s issue-titles.txt ] || { echo "Issue list not read; nothing posted"; exit 1; }
A="Configuration contract and stage 1a"; B="Stage 1b: new engine"
for f in silent-na-se plot-arguments selectivity-messages empirical-growth; do
  case $f in silent-na-se) M=$A;; empirical-growth) M="";; *) M=$B;; esac  # growth: no milestone yet, like #384
  gh api "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/replication/issue-draft-$f.md?ref=claude/opal-milestone-1-orchestrator" -H "Accept: application/vnd.github.raw" | tr -d '\r' > issue-text.md
  grep -q '59bd47ab' issue-text.md || { echo "$f: text not downloaded; stopped"; exit 1; }
  T=$(head -n 1 issue-text.md | sed 's/^# //')
  N=$(awk -F'\t' -v t="$T" '$2 == t {print $1; exit}' issue-titles.txt)
  if [ -z "$N" ]; then
    tail -n +3 issue-text.md > issue-body.md
    U=$(gh issue create --repo $R --title "$T" --body-file issue-body.md | tr -d '\r')
    N=${U##*/}
  fi
  if [ -n "$M" ]; then gh issue edit "$N" --repo $R --milestone "$M" > /dev/null; fi
  gh project item-add 1 --owner N-DucharmeBarth-NOAA --url "https://github.com/$R/issues/$N" > /dev/null || echo "#$N: not added to the board"
  echo "#$N $T [${M:-no milestone}]"
done
