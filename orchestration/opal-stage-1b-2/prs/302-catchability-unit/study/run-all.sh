#!/bin/bash
# All models and starts, three processes at once.
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
mkdir -p results/logs
for m in opakapaka npo_swo io_yft opal_baseline wcpo_bet; do for t in 1 3 0.333; do echo "$m $t"; done; done |
  xargs -P "${P:-3}" -L 1 bash -c 'timeout 3000 Rscript --no-init-file 01-fit.R "$@" > "results/logs/$1-$2.log" 2>&1' _
