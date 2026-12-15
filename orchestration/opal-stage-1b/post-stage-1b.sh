#!/usr/bin/env bash
# Posts the stage 1b issues on N-DucharmeBarth-NOAA/opal into the existing
# milestone "Stage 1b: new engine", sets its due date, adds each issue to
# project 1 (owner N-DucharmeBarth-NOAA) with Status Todo, Stage 1b, Kind and
# Start/Target dates, then fills the {{KEY}} cross-references with the issue
# numbers. Bodies come from the sandbox branch below.
# Needs bash 4+ and gh with the project scope (`gh auth refresh -s project`);
# in a Codespace first: unset GITHUB_TOKEN && gh auth login
# Safe to re-run: an issue whose title already exists in the milestone is reused.
set -euo pipefail
R=N-DucharmeBarth-NOAA/opal
O=N-DucharmeBarth-NOAA
PN=1
B=claude/opal-stage-1b-orchestrator
D=orchestration/opal-stage-1b
M="Stage 1b: new engine"
DUE=2027-03-15T08:00:00Z
T=$(mktemp -d)

gh label create "stage: 1b" --repo "$R" --color 0e8a16 --force \
  --description "Roadmap stage 1b: new engine (dev/DESIGN.md 8.1)" > /dev/null
echo "label 'stage: 1b' ready"

MN=$(gh api "repos/$R/milestones?state=all&per_page=100" --jq ".[] | select(.title==\"$M\") | .number")
[ -n "$MN" ] || { echo "milestone '$M' not found"; exit 1; }
gh api -X PATCH "repos/$R/milestones/$MN" -f due_on="$DUE" --jq '"milestone #\(.number) due \(.due_on)"'

PID=$(gh project view "$PN" --owner "$O" --format json --jq .id)
fid() { gh project field-list "$PN" --owner "$O" --format json --jq ".fields[] | select(.name==\"$1\") | .id"; }
oid() { gh project field-list "$PN" --owner "$O" --format json --jq ".fields[] | select(.name==\"$1\") | .options[] | select(.name==\"$2\") | .id"; }
F_STATUS=$(fid Status); F_STAGE=$(fid Stage); F_KIND=$(fid Kind)
F_START=$(fid "Start date"); F_TARGET=$(fid "Target date")
O_TODO=$(oid Status Todo); O_1B=$(oid Stage 1b)
[ -n "$O_1B" ] || { echo "project field Stage has no option '1b'"; exit 1; }
declare -A OKIND
for k in decision work docs; do OKIND[$k]=$(oid Kind "$k"); done

# key|draft|kind|labels|start|target|title
ISSUES=$(cat <<'LIST'
B1|issue-draft-01-engine-inputs.md|decision|decision,stage: 1b|2026-12-16|2026-12-23|Decision: stage 1b engine inputs, and the 0.2.0 engine until stage 4
B2|issue-draft-02-catchability-centring.md|decision|decision,stage: 1b|2026-12-16|2026-12-23|Decision: catchability centring under the legacy preset in stage 1b
B3|issue-draft-03-report-shape.md|decision|decision,stage: 1b|2026-12-16|2026-12-23|Decision: what the stage 1b engine reports for downstream functions
S0|issue-draft-04-1b-specification.md|docs|stage: 1b,documentation|2027-01-04|2027-01-15|Stage 1b specification: engine inputs, loop, likelihoods and migration (dev/ENGINE-SPEC.md)
E1|issue-draft-05-form-registry.md|work|stage: 1b,enhancement|2027-01-18|2027-01-29|Form registry as the single source for verbs, setup, defaults, docs and the engine
E2|issue-draft-06-engine-inputs-setup.md|work|stage: 1b,enhancement|2027-02-01|2027-02-10|opal_setup() builds the new engine's inputs: events, versions, biology, observation records
E3|issue-draft-07-engine-core.md|work|stage: 1b,enhancement|2027-02-08|2027-02-19|New engine core: N[age, p] state and the event-walk loop
E4|issue-draft-08-likelihoods-golden.md|work|stage: 1b,enhancement|2027-02-17|2027-02-26|Likelihoods by observation event on the new engine; golden tests under the legacy preset
E5|issue-draft-09-object-workflow-adapter-removal.md|work|stage: 1b,enhancement|2027-03-01|2027-03-10|Object workflow on the new engine and removal of the stage 1a adapter
E6|issue-draft-10-uncentred-catchability.md|work|stage: 1b,enhancement|2027-03-01|2027-03-08|Uncentred catchability: config_format 2, migration and start rule
E8|issue-draft-12-length-grid-tails.md|work|stage: 1b,enhancement|2027-03-01|2027-03-05|Setting for length-at-age tails beyond the model length grid
E9|issue-draft-13-spline-selectivity.md|work|stage: 1b,enhancement|2027-03-03|2027-03-10|Cubic-spline selectivity with any number of knots
E7|issue-draft-11-outputs-adreport.md|work|stage: 1b,enhancement|2027-03-08|2027-03-12|outputs table sets the reported quantities on the new engine
V1|issue-draft-14-validation.md|docs|stage: 1b,documentation|2027-03-08|2027-03-15|Stage 1b validation: timing, case studies on the new engine, docs and DESIGN.md
LIST
)

declare -A N
while IFS='|' read -r key file kind labels start target title; do
  gh api -H "Accept: application/vnd.github.raw" \
    "repos/N-DucharmeBarth/opal-sandbox/contents/$D/$file?ref=$B" > "$T/$key.md"
  n=$(gh issue list --repo "$R" --milestone "$M" --state all --limit 200 \
        --json number,title --jq ".[] | select(.title==\"$title\") | .number" | head -n1)
  if [ -z "$n" ]; then
    url=$(gh issue create --repo "$R" --title "$title" --body-file "$T/$key.md" \
            --milestone "$M" --label "$labels")
    n=${url##*/}
  else
    echo "$key exists as #$n, reused"
  fi
  N[$key]=$n
  item=$(gh project item-add "$PN" --owner "$O" --url "https://github.com/$R/issues/$n" --format json --jq .id)
  gh project item-edit --id "$item" --project-id "$PID" --field-id "$F_STATUS" --single-select-option-id "$O_TODO" > /dev/null
  gh project item-edit --id "$item" --project-id "$PID" --field-id "$F_STAGE" --single-select-option-id "$O_1B" > /dev/null
  gh project item-edit --id "$item" --project-id "$PID" --field-id "$F_KIND" --single-select-option-id "${OKIND[$kind]}" > /dev/null
  gh project item-edit --id "$item" --project-id "$PID" --field-id "$F_START" --date "$start" > /dev/null
  gh project item-edit --id "$item" --project-id "$PID" --field-id "$F_TARGET" --date "$target" > /dev/null
  echo "$key #$n ($kind, $start -> $target) $title"
done <<< "$ISSUES"

# Second pass: fill the {{KEY}} cross-references with the issue numbers.
for key in "${!N[@]}"; do
  for k in "${!N[@]}"; do sed -i "s/{{$k}}/${N[$k]}/g" "$T/$key.md"; done
  if grep -q '{{' "$T/$key.md"; then echo "WARNING: unfilled reference in $key"; fi
  gh issue edit "${N[$key]}" --repo "$R" --body-file "$T/$key.md" > /dev/null
done

echo
echo "Key -> issue (paste this back to the orchestrator):"
for key in B1 B2 B3 S0 E1 E2 E3 E4 E5 E6 E7 E8 E9 V1; do echo "$key #${N[$key]}"; done
rm -rf "$T"
