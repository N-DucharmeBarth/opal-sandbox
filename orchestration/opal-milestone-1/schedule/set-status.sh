# Project 1 Status (2026-12-23). In progress = work has started, also when the rest waits (user rule, 2026-12-23). Run as N-DucharmeBarth-NOAA.
set -u
[ "$(gh api user --jq .login | tr -d '\r')" = N-DucharmeBarth-NOAA ] || { echo "Wrong login. Run: gh auth switch --user N-DucharmeBarth-NOAA"; exit 1; }
O=N-DucharmeBarth-NOAA; P=1; R=N-DucharmeBarth-NOAA/opal
INPROG="298 299 320 338 340 377 380 388 393"
TODO="378 384 389 390 391 397 398 403"
gh project field-list $P --owner $O --limit 100 --format json --jq '.fields[] | select(.name == "Status") | .id' | tr -d '\r' > f.txt
gh project field-list $P --owner $O --limit 100 --format json --jq '.fields[] | select(.name == "Status") | .options[] | "\(.name)\t\(.id)"' | tr -d '\r' > o.txt
FID=$(cat f.txt); echo "Status options:"; cut -f1 o.txt
opt() { awk -F'\t' -v k="$1" 'tolower($1) ~ k {print $2; exit}' o.txt; }
IP=$(opt "progress"); TD=$(opt "^todo|to do"); DN=$(opt "^done")
[ -n "$FID" ] && [ -n "$IP" ] && [ -n "$TD" ] && [ -n "$DN" ] || { echo "Status field or options not found; stopped"; exit 1; }
PID=$(gh project view $P --owner $O --format json --jq .id | tr -d '\r')
for n in $INPROG $TODO; do gh project item-add $P --owner $O --url "https://github.com/$R/issues/$n" > /dev/null || echo "#$n could not be added"; done  # no change when it is there
gh project item-list $P --owner $O --limit 1000 --format json --jq '.items[] | select(.content.number != null) | "\(.content.number) \(.id) \(.status // "")"' | tr -d '\r' > items.txt
set_() { id=$(awk -v n="$1" '$1 == n {print $2; exit}' items.txt); [ -n "$id" ] || { echo "#$1 not on the project"; return; }; gh project item-edit --project-id "$PID" --id "$id" --field-id "$FID" --single-select-option-id "$2" >/dev/null && echo "#$1 -> $3"; }
for n in $INPROG; do set_ $n "$IP" "In progress"; done
for n in $TODO; do set_ $n "$TD" "Todo"; done
# Closed issues and merged PRs still marked In progress -> Done
for n in $(awk 'tolower($0) ~ /progress/ {print $1}' items.txt); do
  case " $INPROG $TODO " in *" $n "*) continue;; esac
  st=$(gh api repos/$R/issues/$n --jq .state | tr -d '\r'); [ "$st" = closed ] && set_ $n "$DN" "Done (closed)" || echo "#$n is in progress on the board and still open: left as is"
done
echo done
