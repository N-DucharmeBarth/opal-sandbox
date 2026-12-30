#!/bin/bash
# Every case with each value, four processes at once; then each from the other's result.
# bash run-all.sh [from-other]
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
mkdir -p results/logs
cases="opal_baseline wcpo_bet epo_bet io_yft npo_swo io_yft_ends_low io_yft_starts_high opakapaka opakapaka_ends_low opakapaka_starts_high"
for c in ${CASES:-$cases}; do for t in "renormalise accumulate" "accumulate renormalise"; do
  set -- $t; [ "$FROM" ] && echo "$c $1 $2" || echo "$c $1"
done; done | xargs -P 4 -L 1 bash -c 'timeout 1500 Rscript --no-init-file 02-fit.R "$@" > "results/logs/$(echo "$@" | tr " " "-").log" 2>&1' _
