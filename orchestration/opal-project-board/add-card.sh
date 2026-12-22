#!/usr/bin/env bash
# Usage: add-card.sh <issue> "<Status>" "<Stage>" "<Kind>" ["<Start date>" "<Target date>"]
set -euo pipefail
O=N-DucharmeBarth-NOAA; R=N-DucharmeBarth-NOAA/opal; PN=1
n=$1; S=$2; ST=$3; K=$4; D1=${5:-}; D2=${6:-}
PID=$(gh project view "$PN" --owner "$O" --format json --jq .id)
fid() { gh project field-list "$PN" --owner "$O" --format json --jq ".fields[] | select(.name==\"$1\") | .id"; }
oid() { gh project field-list "$PN" --owner "$O" --format json --jq ".fields[] | select(.name==\"$1\") | .options[] | select(.name==\"$2\") | .id"; }
item=$(gh project item-add "$PN" --owner "$O" --url "https://github.com/$R/issues/$n" --format json --jq .id)
gh project item-edit --id "$item" --project-id "$PID" --field-id "$(fid Status)" --single-select-option-id "$(oid Status "$S")" >/dev/null
gh project item-edit --id "$item" --project-id "$PID" --field-id "$(fid Stage)" --single-select-option-id "$(oid Stage "$ST")" >/dev/null
gh project item-edit --id "$item" --project-id "$PID" --field-id "$(fid Kind)" --single-select-option-id "$(oid Kind "$K")" >/dev/null
[ -n "$D1" ] && gh project item-edit --id "$item" --project-id "$PID" --field-id "$(fid "Start date")" --date "$D1" >/dev/null
[ -n "$D2" ] && gh project item-edit --id "$item" --project-id "$PID" --field-id "$(fid "Target date")" --date "$D2" >/dev/null
echo "#$n added ($S, $ST, $K ${D1:+, $D1 -> $D2})"
