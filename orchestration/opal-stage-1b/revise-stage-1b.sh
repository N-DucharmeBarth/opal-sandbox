#!/usr/bin/env bash
# Stage 1b revision (project lead, 2026-12-15): decisions #293 option 1,
# #294 option 1, #295 option 3; stage 1b planned to finish by 2027-02-26.
# 1. Milestone "Stage 1b: new engine" due 2027-02-26.
# 2. Posts six new issues (N1-N6) into the milestone, on project 1 with
#    Status Todo, Stage 1b, Kind and dates.
# 3. Rewrites the bodies of #293-#296, #299, #301, #302, #306 from the
#    sandbox drafts (decisions recorded, scope revised). Edits made to those
#    bodies on GitHub are overwritten.
# 4. Sets new Start/Target dates on #281 and #293-#306 (Status left as is).
# Needs bash 4+ and gh with the project scope; in a Codespace first:
#   unset GITHUB_TOKEN && gh auth login && gh auth refresh -s project
# Re-runnable: new issues are reused by title.
set -euo pipefail
R=N-DucharmeBarth-NOAA/opal
O=N-DucharmeBarth-NOAA
PN=1
B=claude/opal-stage-1b-orchestrator
D=orchestration/opal-stage-1b
M="Stage 1b: new engine"
DUE=2027-02-26T08:00:00Z
T=$(mktemp -d)

MN=$(gh api "repos/$R/milestones?state=all&per_page=100" --jq ".[] | select(.title==\"$M\") | .number" | tr -d '\r')
[ -n "$MN" ] || { echo "milestone '$M' not found"; exit 1; }
gh api -X PATCH "repos/$R/milestones/$MN" -f due_on="$DUE" --jq '"milestone #\(.number) due \(.due_on)"'

PID=$(gh project view "$PN" --owner "$O" --format json --jq .id | tr -d '\r')
fid() { gh project field-list "$PN" --owner "$O" --format json --jq ".fields[] | select(.name==\"$1\") | .id" | tr -d '\r'; }
oid() { gh project field-list "$PN" --owner "$O" --format json --jq ".fields[] | select(.name==\"$1\") | .options[] | select(.name==\"$2\") | .id" | tr -d '\r'; }
F_STATUS=$(fid Status); F_STAGE=$(fid Stage); F_KIND=$(fid Kind)
F_START=$(fid "Start date"); F_TARGET=$(fid "Target date")
O_TODO=$(oid Status Todo); O_1B=$(oid Stage 1b); O_WORK=$(oid Kind work)
[ -n "$O_1B" ] && [ -n "$O_WORK" ] || { echo "project options Stage 1b / Kind work not found"; exit 1; }

# Issue numbers posted on 2026-12-15.
declare -A N=([B1]=293 [B2]=294 [B3]=295 [S0]=296 [E1]=297 [E2]=298 [E3]=299 [E4]=300
              [E5]=301 [E6]=302 [E7]=303 [E8]=304 [E9]=305 [V1]=306)
declare -A FILE=([B1]=issue-draft-01-engine-inputs.md [B2]=issue-draft-02-catchability-centring.md
                 [B3]=issue-draft-03-report-shape.md [S0]=issue-draft-04-1b-specification.md
                 [E3]=issue-draft-07-engine-core.md [E5]=issue-draft-09-object-workflow-adapter-removal.md
                 [E6]=issue-draft-10-uncentred-catchability.md [V1]=issue-draft-14-validation.md)

fetch() { gh api -H "Accept: application/vnd.github.raw" \
  "repos/N-DucharmeBarth/opal-sandbox/contents/$D/$1?ref=$B" < /dev/null > "$2"; }
dates() { # item-id start target
  gh project item-edit --id "$1" --project-id "$PID" --field-id "$F_START" --date "$2" < /dev/null > /dev/null
  gh project item-edit --id "$1" --project-id "$PID" --field-id "$F_TARGET" --date "$3" < /dev/null > /dev/null; }
item_of() { gh project item-add "$PN" --owner "$O" --url "https://github.com/$R/issues/$1" --format json --jq .id < /dev/null | tr -d '\r'; }

