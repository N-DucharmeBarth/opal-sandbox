# Adds the test-time lines to the text of pull request 432, once. Run as N-DucharmeBarth-NOAA.
set -eu
R=N-DucharmeBarth-NOAA/opal; t=$(mktemp -d); trap 'rm -rf "$t"' EXIT; cd "$t"
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-stage-1b-2/prs/301-fits/test-time.txt?ref=claude/opal-1b-orchestrator-2" > line.txt
gh api repos/$R/pulls/432 --jq .body | tr -d '\r' > body.md
[ -s line.txt ] && [ -s body.md ] || { echo "text not read: nothing changed"; exit 1; }
if grep -q "^Test-time rationale:" body.md; then echo "432 already has the line"; exit 0; fi
awk 'NR == FNR {l = l $0 "\n"; next} {print} /^## Tests$/ && !d {printf "\n%s", l; d = 1} END {if (!d) printf "\n%s", l}' line.txt body.md > new.md
gh api -X PATCH repos/$R/pulls/432 -F body=@new.md --jq '"text of \(.number) updated"'
