#!/bin/bash
# Baranov Laplace fit warm-started from the Pope optimum (3 min per gradient call: cold start is out of reach), then joint-only cost rows
. /tmp/env.sh
cd /home/user/opal-sandbox/orchestration/opal-engine-study/phase3/f
P=/home/user/lib-proto3
O="fixed=TRUE sel=batched zero_cells=TRUE lik=lean dyn=ops dyn_skip0=FALSE"
D_SKIP_SD=1 D_POLISH=0 D_CAP_MIN=45 D_START=output/pope-optimum.rds Rscript --no-init-file fit.R $P ioyft fit-baranov_lean-warm $O catch=baranov_lean > output/fit-baranov_lean-warm.log 2>&1
export K_SIGMA=map K_LAPLACE=0
for sel in 0 1; do
  F_SELSTEP=$sel ./run-cost.sh $P wcpo bar-baranov_lean-sel$sel-joint $O catch=baranov_lean
  F_SELSTEP=$sel ./run-cost.sh $P wcpo bar-baranov_solve-sel$sel-joint $O catch=baranov_solve
  F_SELSTEP=$sel ./run-cost.sh $P wcpo cap-sel$sel-joint $O catch=pope_cap_scalar
  F_SELSTEP=$sel ./run-cost.sh $P wcpo pope-sel$sel-joint $O catch=pope
done
F_SELSTEP=1 ./run-cost.sh $P ioyft pope-sel1-joint $O catch=pope
for sk in FALSE TRUE; do Rscript --no-init-file adrep-time.R $P ioyft $sk >> output/adrep-time.log 2>&1; done
echo DONE > output/queue6.done
