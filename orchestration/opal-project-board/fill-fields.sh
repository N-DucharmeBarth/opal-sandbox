#!/usr/bin/env bash
# Sets Stage and Kind on cards that were auto-added without them. Uses gh only (Git Bash safe).
set -euo pipefail
O=N-DucharmeBarth-NOAA; PN=1
PID=$(gh project view "$PN" --owner "$O" --format json --jq .id)
fid() { gh project field-list "$PN" --owner "$O" --format json --jq ".fields[] | select(.name==\"$1\") | .id"; }
oid() { gh project field-list "$PN" --owner "$O" --format json --jq ".fields[] | select(.name==\"$1\") | .options[] | select(.name==\"$2\") | .id"; }
F_STAGE=$(fid Stage); F_KIND=$(fid Kind)
ITEMS=$(gh project item-list "$PN" --owner "$O" --limit 100 --format json --jq '.items[] | "\(.content.number) \(.id)"')
# issue|stage|kind
while IFS='|' read -r n stage kind; do
  id=$(echo "$ITEMS" | awk -v n="$n" '$1==n {print $2}' | tr -d '\r')
  [ -n "$id" ] || { echo "#$n not on the board, skipped"; continue; }
  gh project item-edit --id "$id" --project-id "$PID" --field-id "$F_STAGE" --single-select-option-id "$(oid Stage "$stage")" > /dev/null
  gh project item-edit --id "$id" --project-id "$PID" --field-id "$F_KIND" --single-select-option-id "$(oid Kind "$kind")" > /dev/null
  echo "#$n -> Stage $stage, Kind $kind"
done <<'LIST'
255|1a|work
256|1a|work
261|maintenance|bug
265|maintenance|bug
267|maintenance|bug
270|maintenance|bug
274|maintenance|bug
277|maintenance|bug
279|maintenance|bug
281|1b|work
284|maintenance|bug
LIST
