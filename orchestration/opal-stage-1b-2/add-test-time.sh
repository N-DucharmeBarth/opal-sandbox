# Adds the test-time line to the text of an open pull request, once: bash add-test-time.sh <number> <folder in prs/>
# Run as N-DucharmeBarth-NOAA.
set -eu
R=N-DucharmeBarth-NOAA/opal; n=$1; t=$(mktemp -d); trap 'rm -rf "$t"' EXIT; cd "$t"
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-stage-1b-2/prs/$2/test-time.txt?ref=claude/opal-1b-orchestrator-2" > line.txt
gh api "repos/$R/pulls/$n" --jq .body | tr -d '\r' > body.md
[ -s line.txt ] && [ -s body.md ] || { echo "text not read: nothing changed"; exit 1; }
if grep -q "^Test-time rationale:" body.md; then echo "$n already has the line"; exit 0; fi
awk 'NR == FNR {l = l $0 "\n"; next} /Generated with \[Claude Code\]/ && !d {printf "%s\n", l; d = 1} {print} END {if (!d) printf "\n%s", l}' line.txt body.md > new.md
gh api -X PATCH "repos/$R/pulls/$n" -F body=@new.md --jq '"text of \(.number) updated"'
