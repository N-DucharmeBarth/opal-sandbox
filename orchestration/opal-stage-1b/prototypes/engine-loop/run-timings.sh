#!/usr/bin/env bash
# Runs every timing case alone in a fresh R process, engines interleaved within
# each repeat. Usage: bash run-timings.sh [models] [reps]  (writes results.csv)
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
out="$here/results.csv"; rm -f "$out"
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
models="${1:-opaka io_yft}"; reps="${2:-5}"
for m in $models; do
  for r in $(seq 1 "$reps"); do
    for e in opal p1_batched p1_event; do
      Rscript --no-init-file "$here/timing-one.R" "$m" "$e" "$r" "$out" > /dev/null
      echo "done: $m $e rep $r"
    done
  done
done
