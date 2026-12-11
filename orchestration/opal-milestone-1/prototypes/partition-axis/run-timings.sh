#!/usr/bin/env bash
# Runs every timing case one at a time, each in a fresh R process.
# Usage: bash run-timings.sh   (writes results.csv next to this script)
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
out="$here/results.csv"; rm -f "$out"
export OMP_NUM_THREADS=1
run() { Rscript --no-init-file "$here/timing-one.R" "$@" "$out" > /dev/null; echo "done: $*"; }
for cfgP in "shark 1" "shark 2" "tuna 1" "tuna 2" "tuna 4" "tuna 8"; do
  set -- $cfgP; c=$1; P=$2
  if [ "$P" = 1 ]; then for v in S0 S1 S2; do run $c $P A $v; done; fi
  for v in S0 S1 S2; do run $c $P F $v; done
  run $c $P D S0
done
