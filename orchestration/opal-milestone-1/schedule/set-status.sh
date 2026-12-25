# Project 1 Status (2026-12-24, evening). In progress = work has started, also when the rest waits (user rule, 2026-12-23). Run as N-DucharmeBarth-NOAA. Safe to run twice.
set -u
[ "$(gh api user --jq .login | tr -d '\r')" = N-DucharmeBarth-NOAA ] || { echo "Wrong login. Run: gh auth switch --user N-DucharmeBarth-NOAA"; exit 1; }
O=N-DucharmeBarth-NOAA; P=1; R=N-DucharmeBarth-NOAA/opal
INPROG="299 300 340 351 377 380"
TODO="378 384 389 390 391 397 398 403 406 409"  # add the numbers of drafts 47 and 48 when they are posted
gh project field-list $P --owner $O --limit 100 --format json --jq '.fields[] | select(.name == "Status") | .id' | tr -d '\r' > f.txt
gh project field-list $P --owner $O --limit 100 --format json --jq '.fields[] | select(.name == "Status") | .options[] | "\(.name)\t\(.id)"' | tr -d '\r' > o.txt
FID=$(cat f.txt)
opt() { awk -F'\t' -v k="$1" 'tolower($1) ~ k {print $2; exit}' o.txt; }
IP=$(opt "progress"); TD=$(opt "^todo|to do"); DN=$(opt "^done")
[ -n "$FID" ] && [ -n "$IP" ] && [ -n "$TD" ] && [ -n "$DN" ] || { echo "Status field or options not found; stopped"; exit 1; }
PID=$(gh project view $P --owner $O --format json --jq .id | tr -d '\r')
gh issue list --repo $R --state open --limit 1000 --json number,milestone --jq '.[] | "\(.number)\t\(.milestone.title // "")"' | tr -d '\r' > open.txt
{ gh issue list --repo $R --state closed --limit 1000 --json number --jq '.[].number'; gh pr list --repo $R --state all --limit 1000 --json number,state --jq '.[] | select(.state != "OPEN") | .number'; } | tr -d '\r' > closed.txt
[ -s open.txt ] && [ -s closed.txt ] || { echo "Issue lists not read; stopped"; exit 1; }
items() { gh project item-list $P --owner $O --limit 1000 --format json --jq '.items[] | select(.content.number != null) | "\(.content.number)\t\(.id)\t\(.status // "")"' | tr -d '\r' > items.txt; [ -s items.txt ] || { echo "Board not read; stopped"; exit 1; }; }
items
# Open issues with a milestone, or on my lists, that are not on the board are added (Todo, unless listed as in progress)
NEW=$(awk -F'\t' -v l=" $INPROG $TODO " 'NR == FNR {b[$1]; next} !($1 in b) && ($2 != "" || index(l, " " $1 " ")) {print $1}' items.txt open.txt)
for n in $NEW; do gh project item-add $P --owner $O --url "https://github.com/$R/issues/$n" > /dev/null < /dev/null && echo "#$n added to the board" || echo "#$n could not be added"; done
[ -z "$NEW" ] || items
set_() { # number, option, name, regular expression of the status it may have already
  id=$(awk -F'\t' -v n="$1" '$1 == n {print $2; exit}' items.txt); [ -n "$id" ] || { echo "#$1 not on the project"; return; }
  awk -F'\t' -v n="$1" -v k="$4" '$1 == n && tolower($3) ~ k {f = 1} END {exit !f}' items.txt && return
  gh project item-edit --project-id "$PID" --id "$id" --field-id "$FID" --single-select-option-id "$2" > /dev/null < /dev/null && echo "#$1 -> $3"; }
isclosed() { grep -qx "$1" closed.txt; }
for n in $INPROG; do isclosed $n || set_ $n "$IP" "In progress" "progress"; done
for n in $(printf '%s\n' $TODO $NEW | sort -nu); do case " $INPROG " in *" $n "*) continue;; esac; isclosed $n || set_ $n "$TD" "Todo" "^todo|to do"; done
for n in $(awk -F'\t' 'NR == FNR {c[$1]; next} ($1 in c) && tolower($3) !~ /^done/ {print $1}' closed.txt items.txt); do set_ $n "$DN" "Done (closed)" "^done"; done
echo "Marked in progress, but not on my list (left as they are):"
awk -F'\t' -v l=" $INPROG " 'NR == FNR {c[$1]; next} tolower($3) ~ /progress/ && !($1 in c) && index(l, " " $1 " ") == 0 {print "#" $1}' closed.txt items.txt
echo done
