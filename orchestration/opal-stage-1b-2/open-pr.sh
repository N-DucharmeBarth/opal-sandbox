# Open one reviewed opal pull request from the fork: bash open-pr.sh all   (or 409, 301a, 316, 417, 301b, 301p, 301f, 427, 377, 304, 301n, 303, 301r, 301c, 301k, 360, 411, 301m, 301i, 302, 361, 301u, plots, mcmc, use, newest-dev, newest-main)
# Run as N-DucharmeBarth-NOAA. Safe to rerun.
set -eu
R=N-DucharmeBarth-NOAA/opal; O=N-DucharmeBarth-NOAA; REF=claude/opal-1b-orchestrator-2; base=dev
case "${1:-}" in
  409) b=409-len-mid-workspace; sha=399ed1cf;;
  316) b=316-setup-hardening; sha=453de798;;
  301a) b=301-one-tape-builder; sha=005f895d;;
  417) b=417-length-within-age; sha=a0ffc3ba;;
  301b) b=301-object; sha=e7564735;;
  301p) b=301-curves-by-partition; sha=103bd2cfcb78;;
  301f) b=301-fits; sha=9992dbe117be;;
  427) b=427-setup-gaps; sha=eeb3c4e0182c;;
  377) b=377-tune-sigma-r; sha=8b441afb6ed0;;
  304) b=304-length-grid-tails; sha=3d7396dce10b;;
  301n) b=301-names; sha=e17dec350dc7;;
  303) b=303-outputs; sha=a2588be9;;
  301r) b=301-rdev-est; sha=4baf535385bc;;
  301c) b=301-profiles-grid-mcmc; sha=0d78cec30579;;
  301k) b=301-benchmarks; sha=d60d0906;;
  360) b=360-min-age; sha=a32a3eb2;;
  411) b=411-memory-setting; sha=d3b08846;;
  301m) b=301-parameter-names; sha=0464cfb65c4d;;
  301i) b=301-import; sha=d74459b3c7f3;;
  302) b=302-catchability-unit; sha=1c0b6fcf89cc;;
  361) b=361-bias-adjustment; sha=545ddb75;;
  plots) b=profile-plot-components; sha=553fce1a;;
  mcmc) b=mcmc-check-standards; sha=02b8ec9a;;
  use) b=usability-fixes; sha=2e7a778b;;
  fleet) b=likelihood-per-fleet; sha=3fbe208f;;
  heap) b=benchmark-heap-step; sha=bb31cce5;;
  small) b=301-processes-test; sha=7948b35f;;
  390) b=390-selectivity-messages; sha=cfd69cef;;
  weights) b=312-gradient-weights; sha=25e26dbf;;
  stock) b=311-stock-tables; sha=33efb72b;;
  trend) b=311-recruitment-trend; sha=8b63daa0;;
  report) b=398-fit-report; sha=818bf5d9;;
  prior) b=312-prior-posterior; sha=8226eb37;;
  msy) b=312-msy; sha=9be779aa;;
  fit) b=311-data-fit; sha=ff6ea38e;;
  osa) b=312-osa; sha=32078bb4;;
  301u) b=301-followups; sha=91d7a850;;
  newest-dev) b=newest-packages; sha=5cb8a0515a11;;
  newest-main) b=newest-packages; sha=5cb8a0515a11; base=main;;
  all) for k in 409 301a 316; do bash "$0" "$k"; done; exit 0;;
  *) echo "say which: 409, 301a, 316, 417, 301b, 301p, 301f, 427, 377, 304, 301n, 303, 301r, 301c, 301k, 360, 411, 301m, 301i, 302, 361, 301u, plots, mcmc, use, newest-dev, newest-main or all"; exit 1;;
esac
who=$(gh api user --jq .login | tr -d '\r')
[ "$who" = "$O" ] || { echo "logged in as $who; run: gh auth switch --user $O"; exit 1; }
old=$(gh api "repos/$R/pulls?state=all&head=N-DucharmeBarth:$b&base=$base" --jq '.[0].html_url // empty' | tr -d '\r')
if [ -n "$old" ] && [ "${2:-}" = text ]; then   # bash open-pr.sh <key> text: the newest text on an open pull request
  t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
  gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-stage-1b-2/prs/$b/pr-draft.md?ref=$REF" | tail -n +3 > "$t/body.md"
  gh api -X PATCH "repos/$R/pulls/${old##*/}" -F body=@"$t/body.md" > /dev/null
  echo "text updated: $old"; exit 0
fi
[ -z "$old" ] || { echo "already opened: $old"; exit 0; }
head=$(gh api "repos/N-DucharmeBarth/opal/commits/$b" --jq .sha | tr -d '\r')
case "$head" in $sha*) ;; *) echo "the branch is at $head, not at the checked $sha; ask me first"; exit 1;; esac
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT; cd "$t"
gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-stage-1b-2/prs/$b/pr-draft.md?ref=$REF" > pr.md
tail -n +3 pr.md > body.md
pr=$(gh api repos/$R/pulls -f title="$(head -1 pr.md | tr -d '\r' | sed 's/^# //')" -f head="N-DucharmeBarth:$b" -f base=$base -F maintainer_can_modify=false -F body=@body.md --jq .number | tr -d '\r')
echo "opened: https://github.com/$R/pull/$pr"
[ "$base" = dev ] || exit 0
gh issue edit "$pr" --repo $R --milestone "Stage 1b: new engine" > /dev/null
gh project item-add 1 --owner $O --url "https://github.com/$R/pull/$pr" > /dev/null
echo "added to the milestone and the board"
