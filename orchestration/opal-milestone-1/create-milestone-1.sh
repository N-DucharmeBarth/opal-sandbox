#!/usr/bin/env bash
# Creates opal milestone 1 on N-DucharmeBarth-NOAA/opal: labels, two milestones,
# 16 issues (bodies from the sandbox drafts, cross-references filled in), and
# assigns #220-#227 and #232 to "0.2.1 maintenance". Run once, in bash 4+, after
# `unset GITHUB_TOKEN && gh auth login`. Prints the key -> issue number table at the end.
set -euo pipefail
R=N-DucharmeBarth-NOAA/opal
B=claude/opal-milestone-1-orchestrator
D=orchestration/opal-milestone-1
M1="Configuration contract and stage 1a"
M2="0.2.1 maintenance"
T=$(mktemp -d)

gh label create "decision" --repo "$R" --color d93f0b \
  --description "Design decision to settle; closed by the dev/DESIGN.md update"
gh label create "stage: 1a" --repo "$R" --color 1d76db \
  --description "Roadmap stage 1a: interface and configuration (dev/DESIGN.md 8.1)"

gh api "repos/$R/milestones" -f title="$M1" -f due_on=2027-02-26T08:00:00Z \
  -f description="Settle the configuration contract (dev/DESIGN.md §11: partition axis, v7 reservations, calendar defaults, Baranov scope) and build stage 1a (§8.1): opal_data(), opal_config(), the calendar and configuration tables, the verbs, opal_setup() validation and the legacy preset on today's engine. Done when the golden tests match exactly, the adapter reproduces every bundled model's data list, and a vignette builds the IO yellowfin model from data with the new interface (data-driven defaults, then configured to reproduce the stored fit)." \
  --jq '.html_url'
gh api "repos/$R/milestones" -f title="$M2" \
  -f description="Bug fixes and maintenance on the 0.2.x line, independent of the stage 1a refactor." \
  --jq '.html_url'

ISSUES=$(cat <<'LIST'
D1|issue-draft-01-partition-axis.md|Decision: partition axis in the population state from stage 1b|decision,stage: 1a
D2|issue-draft-02-v7-reservations.md|Decision: what the v7 model contract reserves (sex, areas, conditional age-at-length, tagging, genetics)|decision,stage: 1a
D3|issue-draft-03-calendar-defaults.md|Decision: calendar defaults (event resolution, multi-month annual catch, season-to-month table)|decision,stage: 1a
D4|issue-draft-04-baranov-scope.md|Decision: does the work plan's Baranov deliverable need continuous F before April 2027?|decision
W0|issue-draft-05-1a-specification.md|Stage 1a specification: tables, signatures, adapter mapping and setup messages (dev/CONFIG-SPEC.md)|stage: 1a,documentation
W1|issue-draft-06-opal-data.md|opal_data(): observation tables in calendar time|stage: 1a,enhancement
W2|issue-draft-07-calendar-config.md|Calendar and the opal_config() object|stage: 1a,enhancement
W3|issue-draft-08-parameters-likelihood-tables.md|Configuration tables: parameters and likelihood|stage: 1a,enhancement
W4|issue-draft-09-structure-tables.md|Configuration tables: timing, versions, version_map, recruitment and spawning|stage: 1a,enhancement
W5|issue-draft-10-legacy-preset-adapter.md|Legacy preset, opal_from_legacy() and the temporary adapter|stage: 1a,enhancement
W6|issue-draft-11-opal-setup-validation.md|opal_setup(): validation and setup messages|stage: 1a,enhancement
W7|issue-draft-12-verbs.md|Configuration verbs as table writers|stage: 1a,enhancement
W8|issue-draft-13-string-option-names.md|Replace integer option codes with string names|stage: 1a,enhancement
W10|issue-draft-15-data-driven-defaults.md|Default configuration and initial parameter values from the data|stage: 1a,enhancement
W11|issue-draft-16-io-yft-long-tables.md|IO yellowfin observations as calendar-time long tables|stage: 1a,enhancement
W9|issue-draft-14-vignette.md|Vignette: the IO yellowfin model built with opal_data(), opal_config() and the verbs|stage: 1a,documentation
LIST
)

declare -A N F
while IFS='|' read -r key file title labels; do
  gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/$D/$file?ref=$B" > "$T/$key.md"
  url=$(gh issue create --repo "$R" --title "$title" --body-file "$T/$key.md" --milestone "$M1" --label "$labels")
  N[$key]=${url##*/}; F[$key]=$file
  echo "$key #${N[$key]} $title"
done <<< "$ISSUES"

# Second pass: fill the {{KEY}} cross-references with the issue numbers.
for key in "${!N[@]}"; do
  for k in "${!N[@]}"; do sed -i "s/{{$k}}/${N[$k]}/g" "$T/$key.md"; done
  gh issue edit "${N[$key]}" --repo "$R" --body-file "$T/$key.md" > /dev/null
done

for n in 220 221 222 224 225 226 232; do
  gh issue edit "$n" --repo "$R" --milestone "$M2" --add-label bug > /dev/null
done
gh issue edit 227 --repo "$R" --milestone "$M2" --add-label documentation > /dev/null

echo "--- paste this back to the orchestrator ---"
for k in D1 D2 D3 D4 W0 W1 W2 W3 W4 W5 W6 W7 W8 W10 W11 W9; do echo "$k=#${N[$k]}"; done
