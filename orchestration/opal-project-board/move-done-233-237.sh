#!/usr/bin/env bash
# Sets Status = Done for #233-#237 on project #1 (opal PRs #250 and #251 merged).
set -euo pipefail
O=N-DucharmeBarth-NOAA; PN=1
PID=$(gh project view "$PN" --owner "$O" --format json --jq .id)
F=$(gh project field-list "$PN" --owner "$O" --format json --jq '.fields[] | select(.name=="Status") | .id')
D=$(gh project field-list "$PN" --owner "$O" --format json --jq '.fields[] | select(.name=="Status") | .options[] | select(.name=="Done") | .id')
gh project item-list "$PN" --owner "$O" --limit 100 --format json \
  --jq '.items[] | select(.content.number>=233 and .content.number<=237) | "\(.id) \(.content.number)"' |
while read -r id n; do
  gh project item-edit --id "$id" --project-id "$PID" --field-id "$F" --single-select-option-id "$D" > /dev/null
  echo "#$n -> Done"
done
