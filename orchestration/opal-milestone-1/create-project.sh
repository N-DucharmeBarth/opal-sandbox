#!/usr/bin/env bash
# Creates the GitHub Project "opal roadmap" for N-DucharmeBarth-NOAA, links it
# to the opal repository, adds fields Stage and Type, and adds milestone 1
# (#233-#248) and 0.2.1 maintenance (#220-#222, #224-#227, #232) issues with
# Status, Stage and Type set. Run once, after `gh auth refresh -s project`.
set -euo pipefail
O=N-DucharmeBarth-NOAA
R=N-DucharmeBarth-NOAA/opal

read -r PN PID < <(gh project create --owner "$O" --title "opal roadmap" --format json --jq '"\(.number) \(.id)"')
echo "project #$PN"
gh project link "$PN" --owner "$O" --repo "$R"
gh project field-create "$PN" --owner "$O" --name Stage --data-type SINGLE_SELECT \
  --single-select-options "1a,1b,2,3,4,5-8,9-10,11a,11b,maintenance" > /dev/null
gh project field-create "$PN" --owner "$O" --name Type --data-type SINGLE_SELECT \
  --single-select-options "decision,work,docs,bug" > /dev/null

fid() { gh project field-list "$PN" --owner "$O" --format json --jq ".fields[] | select(.name==\"$1\") | .id"; }
oid() { gh project field-list "$PN" --owner "$O" --format json --jq ".fields[] | select(.name==\"$1\") | .options[] | select(.name==\"$2\") | .id"; }
F_STATUS=$(fid Status); F_STAGE=$(fid Stage); F_TYPE=$(fid Type)
declare -A OPT
for s in "Todo" "In Progress" "Done"; do OPT["Status:$s"]=$(oid Status "$s"); done
for s in 1a maintenance; do OPT["Stage:$s"]=$(oid Stage "$s"); done
for s in decision work docs bug; do OPT["Type:$s"]=$(oid Type "$s"); done

set_field() { gh project item-edit --id "$1" --project-id "$PID" --field-id "$2" --single-select-option-id "$3" > /dev/null; }

# issue|status|stage|type
while IFS='|' read -r n status stage type; do
  item=$(gh project item-add "$PN" --owner "$O" --url "https://github.com/$R/issues/$n" --format json --jq .id)
  set_field "$item" "$F_STATUS" "${OPT[Status:$status]}"
  set_field "$item" "$F_STAGE" "${OPT[Stage:$stage]}"
  set_field "$item" "$F_TYPE" "${OPT[Type:$type]}"
  echo "#$n added ($status, $stage, $type)"
done <<'LIST'
233|In Progress|1a|decision
234|In Progress|1a|decision
235|In Progress|1a|decision
236|In Progress|1a|decision
237|In Progress|1a|docs
238|Todo|1a|work
239|Todo|1a|work
240|Todo|1a|work
241|Todo|1a|work
242|Todo|1a|work
243|Todo|1a|work
244|Todo|1a|work
245|Todo|1a|work
246|Todo|1a|work
247|Todo|1a|work
248|Todo|1a|docs
220|Todo|maintenance|bug
221|Todo|maintenance|bug
222|Todo|maintenance|bug
224|Todo|maintenance|bug
225|Todo|maintenance|bug
226|Todo|maintenance|bug
227|Todo|maintenance|docs
232|Todo|maintenance|bug
LIST
echo "Done: https://github.com/users/$O/projects/$PN (private; to publish: gh project edit $PN --owner $O --visibility PUBLIC)"
