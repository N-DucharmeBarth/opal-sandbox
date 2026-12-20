#!/bin/bash
# task 3: exactness of lean Baranov against plain Baranov (reference: plain Baranov under the plain walk), unfished trajectory kept
. /tmp/env.sh
cd /home/user/opal-sandbox/orchestration/opal-engine-study/phase3/f
PR=/home/user/lib-proto
D="fixed=TRUE sel=batched zero_cells=TRUE"
for m in opaka ioyft wcpo; do
 for sel in 0 1; do
  [ $m = opaka ] && [ $sel = 1 ] && continue
  for pur in estimation full; do
   L=""; [ $pur = estimation ] && L="lik=lean"
   F_SELSTEP=$sel Rscript --no-init-file exact.R $PR ${m}-sel$sel-$pur $m "$D purpose=$pur dyn=walk catch=baranov_solve" \
     "$D purpose=$pur dyn=walk catch=baranov_lean" "$D purpose=$pur dyn=ops catch=baranov_solve $L" "$D purpose=$pur dyn=ops catch=baranov_lean $L" \
     > output/exact-$m-sel$sel-$pur.log 2>&1
  done
 done
done
echo DONE > output/queue2.done
