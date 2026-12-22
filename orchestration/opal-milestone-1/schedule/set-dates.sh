# Milestone due dates, #305 out of stage 1b, and Start/Target dates on project 1 for every issue in dates.tsv.
# Run as N-DucharmeBarth-NOAA (needs the project scope: gh auth refresh -s project).
set -u
R=N-DucharmeBarth-NOAA/opal; O=N-DucharmeBarth-NOAA; P=1
gh api -X PATCH repos/$R/milestones/6 -f due_on=2027-01-22T12:00:00Z --jq '"\(.title): \(.due_on)"' || exit 1
gh api -X PATCH repos/$R/milestones/1 -f due_on=2027-02-12T12:00:00Z --jq '"\(.title): \(.due_on)"' || exit 1
gh api -X PATCH repos/$R/milestones/4 -f due_on=2027-04-30T12:00:00Z --jq '"\(.title): \(.due_on)"' || exit 1
gh issue edit 305 --repo $R --remove-milestone || exit 1
PID=$(gh project view $P --owner $O --format json --jq .id) || exit 1
for name in "Start date" "Target date"; do
  gh project field-list $P --owner $O --format json --jq ".fields[] | select(.name == \"$name\") | .id" | grep -q . || gh project field-create $P --owner $O --name "$name" --data-type DATE >/dev/null || exit 1
done
SID=$(gh project field-list $P --owner $O --format json --jq '.fields[] | select(.name == "Start date") | .id')
TID=$(gh project field-list $P --owner $O --format json --jq '.fields[] | select(.name == "Target date") | .id')
gh project item-list $P --owner $O --limit 1000 --format json --jq '.items[] | select(.content.number != null) | "\(.content.number) \(.id)"' > items.txt || exit 1
grep -v '^#' dates.tsv | while IFS=$'\t' read -r n s t g; do
  id=$(awk -v n="$n" '$1 == n {print $2; exit}' items.txt)
  if [ -z "$id" ]; then id=$(gh project item-add $P --owner $O --url "https://github.com/$R/issues/$n" --format json --jq .id) || { echo "#$n: not added"; continue; }; fi
  gh project item-edit --project-id "$PID" --id "$id" --field-id "$SID" --date "$s" >/dev/null && gh project item-edit --project-id "$PID" --id "$id" --field-id "$TID" --date "$t" >/dev/null && echo "#$n $s -> $t" || echo "#$n: FAILED"
done
echo "done"
