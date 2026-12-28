# When PRs 407 and 408 are in dev: rebase, check that only NEWS.md differs from the tested trial, push, fill in the head.
set -eu
T=7043d89c8689e8310e9397fd80f0989e23fbd95f; B=pre-release-0.2.9001; cd /home/user/opal-mtf
[ -z "$(git status --porcelain)" ]; git fetch -q upstream; git fetch -q origin
git merge-base --is-ancestor 4a95fe00 upstream/dev && git merge-base --is-ancestor 43333a9d upstream/dev || { echo "407 or 408 is not in dev"; exit 1; }
[ "$(git diff --name-only 43333a9d upstream/pr408)" = "" ]
git rebase -q --onto upstream/dev 4a95fe00 $B
git log --oneline upstream/dev..HEAD
[ "$(git diff --name-only $T HEAD)" = NEWS.md ] || { echo "Other files differ from the trial:"; git diff --stat $T HEAD; exit 1; }
git push -u origin $B; H=$(git rev-parse HEAD); sed -i "s/HEAD_SHA=[^ ;]*/HEAD_SHA=$H/" /home/user/opal-sandbox/orchestration/opal-0.2.4-maintenance/pre-release/release-0.2.9001.sh; echo "head $H"
