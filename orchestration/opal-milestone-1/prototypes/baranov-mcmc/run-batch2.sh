#!/bin/bash
# Reruns (the first dense runs of baranov_k3, pope_1 and pope_4 were lost to
# an edit of the running script) and the stan-metric estimated-F pair.
cd "$(dirname "$0")"
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
export NUTS_FIT_DIR=${NUTS_FIT_DIR:-/tmp}
run() { m=$1; met=$2; NUTS_METRIC=$met Rscript --no-init-file test3-nuts.R $m 4 500 500 > cache/nuts-$m-$met.log 2>&1; }
export -f run
printf '%s\n' "baranov_k3 dense" "pope_1 dense" "pope_4 dense" "estf05_c stan" "estf05_nc stan" \
  | xargs -P 2 -L 1 bash -c 'run $0 $1'
