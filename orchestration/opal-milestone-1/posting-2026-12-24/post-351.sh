#!/usr/bin/env bash
# Posts, or updates, the comment on #351 about the lost catch. Run as N-DucharmeBarth-NOAA. Safe to run twice.
set -euo pipefail
R=N-DucharmeBarth-NOAA/opal
[ "$(gh api user --jq .login | tr -d '\r')" = N-DucharmeBarth-NOAA ] || { echo "Wrong login. Run: gh auth switch --user N-DucharmeBarth-NOAA"; exit 1; }
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/posting-2026-12-24/comment-351.md?ref=claude/opal-milestone-1-orchestrator" | tr -d '\r' > comment-351.md
grep -q 'lost to the small constant' comment-351.md || { echo "Text not downloaded; nothing posted"; exit 1; }
id=$(gh api "repos/$R/issues/351/comments?per_page=100" --jq '.[] | select(.body | contains("the default penalty also covers catch that a fleet cannot find")) | .id' | tr -d '\r' | head -n 1)
if [ -n "$id" ]; then gh api -X PATCH "repos/$R/issues/comments/$id" -F body=@comment-351.md --jq .html_url
else gh issue comment 351 --repo $R --body-file comment-351.md; fi
