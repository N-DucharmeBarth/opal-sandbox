#!/bin/bash
# Reruns after the container restart of 18:40 UTC killed pope_4 (dense) and
# baranov_k3 (stan metric); then the estimated-F stan-metric pair. All with
# the 4 chains in parallel (NUTS_CORES=4), two runs at a time.
cd "$(dirname "$0")"
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8 NUTS_CORES=4
export NUTS_FIT_DIR=${NUTS_FIT_DIR:-/tmp}
NUTS_METRIC=dense Rscript --no-init-file test3-nuts.R pope_4 4 500 500 > cache/nuts-pope_4-dense.log 2>&1 &
NUTS_METRIC=stan NUTS_TAG=-150 Rscript --no-init-file test3-nuts.R baranov_k3 4 150 150 > cache/nuts-baranov_k3-stan-150.log 2>&1
wait
NUTS_METRIC=stan NUTS_TAG=-150 Rscript --no-init-file test3-nuts.R estf05_c 4 150 150 > cache/nuts-estf05_c-stan-150.log 2>&1 &
NUTS_METRIC=stan NUTS_TAG=-150 Rscript --no-init-file test3-nuts.R estf05_nc 4 150 150 > cache/nuts-estf05_nc-stan-150.log 2>&1
wait
