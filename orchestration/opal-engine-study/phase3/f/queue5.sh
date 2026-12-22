#!/bin/bash
# the two io-yft fits (unloaded machine, one at a time), then the WCPO cap row
. /tmp/env.sh
cd /home/user/opal-sandbox/orchestration/opal-engine-study/phase3/f
P=/home/user/lib-proto3
export D_SKIP_SD=1 D_POLISH=0
O="fixed=TRUE sel=batched zero_cells=TRUE lik=lean dyn=ops dyn_skip0=FALSE"
D_CAP_MIN=40 Rscript --no-init-file fit.R $P ioyft fit-pope_cap_scalar $O catch=pope_cap_scalar > output/fit-pope_cap_scalar.log 2>&1
D_CAP_MIN=45 Rscript --no-init-file fit.R $P ioyft fit-baranov_lean $O catch=baranov_lean > output/fit-baranov_lean.log 2>&1
unset D_SKIP_SD D_POLISH
export K_SIGMA=map
F_SELSTEP=1 ./run-cost.sh $P wcpo cap-after-sel1 $O catch=pope_cap_scalar
echo DONE > output/queue5.done
