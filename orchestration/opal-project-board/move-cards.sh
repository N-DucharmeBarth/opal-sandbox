#!/usr/bin/env bash
# Usage: move-cards.sh "<Status>" <issue> [<issue> ...]   (Todo | In Progress | Done)
set -euo pipefail
O=N-DucharmeBarth-NOAA; PN=1; S="$1"; shift
PID=$(gh project view "$PN" --owner "$O" --format json --jq .id)
F=$(gh project field-list "$PN" --owner "$O" --format json --jq '.fields[] | select(.name=="Status") | .id')
V=$(gh project field-list "$PN" --owner "$O" --format json --jq ".fields[] | select(.name==\"Status\") | .options[] | select(.name==\"$S\") | .id")
gh project item-list "$PN" --owner "$O" --limit 100 --format json --jq '.items[] | "\(.id) \(.content.number)"' |
while read -r id n; do
  for w in "$@"; do
    [ "$n" = "$w" ] && gh project item-edit --id "$id" --project-id "$PID" --field-id "$F" --single-select-option-id "$V" > /dev/null && echo "#$n -> $S"
  done
done
