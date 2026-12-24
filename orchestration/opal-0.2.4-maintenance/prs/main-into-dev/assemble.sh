# usage: assemble.sh <main commit> <dev commit> ; in /home/user/opal-mtd
set -e
cd /home/user/opal-mtd; M=$1; DEV=$2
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
  error that says what to change: a data list without a length grid, also when
  the length vectors are variables in the workspace (#357), and `-Inf` observed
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
git cherry-pick 59bd47ab..mid-docs >/dev/null
git cherry-pick 59bd47ab..mid-content >/dev/null
git log --oneline --first-parent $DEV..HEAD; git diff --stat $DEV | tail -1
