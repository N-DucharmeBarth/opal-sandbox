#!/usr/bin/env bash
# Posts the issue on oneStepPredict() in TMB's repository (kaskr/adcomp). Safe to run twice: it stops if you have posted it.
# HOLD: do not post before the reviews (Gemini, then Fable for tone) are in.
set -euo pipefail
if [ "${1:-}" != reviewed ]; then echo "On hold: the text is being reviewed. Nothing posted."; exit 0; fi
R=kaskr/adcomp; me=$(gh api user --jq .login | tr -d '\r')
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-24/issue-tmb.md?ref=claude/opal-milestone-1-orchestrator" | tr -d '\r' > issue-tmb.md
grep -q 'A possible repair' issue-tmb.md || { echo "Text not downloaded; nothing posted"; exit 1; }
T=$(head -n 1 issue-tmb.md | sed 's/^# //'); tail -n +3 issue-tmb.md > issue-tmb-body.md
old=$(gh issue list --repo $R --state all --author "$me" --limit 200 --json title,url --jq '.[] | "\(.url)\t\(.title)"' | tr -d '\r' | awk -F'\t' -v t="$T" '$2 == t {print $1; exit}')
if [ -n "$old" ]; then echo "Already posted: $old"; exit 0; fi
echo "Posting as $me in $R: $T"
gh issue create --repo $R --title "$T" --body-file issue-tmb-body.md
