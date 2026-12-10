#!/usr/bin/env bash
# Sets the description and readme of project #1 and adds Start date / Target
# date (DATE fields) with planned dates for the milestone 1 issues.
# Safe to re-run.
set -euo pipefail
O=N-DucharmeBarth-NOAA
R=N-DucharmeBarth-NOAA/opal
PN=1
BR=claude/opal-project-board-orchestrator
gh api -H "Accept: application/vnd.github.raw" \
  "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-project-board/project-readme.md?ref=$BR" > /tmp/project-readme.md
gh project edit "$PN" --owner "$O" \
  --description "Roadmap for opal: milestone 1 (configuration contract and stage 1a, due 2027-02-26) and 0.2.1 maintenance." \
  --readme "$(cat /tmp/project-readme.md)" > /dev/null
echo "description and readme set"

PID=$(gh project view "$PN" --owner "$O" --format json --jq .id)
have() { gh project field-list "$PN" --owner "$O" --format json --jq ".fields[].name" | grep -qx "$1"; }
have "Start date"  || gh project field-create "$PN" --owner "$O" --name "Start date"  --data-type DATE > /dev/null
have "Target date" || gh project field-create "$PN" --owner "$O" --name "Target date" --data-type DATE > /dev/null
fid() { gh project field-list "$PN" --owner "$O" --format json --jq ".fields[] | select(.name==\"$1\") | .id"; }
F_S=$(fid "Start date"); F_T=$(fid "Target date")

# issue|start|target
while IFS='|' read -r n s t; do
  item=$(gh project item-add "$PN" --owner "$O" --url "https://github.com/$R/issues/$n" --format json --jq .id)
  gh project item-edit --id "$item" --project-id "$PID" --field-id "$F_S" --date "$s" > /dev/null
  gh project item-edit --id "$item" --project-id "$PID" --field-id "$F_T" --date "$t" > /dev/null
  echo "#$n $s -> $t"
done <<'LIST'
233|2026-12-10|2026-12-18
234|2026-12-10|2026-12-18
235|2026-12-10|2026-12-18
236|2026-12-10|2026-12-18
237|2026-12-14|2026-12-23
238|2026-12-28|2027-01-08
239|2027-01-11|2027-01-22
247|2027-01-11|2027-01-22
240|2027-01-25|2027-02-03
241|2027-01-25|2027-02-03
242|2027-02-04|2027-02-09
246|2027-02-04|2027-02-09
243|2027-02-10|2027-02-16
244|2027-02-10|2027-02-16
245|2027-02-17|2027-02-22
248|2027-02-17|2027-02-26
LIST
echo "Done. In the Roadmap view set Start = Start date, Target = Target date."
