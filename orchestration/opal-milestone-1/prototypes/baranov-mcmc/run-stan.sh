#!/bin/bash
# Section 5 B1/B2 comparisons with Stan's diagonal metric, cut to 4x(150+150)
# for all four variants alike: the first stan-metric run (baranov_k3,
# 4x(500+500), chains in sequence) had not finished one chain after 3.7 h.
# Variants run one after another, each with its 4 chains in parallel.
cd "$(dirname "$0")"
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
export NUTS_FIT_DIR=${NUTS_FIT_DIR:-/tmp} NUTS_METRIC=stan NUTS_TAG=-150 NUTS_CORES=4
for m in baranov_k3_scaled baranov_k3 estf05_c estf05_nc; do
  Rscript --no-init-file test3-nuts.R $m 4 150 150 > cache/nuts-$m-stan-150.log 2>&1
done
