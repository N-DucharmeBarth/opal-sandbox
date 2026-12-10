#!/bin/bash
# Section 5 B1/B2 comparisons with Stan's diagonal metric, cut to 4x(150+150)
# for all four variants alike: the first stan-metric run (baranov_k3,
# 4x(500+500)) had not finished one chain after 3.7 h and was stopped.
cd "$(dirname "$0")"
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
export NUTS_FIT_DIR=${NUTS_FIT_DIR:-/tmp} NUTS_METRIC=stan NUTS_TAG=-150
run() { Rscript --no-init-file test3-nuts.R $1 4 150 150 > cache/nuts-$1-stan-150.log 2>&1; }
export -f run
printf '%s\n' baranov_k3 baranov_k3_scaled estf05_c estf05_nc | xargs -P 2 -L 1 bash -c 'run $0'
