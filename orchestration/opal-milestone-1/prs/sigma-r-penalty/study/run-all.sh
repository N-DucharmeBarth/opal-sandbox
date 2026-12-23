#!/bin/bash
# All long runs, 4 workers. Every replicate has its own file: run again to continue.
cd "$(dirname "$0")" && L=/home/user/runs/log && mkdir -p $L
par() { local tag=$1; shift; for w in 1 2 3 4; do Rscript --no-init-file "$1" "$2" "$3" $w 4 "${@:4}" >> $L/$tag-$w.log 2>&1 & done; wait; }
STUDY_OUT=/home/user/runs/selftest par selftest run-opaka.R 1 8 0.6 50
par truncate run-truncate.R 1 100
for r in 1 21 41 61 81; do par opaka run-opaka.R $r $((r + 19)); done
[ -f /home/user/runs/io-yft/truth.rds ] || Rscript --no-init-file run-io-yft.R truth > $L/io-truth.log 2>&1
par io-yft run-io-yft.R 1 12
