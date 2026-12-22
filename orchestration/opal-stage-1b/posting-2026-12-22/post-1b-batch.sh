#!/usr/bin/env bash
# Stage 1b batch: 7 new issues (labels, milestone, project 1 fields and dates), then 14 comments.
# Run as N-DucharmeBarth-NOAA with the project scope. In a Codespace first:
#   unset GITHUB_TOKEN && gh auth login && gh auth refresh -s project
# Safe to re-run after a failure: an issue is found again by its title, a comment by a hidden marker.
# All texts are fetched, filled in and checked before anything is written.
set -euo pipefail
R=N-DucharmeBarth-NOAA/opal; O=N-DucharmeBarth-NOAA; PN=1
B=claude/opal-stage-1b-orchestrator; D=orchestration/opal-stage-1b/posting-2026-12-22
M="Stage 1b: new engine"
MARK="<!-- opal stage 1b batch 2026-12-22 -->"
D35=356; D2=359
COMMENTS="296 298 299 300 301 305 307 308 309 312 314 340 351 352"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT

# key|file|in the stage 1b milestone?|start|target, in creation order (an issue comes after those it names)
cat > "$T/plan" <<'P'
N3|issue-N3-min-age.md|yes|2027-01-04|2027-01-13
N1|issue-N1-recruitment-deviation-map.md|yes|2027-01-27|2027-02-10
N1b|issue-N1b-deviation-window.md|yes|2027-02-08|2027-02-12
N2|issue-N2-opal-simulate.md|yes|2027-02-01|2027-02-12
D5|issue-D5-zero-count-cells.md|yes|2027-01-20|2027-01-29
D4|issue-D4-mcmc-without-bounds.md|no||
D7|issue-D7-prior-machinery.md|no||
P

fetch() {
  gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/$D/$1?ref=$B" < /dev/null | tr -d '\r' > "$T/$1"
  head -n 1 "$T/$1" | grep -q '^# ' || { echo "$1: unexpected content, nothing more done"; exit 1; }
}
fill() { # file -> body on stdout, with the issue numbers known so far
  tail -n +3 "$T/$1" | sed -e "s/{{N1}}/${N1:+#}${N1:-{{unset\}\}}/g" -e "s/{{N1b}}/${N1b:+#}${N1b:-{{unset\}\}}/g" -e "s/{{N2}}/${N2:+#}${N2:-{{unset\}\}}/g" \
    -e "s/{{N3}}/${N3:+#}${N3:-{{unset\}\}}/g" -e "s/{{D2}}/#$D2/g" -e "s/{{D4}}/${D4:+#}${D4:-{{unset\}\}}/g" -e "s/{{D5}}/${D5:+#}${D5:-{{unset\}\}}/g" -e "s/{{D35}}/#$D35/g"
}
filled() { # stop on a reference that was not filled in
  if grep -qF '{{' "$1"; then echo "$2: unfilled reference, stopped"; exit 1; fi
}

echo "Fetching the texts ..."
while IFS='|' read -r key file in1b start target; do fetch "$file"; done < "$T/plan"
for n in $COMMENTS; do fetch "comment-$n.md"; done

gh label list --repo "$R" --limit 200 --json name --jq '.[].name' < /dev/null | tr -d '\r' > "$T/labels"
for l in "stage: 1b" enhancement; do grep -qxF "$l" "$T/labels" || { echo "label '$l' is missing, stopped"; exit 1; }; done
gh project field-list "$PN" --owner "$O" --limit 100 --format json --jq '.fields[] | "\(.name)\t\(.id)"' < /dev/null | tr -d '\r' > "$T/fields"
gh project field-list "$PN" --owner "$O" --limit 100 --format json --jq '.fields[] | .name as $f | (.options // [])[] | "\($f)/\(.name)\t\(.id)"' < /dev/null | tr -d '\r' >> "$T/fields"
id_of() { awk -F'\t' -v k="$1" '$1 == k {print $2; exit}' "$T/fields"; }
for k in "Start date" "Target date" Status Stage Kind Status/Todo Stage/1b Kind/work; do
  [ -n "$(id_of "$k")" ] || { echo "project field '$k' is missing, stopped"; exit 1; }
done
PID=$(gh project view "$PN" --owner "$O" --format json --jq .id < /dev/null | tr -d '\r')
gh issue list --repo "$R" --state all --limit 2000 --json number,title --jq '.[] | "\(.number)\t\(.title)"' < /dev/null | tr -d '\r' > "$T/existing"

opt()  { gh project item-edit --id "$1" --project-id "$PID" --field-id "$(id_of "$2")" --single-select-option-id "$(id_of "$2/$3")" < /dev/null > /dev/null; }
date_() { gh project item-edit --id "$1" --project-id "$PID" --field-id "$(id_of "$2")" --date "$3" < /dev/null > /dev/null; }

while IFS='|' read -r key file in1b start target; do
  title=$(head -n 1 "$T/$file" | sed 's/^# //')
  n=$(TITLE="$title" awk -F'\t' '$2 == ENVIRON["TITLE"] {print $1; exit}' "$T/existing")
  if [ -n "$n" ]; then
    echo "$key exists as #$n, reused"
  else
    fill "$file" > "$T/body.md"; filled "$T/body.md" "$file"
    if [ "$in1b" = yes ]; then
      url=$(gh issue create --repo "$R" --title "$title" --body-file "$T/body.md" --label "stage: 1b" --label enhancement --milestone "$M" < /dev/null | tr -d '\r')
    else
      url=$(gh issue create --repo "$R" --title "$title" --body-file "$T/body.md" --label enhancement < /dev/null | tr -d '\r')
    fi
    n=${url##*/}
    case "$n" in ''|*[!0-9]*) echo "$key: no issue number in '$url', stopped"; exit 1;; esac
    echo "$key #$n $title"
  fi
  case "$key" in N3) N3=$n;; N1) N1=$n;; N1b) N1b=$n;; N2) N2=$n;; D5) D5=$n;; D4) D4=$n;; D7) D7=$n;; esac
  item=$(gh project item-add "$PN" --owner "$O" --url "https://github.com/$R/issues/$n" --format json --jq .id < /dev/null | tr -d '\r')
  opt "$item" Status Todo; opt "$item" Kind work
  if [ "$in1b" = yes ]; then
    opt "$item" Stage 1b; date_ "$item" "Start date" "$start"; date_ "$item" "Target date" "$target"
  fi
done < "$T/plan"

for n in $COMMENTS; do
  gh api --paginate "repos/$R/issues/$n/comments?per_page=100" --jq '.[].body' < /dev/null > "$T/posted"
  if grep -qF "$MARK" "$T/posted"; then echo "comment on #$n exists, skipped"; continue; fi
  { fill "comment-$n.md"; echo; echo "$MARK"; } > "$T/body.md"; filled "$T/body.md" "comment-$n.md"
  gh issue comment "$n" --repo "$R" --body-file "$T/body.md" < /dev/null > /dev/null
  echo "comment on #$n posted"
done
echo
echo "Done. Paste back: N3=$N3 N1=$N1 N1b=$N1b N2=$N2 D5=$D5 D4=$D4 D7=$D7"
