# Posts, or updates, the issue on index residuals (steps too wide), and adds one line to the known problems in the GitHub notes of v0.2.4 and v0.2.9001 (if published). Run as N-DucharmeBarth-NOAA. Safe to run twice.
set -eu
R=N-DucharmeBarth-NOAA/opal
[ "$(gh api user --jq .login | tr -d '\r')" = N-DucharmeBarth-NOAA ] || { echo "Wrong login. Run: gh auth switch --user N-DucharmeBarth-NOAA"; exit 1; }
gh api "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/issue-draft-50-index-residuals-steps.md?ref=claude/opal-milestone-1-orchestrator" -H "Accept: application/vnd.github.raw" | tr -d '\r' > issue-text.md
grep -q 'Done when' issue-text.md || { echo "Text not downloaded; nothing posted"; exit 1; }
T=$(head -n 1 issue-text.md | sed 's/^# //'); tail -n +3 issue-text.md > issue-body.md
gh issue list --repo $R --state all --limit 1000 --json title,number --jq '.[] | "\(.number)\t\(.title)"' | tr -d '\r' > issue-titles.txt
[ -s issue-titles.txt ] || { echo "Issue list not read; nothing posted"; exit 1; }
N=$(awk -F'\t' -v t="$T" '$2 == t {print $1; exit}' issue-titles.txt)
if [ -n "$N" ]; then gh issue edit "$N" --repo $R --body-file issue-body.md > /dev/null
else U=$(gh issue create --repo $R --title "$T" --body-file issue-body.md | tr -d '\r'); N=${U##*/}; fi
gh issue edit "$N" --repo $R --milestone "Stage 1b: new engine" > /dev/null
gh project item-add 1 --owner N-DucharmeBarth-NOAA --url "https://github.com/$R/issues/$N" > /dev/null || echo "#$N: not added to the board"
echo "#$N $T: https://github.com/$R/issues/$N"
for v in v0.2.4 v0.2.9001; do
  gh release view $v --repo $R --json body --jq .body 2>/dev/null | tr -d '\r' > notes-old.md || true
  [ -s notes-old.md ] || { echo "$v: not published yet; run this again after it"; continue; }
  if grep -q "(#$N)" notes-old.md; then echo "$v: the notes name #$N already"; continue; fi
  grep -qi '^## Known problems' notes-old.md || { echo "$v: no section 'Known problems'; left as it is"; continue; }
  awk -v n="$N" '{print} tolower($0) ~ /^## known problems/ && !d {d = 1; print ""; print "* `opal_osa()` in models with random effects: index residuals can be wrong, without a"; print "  message, when the random effects are strong (a `sigma_R` of about 1 or more) and the"; print "  index is precise (#" n "). Not new."}' notes-old.md > notes-new.md
  gh release edit $v --repo $R --notes-file notes-new.md > /dev/null && echo "$v: known problem added"
done
