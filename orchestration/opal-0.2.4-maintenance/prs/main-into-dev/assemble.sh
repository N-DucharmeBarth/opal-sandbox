# usage: assemble.sh <main commit> <dev commit> ; in /home/user/opal-mtd
# Trials of 2026-12-24: assemble.sh 58750fe7 c4926d37, 58750fe7 b5d3d735, then 1fe78a25 3a12ea7d
# On the day of the release replace:
#   <main commit>: 1fe78a25 is the head of release-0.2.4 and stands for
#     the release. Give the merge commit of 0.2.4 on upstream/main instead (after
#     `git fetch upstream`), so that main becomes an ancestor of dev.
#   <dev commit>: upstream/dev of that day. If it is not 3a12ea7d, rebase
#     mid-docs-4 and mid-content-4 onto it first and set BASE to it.
# Commits of the release after 1fe78a25 are not in mid-content-4: port them first.
# 898a3853 is main before 0.2.4 (0.2.3); it stays.
# This resets the branch checked out in /home/user/opal-mtd (local-main-into-dev).
set -e
cd /home/user/opal-mtd; M=$1; DEV=$2
BASE=3a12ea7d  # the dev commit that mid-docs-4 and mid-content-4 start from
[ "$(git rev-parse $BASE^{commit})" = "$(git rev-parse $DEV^{commit})" ] || { echo "rebase onto $DEV first"; exit 1; }
[ -z "$(git status --porcelain)" ] || { echo "work tree not clean"; exit 1; }
git reset -q --hard $DEV
git merge -q -s ours --no-commit $M
git diff 898a3853 $M -- README.md README.Rmd | git apply --3way
git show $M:NEWS.md > NEWS.md
python3 - <<'E'
s=open('NEWS.md').read()
h='''# opal 0.2.9000 (development version)

- Development version between 0.2.4 and 0.3.0, on `dev`. It has everything in
  0.2.4. The new interface (`opal_config()`, `opal_setup()` and the functions
  around them) is described here with its first pre-release, 0.2.9001.
- Data that 0.2.4 still accepts, some with a warning, are refused here with an
  error that says what to change: a data list that defines no length grid, also
  when its vectors are variables in the workspace (#357), and `-Inf` observed
  catch in a stored object (#338).

'''
open('NEWS.md','w').write(h+s)
E
git add -A
git commit -q -F - <<'E'
Merge main (0.2.4) into dev

The code of 0.2.4 came from dev and was adapted to main, so dev keeps its own
code and tests. From main come NEWS.md and the version in the README. NEWS.md
gets a heading for the development version.

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01DnfY2JqmnMX5ckE6WEs1Fo
E
git cherry-pick $BASE..mid-docs-4 >/dev/null
git cherry-pick $BASE..mid-content-4 >/dev/null
git log --oneline --first-parent $DEV..HEAD; git diff --stat $DEV | tail -1
