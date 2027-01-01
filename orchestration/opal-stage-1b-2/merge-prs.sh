# Merge opal pull requests one after another, each only at the head that was checked:
#   bash merge-prs.sh 447=0464cfb6... 445=803263a8...    (number=full commit)
# Run as N-DucharmeBarth-NOAA. Safe to rerun: a merged one is left alone. Stops at the first that cannot be merged.
set -eu
R=N-DucharmeBarth-NOAA/opal; O=N-DucharmeBarth-NOAA
who=$(gh api user --jq .login | tr -d '\r')
[ "$who" = "$O" ] || { echo "logged in as $who; run: gh auth switch --user $O"; exit 1; }
[ $# -gt 0 ] || { echo "say which: number=commit"; exit 1; }
for a in "$@"; do
  n=${a%%=*}; sha=${a#*=}
  for try in 1 2 3 4 5 6; do
    state=$(gh pr view "$n" --repo $R --json state --jq .state | tr -d '\r')
    if [ "$state" = MERGED ]; then echo "$n: merged"; continue 2; fi
    [ "$state" = OPEN ] || { echo "$n: is $state; stopped"; exit 1; }
    # GitHub works out again whether a pull request can be merged after the one before it.
    gh pr merge "$n" --repo $R --merge --match-head-commit "$sha" < /dev/null || true
    sleep "${WAIT:-10}"
  done
  echo "$n: could not be merged; stopped"; exit 1
done
