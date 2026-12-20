#!/bin/bash
# task 4/5: costs (Baranov plain, Baranov lean; the cap with per-step selectivity before/after), then the two io-yft fits, then WCPO rows
. /tmp/env.sh
cd /home/user/opal-sandbox/orchestration/opal-engine-study/phase3/f
while [ ! -f output/queue3.done ]; do sleep 10; done
export K_SIGMA=map
P2=/home/user/lib-proto3
B="fixed=TRUE sel=batched zero_cells=TRUE lik=lean dyn=ops"
row() { m=$1; sel=$2; lab=$3; shift 3; F_SELSTEP=$sel ./run-cost.sh $P2 $m $lab $B "$@" dyn_skip0=FALSE; }
for sel in 0 1; do row ioyft $sel bar-baranov_lean-sel$sel catch=baranov_lean; row ioyft $sel bar-baranov_solve-sel$sel catch=baranov_solve; done
row ioyft 1 cap-after-sel1 catch=pope_cap_scalar
row ioyft 1 pope-sel1 catch=pope
unset K_SIGMA
# the two fits (fast driver, sigma_R estimated), one at a time, nothing else running
for c in baranov_lean pope_cap_scalar; do
  Rscript --no-init-file fit.R $P2 ioyft fit-$c fixed=TRUE sel=batched zero_cells=TRUE lik=lean dyn=ops catch=$c dyn_skip0=FALSE > output/fit-$c.log 2>&1
done
export K_SIGMA=map
row wcpo 0 bar-baranov_lean-sel0 catch=baranov_lean; row wcpo 0 bar-baranov_solve-sel0 catch=baranov_solve
row wcpo 1 cap-after-sel1 catch=pope_cap_scalar
row wcpo 1 bar-baranov_lean-sel1 catch=baranov_lean
row wcpo 1 bar-baranov_solve-sel1 catch=baranov_solve
row wcpo 1 pope-sel1 catch=pope
echo DONE > output/queue4.done