# key|draft|labels|title (new issues; Kind work)
NEWLIST=$(cat <<'LIST'
N1|issue-draft-15-reference-harness.md|stage: 1b,enhancement|Reference harness: equality tests against opal 0.2.1 from a separate library
N2|issue-draft-16-legacy-import-seasons.md|stage: 1b,enhancement|opal_from_legacy() imports seasonal models and fixed selectivity at age
N3|issue-draft-17-remove-0.2.0-engine.md|stage: 1b,enhancement|Remove the 0.2.0 engine and adapter; contract v7 and rebuild of v6 fits
N4|issue-draft-18-projections.md|stage: 1b,enhancement|Projections on the new engine at 0.2.0's scope
N5|issue-draft-19-get-outputs-plots.md|stage: 1b,enhancement|get_*() long outputs on the new engine, and the plots rebuilt on them
N6|issue-draft-20-port-downstream.md|stage: 1b,enhancement|Port MSY, OSA residuals, sensitivity, validation and catchability to the new engine
LIST
)
declare -A NEW
while IFS='|' read -r key file labels title; do
  fetch "$file" "$T/$key.md"; FILE[$key]=$file
  n=$(gh issue list --repo "$R" --milestone "$M" --state all --limit 200 \
        --json number,title --jq ".[] | select(.title==\"$title\") | .number" < /dev/null | head -n1 | tr -d '\r')
  if [ -z "$n" ]; then
    url=$(gh issue create --repo "$R" --title "$title" --body-file "$T/$key.md" \
            --milestone "$M" --label "$labels" < /dev/null | tr -d '\r')
    n=${url##*/}; NEW[$key]=1
    item=$(item_of "$n")
    gh project item-edit --id "$item" --project-id "$PID" --field-id "$F_STATUS" --single-select-option-id "$O_TODO" < /dev/null > /dev/null
    gh project item-edit --id "$item" --project-id "$PID" --field-id "$F_STAGE" --single-select-option-id "$O_1B" < /dev/null > /dev/null
    gh project item-edit --id "$item" --project-id "$PID" --field-id "$F_KIND" --single-select-option-id "$O_WORK" < /dev/null > /dev/null
  else
    echo "$key exists as #$n, reused"
  fi
  N[$key]=$n
  echo "$key #$n $title"
done <<< "$NEWLIST"

# Bodies: the new issues (when created now) and the revised existing ones.
for key in B1 B2 B3 S0 E3 E5 E6 V1 N1 N2 N3 N4 N5 N6; do
  case $key in N*) [ -n "${NEW[$key]:-}" ] || continue ;; esac
  [ -f "$T/$key.md" ] || fetch "${FILE[$key]}" "$T/$key.md"
  for k in "${!N[@]}"; do sed -i "s/{{$k}}/${N[$k]}/g" "$T/$key.md"; done
  if grep -q '{{' "$T/$key.md"; then echo "WARNING: unfilled reference in $key"; fi
  gh issue edit "${N[$key]}" --repo "$R" --body-file "$T/$key.md" < /dev/null > /dev/null
  echo "body of #${N[$key]} ($key) written"
done

# Dates: key|start|target (281 by number).
while IFS='|' read -r key s t; do
  n=${N[$key]:-$key}
  dates "$(item_of "$n")" "$s" "$t"
  echo "#$n $s -> $t"
done <<'LIST'
B1|2026-12-16|2026-12-24
B2|2026-12-16|2026-12-24
B3|2026-12-16|2026-12-24
S0|2026-12-21|2027-01-08
281|2026-12-28|2027-01-08
E1|2026-12-28|2027-01-08
N1|2027-01-04|2027-01-12
E2|2027-01-11|2027-01-20
E3|2027-01-18|2027-01-29
E4|2027-01-25|2027-02-03
N2|2027-02-01|2027-02-10
E5|2027-02-01|2027-02-10
E6|2027-02-01|2027-02-12
E8|2027-02-01|2027-02-05
E9|2027-02-03|2027-02-12
N5|2027-02-04|2027-02-16
N4|2027-02-08|2027-02-15
E7|2027-02-10|2027-02-16
N6|2027-02-12|2027-02-19
N3|2027-02-17|2027-02-23
V1|2027-02-19|2027-02-26
LIST

echo
echo "New issues (paste this back to the orchestrator):"
for key in N1 N2 N3 N4 N5 N6; do echo "$key #${N[$key]}"; done
rm -rf "$T"
