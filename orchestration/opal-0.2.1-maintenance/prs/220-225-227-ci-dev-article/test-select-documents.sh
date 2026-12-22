#!/usr/bin/env bash
# Tests the "select-documents" block of render-rmarkdown.yaml on a scratch repo.
# usage: bash test-select-documents.sh /home/user/opal/.github/workflows/render-rmarkdown.yaml
set -u
YAML=$(realpath "$1")
BLOCK=$(sed -n '/# BEGIN select-documents/,/# END select-documents/p' "$YAML" | sed 's/^          //')
T=$(mktemp -d); export RUNNER_TEMP=$T/tmp; mkdir -p "$RUNNER_TEMP"
cd "$T" && git init -q -b dev repo && cd repo
git config user.email t@t; git config user.name t
mkdir vignettes; echo a > README.Rmd; echo a > vignettes/a.qmd; echo a > vignettes/b.qmd; echo x > R.R
git add .; git commit -qm base
git update-ref refs/remotes/origin/dev HEAD   # stands in for origin/dev
run() { # name BEFORE_SHA
  export BEFORE_SHA=$2 GITHUB_SHA=$(git rev-parse HEAD)
  echo "--- $1 (before=${2:-<empty>})"
  bash -c "set -e; $BLOCK" ; echo "selected: $(tr '\0' ' ' < $RUNNER_TEMP/opal-changed-documents)"
}
# 1 normal push: one qmd changed
B=$(git rev-parse HEAD); echo b >> vignettes/a.qmd; echo y >> R.R; git commit -qam c1
run "normal push" "$B"
# 1b normal push, no document changed
B=$(git rev-parse HEAD); echo z >> R.R; git commit -qam c2
run "normal push, no docs changed" "$B"
# 2 force push: before SHA no longer exists in the checkout
run "force push, unreachable before" "1111111111111111111111111111111111111111"
# 2b force push where the old tip object exists nowhere (amend, gc)
B=$(git rev-parse HEAD); git reset -q --hard HEAD~1; git reflog expire --expire=now --all; git gc -q --prune=now
run "force push, old tip pruned" "$B"
# 3 new branch with all-zero before, branch has its own doc change
git checkout -qb feature; echo f >> vignettes/b.qmd; git commit -qam f1
run "new branch, changes vs dev" "0000000000000000000000000000000000000000"
# 3b new branch at the dev tip (merge base == GITHUB_SHA)
git checkout -q dev; git checkout -qb same; git update-ref refs/remotes/origin/dev HEAD
run "new branch at dev tip" "0000000000000000000000000000000000000000"
git checkout -q dev; git update-ref refs/remotes/origin/dev HEAD  # keep
# 3c new branch, origin/dev missing (no merge base)
git update-ref -d refs/remotes/origin/dev
run "new branch, no origin/dev" "0000000000000000000000000000000000000000"
# 4 before == GITHUB_SHA
run "before equals pushed commit" "$(git rev-parse HEAD)"
# 5 empty before
run "empty before" ""
