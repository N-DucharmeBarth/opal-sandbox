# Start date, Target date and (where dates.tsv names one) Status on project 1 for the
# open issues of stage 1b. Run as N-DucharmeBarth-NOAA, with dates.tsv beside it.
# Safe to run twice.
set -u
[ "$(gh api user --jq .login | tr -d '\r')" = N-DucharmeBarth-NOAA ] || { echo "Wrong login. Run: gh auth switch --user N-DucharmeBarth-NOAA"; exit 1; }
R=N-DucharmeBarth-NOAA/opal; O=N-DucharmeBarth-NOAA; P=1
PID=$(gh project view $P --owner $O --format json --jq .id | tr -d '\r')
[ -n "$PID" ] || { echo "board not read: nothing changed"; exit 1; }
field() { gh project field-list $P --owner $O --limit 100 --format json --jq ".fields[] | select(.name == \"$1\") | $2" | tr -d '\r'; }
SID=$(field "Start date" .id); TID=$(field "Target date" .id); UID_=$(field Status .id)
OPT=$(field Status '.options[] | select(.name == "In Progress") | .id')
[ -n "$SID" ] && [ -n "$TID" ] && [ -n "$UID_" ] && [ -n "$OPT" ] || { echo "a field of the board was not found: nothing changed"; exit 1; }
gh project item-list $P --owner $O --limit 1000 --format json --jq '.items[] | select(.content.number != null and (.content.repository // "" | endswith("/opal"))) | "\(.content.number) \(.id)"' | tr -d '\r' > items.txt
[ -s items.txt ] || { echo "no cards found: nothing changed"; exit 1; }
edit() { gh project item-edit --project-id "$PID" --id "$1" --field-id "$2" "$3" "$4" < /dev/null > /dev/null; }
bad=0
while IFS=$'\t' read -r n s t step status note; do
  case "$n" in \#*|"") continue;; esac
  id=$(awk -v n="$n" '$1 == n {print $2; exit}' items.txt)
  [ -n "$id" ] || id=$(gh project item-add $P --owner $O --url "https://github.com/$R/issues/$n" --format json --jq .id < /dev/null | tr -d '\r')
  if [ -n "$id" ] && edit "$id" "$SID" --date "$s" && edit "$id" "$TID" --date "$t" &&
     { [ "$status" = "-" ] || edit "$id" "$UID_" --single-select-option-id "$OPT"; }; then
    echo "$n $s to $t"
  else echo "$n FAILED"; bad=1; fi
done < <(tr -d '\r' < dates.tsv)
rm -f items.txt
[ $bad = 0 ] && echo "all done" || echo "some FAILED: run it again"
