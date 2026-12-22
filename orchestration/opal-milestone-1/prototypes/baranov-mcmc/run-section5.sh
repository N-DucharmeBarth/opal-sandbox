#!/bin/bash
# NUTS runs for brief section 5 (two at a time); timings are taken from
# gradient counts x a separate quiet benchmark, so load does not matter.
cd "$(dirname "$0")"
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
run() { m=$1; met=$2; NUTS_METRIC=$met Rscript --no-init-file test3-nuts.R $m 4 500 500 > cache/nuts-$m-$met.log 2>&1; }
export -f run
printf '%s\n' "estf05_c dense" "estf05_nc dense" "pope_1_nocap dense" "estf01_c dense" \
  "baranov_k3 stan" "baranov_k3_scaled stan" | xargs -P 2 -L 1 bash -c 'run $0 $1'
