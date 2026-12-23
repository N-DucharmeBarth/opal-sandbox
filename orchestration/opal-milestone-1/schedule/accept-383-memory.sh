# PR 383: records why the peak-memory check failed and accepts it (opal's own route: a rationale line and a label). Run as N-DucharmeBarth-NOAA. Safe to run twice.
set -eu
R=N-DucharmeBarth-NOAA/opal
[ "$(gh api user --jq .login | tr -d '\r')" = N-DucharmeBarth-NOAA ] || { echo "Wrong login. Run: gh auth switch --user N-DucharmeBarth-NOAA"; exit 1; }
gh api repos/$R/pulls/383 --jq .body | tr -d '\r' > body-383.md
[ -s body-383.md ] || { echo "Description not downloaded; nothing changed"; exit 1; }
if ! grep -q "^Performance rationale:" body-383.md; then
  printf '\n%s\n' 'Performance rationale: peak RSS of `io_yft_setup` was 190 against 160 MB (+18.4%), which is noise of the measure. The 7 runs of the head were 161 to 220 MB, three of them as low as the base; PR 375 had 221 MB for `dev` itself. Repeated on one machine, the peak of both versions moves between 142 and 199 MiB with the timing of garbage collection, while the largest R heap is the same to 1 MB (424 to 467 MB over five settings). Setup time is unchanged (4.35 against 4.36 s).' >> body-383.md
  gh api -X PATCH repos/$R/pulls/383 -F body=@body-383.md --jq '"rationale added: " + .html_url'
fi
gh api repos/$R/labels/performance-accepted --jq .name > /dev/null 2>&1 || gh label create performance-accepted --repo $R --description "Maintainer accepted a benchmark change"
sleep 5
gh pr edit 383 --repo $R --add-label performance-accepted && echo "label set; the benchmark checks run again"
