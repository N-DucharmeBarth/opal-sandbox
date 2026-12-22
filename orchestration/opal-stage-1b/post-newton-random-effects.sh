#!/usr/bin/env bash
# Posts the issue "Newton steps for random-effect models" into milestone
# "Stage 1b: new engine" (project 1: Todo, Stage 1b, Kind work, 2027-01-11 to
# 01-20), and rewrites #301 (Newton polish acceptance line) and #296 (DESIGN.md
# §11 note) from the sandbox drafts. Edits made to #301 or #296 on GitHub are
# overwritten. Needs bash 4+ and gh with the project scope; in a Codespace:
#   unset GITHUB_TOKEN && gh auth login && gh auth refresh -s project
# Re-runnable: the new issue is reused by title.
set -euo pipefail
R=N-DucharmeBarth-NOAA/opal; O=N-DucharmeBarth-NOAA; PN=1
B=claude/opal-stage-1b-orchestrator; D=orchestration/opal-stage-1b
M="Stage 1b: new engine"
TITLE="Newton steps after the fit for models with random effects"
T=$(mktemp -d)
fetch() { gh api -H "Accept: application/vnd.github.raw" \
  "repos/N-DucharmeBarth/opal-sandbox/contents/$D/$1?ref=$B" < /dev/null > "$2"; }
fid() { gh project field-list "$PN" --owner "$O" --format json --jq ".fields[] | select(.name==\"$1\") | .id" | tr -d '\r'; }
oid() { gh project field-list "$PN" --owner "$O" --format json --jq ".fields[] | select(.name==\"$1\") | .options[] | select(.name==\"$2\") | .id" | tr -d '\r'; }

declare -A N=([B1]=293 [B2]=294 [B3]=295 [S0]=296 [E1]=297 [E2]=298 [E3]=299 [E4]=300
              [E5]=301 [E6]=302 [E7]=303 [E8]=304 [E9]=305 [V1]=306
              [N1]=307 [N2]=308 [N3]=309 [N4]=310 [N5]=311 [N6]=312)

fetch issue-draft-21-newton-random-effects.md "$T/R1.md"
n=$(gh issue list --repo "$R" --milestone "$M" --state all --limit 200 --json number,title \
      --jq ".[] | select(.title==\"$TITLE\") | .number" | head -n1 | tr -d '\r')
if [ -z "$n" ]; then
  url=$(gh issue create --repo "$R" --title "$TITLE" --body-file "$T/R1.md" \
          --milestone "$M" --label "stage: 1b,enhancement" | tr -d '\r')
  n=${url##*/}
  PID=$(gh project view "$PN" --owner "$O" --format json --jq .id | tr -d '\r')
  item=$(gh project item-add "$PN" --owner "$O" --url "https://github.com/$R/issues/$n" --format json --jq .id | tr -d '\r')
  gh project item-edit --id "$item" --project-id "$PID" --field-id "$(fid Status)" --single-select-option-id "$(oid Status Todo)" > /dev/null
  gh project item-edit --id "$item" --project-id "$PID" --field-id "$(fid Stage)" --single-select-option-id "$(oid Stage 1b)" > /dev/null
  gh project item-edit --id "$item" --project-id "$PID" --field-id "$(fid Kind)" --single-select-option-id "$(oid Kind work)" > /dev/null
  gh project item-edit --id "$item" --project-id "$PID" --field-id "$(fid "Start date")" --date 2027-01-11 > /dev/null
  gh project item-edit --id "$item" --project-id "$PID" --field-id "$(fid "Target date")" --date 2027-01-20 > /dev/null
  echo "R1 #$n $TITLE (Todo, 2027-01-11 -> 2027-01-20)"
else
  echo "R1 exists as #$n, reused"
fi
N[R1]=$n

fetch issue-draft-09-object-workflow-adapter-removal.md "$T/E5.md"
fetch issue-draft-04-1b-specification.md "$T/S0.md"
for key in E5 S0; do
  for k in "${!N[@]}"; do sed -i "s/{{$k}}/${N[$k]}/g" "$T/$key.md"; done
  if grep -q '{{' "$T/$key.md"; then echo "WARNING: unfilled reference in $key"; fi
  gh issue edit "${N[$key]}" --repo "$R" --body-file "$T/$key.md" > /dev/null
  echo "body of #${N[$key]} ($key) written"
done
echo; echo "New issue: R1 #$n (paste this back to the orchestrator)"
rm -rf "$T"
