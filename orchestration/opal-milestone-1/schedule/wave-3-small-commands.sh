#!/usr/bin/env bash
# Small wave 3 clean-up commands, run by the user after PR 367 is merged. Needs
# the N-DucharmeBarth-NOAA login. Safe to run twice: nothing is posted again.
set -euo pipefail
R=N-DucharmeBarth-NOAA/opal
who=$(gh api user --jq .login)
if [ "$who" != N-DucharmeBarth-NOAA ]; then echo "gh is logged in as $who. Run: gh auth switch --user N-DucharmeBarth-NOAA"; exit 1; fi
D=$(mktemp -d); B=orchestration/opal-milestone-1
get() { gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/$B/$1?ref=claude/opal-milestone-1-orchestrator" > "$D/$2"; }
comment() { # issue, file, text that marks it as posted
  if gh issue view "$1" --repo $R --json comments --jq '.comments[].body' | grep -qF "$3"; then echo "#$1: already posted"
  else get "posting-2026-12-22/$2" "$2"; gh issue comment "$1" --repo $R --body-file "$D/$2"; fi
}
comment 300 comment-300.md "**One function per likelihood**, for fitting"
comment 302 comment-302.md "lognormal with SD 5, not 1.5"
comment 303 comment-303.md "Two corrections from the stage 1b specification"
comment 351 comment-351.md "The penalty reads the same rate as the cap"
comment 364 comment-364.md "Correction to the measurements above"
gh issue edit 369 --repo $R --milestone "0.2.4 maintenance" && echo "#369 is in the 0.2.4 milestone"
T="Carry an adjusted recruitment bias adjustment back into a configuration"
N=$(gh issue list --repo $R --state all --limit 100 --json title,number --jq ".[] | select(.title==\"$T\") | .number")
if [ -z "$N" ]; then get posting-2026-12-22/issue-init-from-bias.md i.md; gh issue create --repo $R --title "$T" --milestone "Stage 1b: new engine" --body-file "$D/i.md"
else echo "The init_from() issue is already posted: #$N"; fi
get schedule/set-status.sh set-status.sh
( cd "$D" && bash set-status.sh )
echo "All done."
