#!/bin/bash
# task 1: unfished trajectory kept; one job at a time
cd /home/user/opal-sandbox/orchestration/opal-engine-study/phase3/f
export K_SIGMA=map
DEV=/home/user/lib-dev; PR=/home/user/lib-proto
REC="fixed=TRUE sel=batched zero_cells=TRUE lik=lean dyn=ops catch=pope_cap_scalar"
for m in ioyft wcpo; do
  [ $m = wcpo ] && ./run-cost.sh $DEV wcpo dev-const
  for sel in 0 1; do
    for sk in TRUE FALSE; do
      F_SELSTEP=$sel ./run-cost.sh $PR $m rec-skip0$sk-sel$sel $REC dyn_skip0=$sk
    done
  done
done
echo DONE > output/queue1.done
