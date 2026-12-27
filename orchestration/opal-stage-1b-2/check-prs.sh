# What GitHub's checks say about opal pull requests: bash check-prs.sh 420 421 422
# Only reads. Prints a short report to paste; run it again while checks are running.
set -u
R=N-DucharmeBarth-NOAA/opal
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
g() { gh api "repos/$R/$1" --jq "$2" | tr -d '\r'; }
for pr in "$@"; do
  sha=$(g "pulls/$pr" .head.sha) || exit 1
  echo "#### $pr ${sha:0:8}  merge state: $(g "pulls/$pr" .mergeable_state)"
  g "commits/$sha/check-runs?per_page=100" '.check_runs[] | [.id, .status, (.conclusion // "-"), .app.slug, .name] | @tsv' > "$t/runs" || exit 1
  awk -F'\t' '{print "  " ($2 == "completed" ? $3 : $2) "  " $5}' "$t/runs" | sort | uniq -c
  waiting=$(g "actions/runs?head_sha=$sha&per_page=100" '.workflow_runs[] | select(.status != "completed") | .status + " " + .name')
  [ -z "$waiting" ] || { echo "  NOT FINISHED:"; echo "$waiting" | sed 's/^/    /'; continue; }
  while IFS=$'\t' read -r id status result app name; do
    [ "$app" = github-actions ] || continue
    [ "$result" != skipped ] || continue
    echo "-- $name: $result"
    g "actions/jobs/$id" '.steps[] | select(.conclusion != "success" and .conclusion != "skipped") | "   step " + (.conclusion // "-") + ": " + .name' < /dev/null
    g "check-runs/$id/annotations?per_page=50" '.[] | "   note " + .annotation_level + ": " + (.message | gsub("\n"; " ") | .[0:260])' < /dev/null | sort | uniq -c | head -8
    gh api "repos/$R/actions/jobs/$id/logs" < /dev/null 2> /dev/null | tr -d '\r' | sed 's/^[0-9TZ:.-]* //; s/\x1b\[[0-9;]*m//g' > "$t/log"
    [ -s "$t/log" ] || { echo "   (no log)"; continue; }
    grep -E '\[ FAIL [0-9]+|^Status: |^Execution halted|BENCHMARK_(BASE|HEAD)_SHA: |timing improved|Skipping benchmark' "$t/log" | sort | uniq | tail -8 | cut -c1-200 | sed 's/^/   /'
  done < "$t/runs"
  run=$(g "actions/runs?head_sha=$sha&event=pull_request&per_page=100" '[.workflow_runs[] | select(.name == "benchmarks")][0].id // empty')
  if [ -n "$run" ]; then
    rm -rf "$t/bench"; gh run download "$run" --repo "$R" --dir "$t/bench" > /dev/null 2>&1 < /dev/null
    find "$t/bench" -name summary.md 2> /dev/null | sort | while read -r f; do
      echo "-- $(basename "$(dirname "$f")")"; tr -d '\r' < "$f" | grep -v '^ *$' | cut -c1-170 | head -45
    done
  fi
done
echo "#### end"
