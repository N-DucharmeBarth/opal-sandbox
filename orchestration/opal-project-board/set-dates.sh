#!/usr/bin/env bash
# Usage: set-dates.sh <start YYYY-MM-DD> <target YYYY-MM-DD> <issue> [<issue> ...]  (gh only, Git Bash safe)
set -euo pipefail
O=N-DucharmeBarth-NOAA; PN=1; S=$1; T=$2; shift 2
PID=$(gh project view "$PN" --owner "$O" --format json --jq .id)
fid() { gh project field-list "$PN" --owner "$O" --format json --jq ".fields[] | select(.name==\"$1\") | .id"; }
F_S=$(fid "Start date"); F_T=$(fid "Target date")
ITEMS=$(gh project item-list "$PN" --owner "$O" --limit 100 --format json --jq '.items[] | "\(.content.number) \(.id)"')
for n in "$@"; do
  id=$(echo "$ITEMS" | awk -v n="$n" '$1==n {print $2}' | tr -d '\r')
  [ -n "$id" ] || { echo "#$n not on the board, skipped"; continue; }
  gh project item-edit --id "$id" --project-id "$PID" --field-id "$F_S" --date "$S" > /dev/null
  gh project item-edit --id "$id" --project-id "$PID" --field-id "$F_T" --date "$T" > /dev/null
  echo "#$n $S -> $T"
done
