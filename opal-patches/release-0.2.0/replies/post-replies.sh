#!/usr/bin/env bash
# Replies to the Copilot review comments on #218 and #219 (drafts in this folder).
# DRY=1 prints what would be posted; otherwise posts each reply as the gh user.
set -euo pipefail
R=N-DucharmeBarth-NOAA/opal
SRC="repos/N-DucharmeBarth/opal-sandbox/contents/opal-patches/release-0.2.0/replies"
REF=claude/release-0.2.0-orchestrator
tmp=$(mktemp -d)
iss() { n=$(gh issue list --repo "$R" --state all --search "$1 in:title" --json number --jq '.[0].number // empty'); if [ -n "$n" ]; then echo "#$n"; else echo "a follow-up issue"; fi; }
i3=$(iss "render-rmarkdown.yaml skips every changed document")
i5=$(iss "Composition plots drop pooled")
i7=$(iss "Cessation growth with SD-linear variability")
reply() { # pr comment_id draft issue_ref
  gh api -H "Accept: application/vnd.github.raw" "$SRC/$3.md?ref=$REF" | sed "s|{ISSUE}|$4|g" > "$tmp/$3.md"
  echo "=== #$1 comment $2 <- $3.md"
  if [ "${DRY:-0}" = 1 ]; then cat "$tmp/$3.md"; echo; else gh api -X POST "repos/$R/pulls/$1/comments/$2/replies" -F "body=@$tmp/$3.md" --jq .html_url; fi
}
for pr in 218 219; do
  gh api "repos/$R/pulls/$pr/comments?per_page=100" \
    --jq '.[] | select(.in_reply_to_id == null) | select(.user.login | test("copilot"; "i")) | "\(.id) \(.path)"' |
  while read -r id path; do
    case "$pr:$path" in
      218:R/opal-io.R) reply 218 "$id" 218-1 "" ;;
      218:R/utils.R) reply 218 "$id" 218-2 "" ;;
      218:.github/workflows/render-rmarkdown.yaml) reply 218 "$id" 218-3 "$i3" ;;
      218:R/opal-par-index.R) reply 218 "$id" 218-4 "" ;;
      218:R/opal-posterior.R) reply 218 "$id" 218-5 "$i5" ;;
      218:R/opal-sensitivity.R) reply 218 "$id" 218-6 "" ;;
      218:R/parameters.R) reply 218 "$id" 218-7 "$i7" ;;
      219:tests/testthat/test-model-weight-integration.R) reply 219 "$id" 219-codetools "" ;;
      *) echo "=== #$pr comment $id on $path: no draft, skipped" ;;
    esac
  done
done
