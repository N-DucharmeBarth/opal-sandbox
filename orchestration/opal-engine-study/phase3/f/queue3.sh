#!/bin/bash
# ADREPORT / dynamic depletion present and equal; then cost rows
. /tmp/env.sh
cd /home/user/opal-sandbox/orchestration/opal-engine-study/phase3/f
PR=/home/user/lib-proto; DEV=/home/user/lib-dev
D="fixed=TRUE sel=batched zero_cells=TRUE"
REC="$D lik=lean dyn=ops catch=pope_cap_scalar"
for m in opaka ioyft wcpo; do
  # unfished trajectory kept: rec (ops, lean Pope, scalar cap, dyn_skip0 FALSE) against dev; and lean Baranov against plain Baranov
  F_REFLIB=$DEV Rscript --no-init-file exact.R $PR adrep-rec-vs-dev-$m $m "" "$REC dyn_skip0=FALSE" "$REC dyn_skip0=TRUE" > output/adrep-rec-$m.log 2>&1
  Rscript --no-init-file exact.R $PR adrep-baranov-$m $m "$D dyn=walk catch=baranov_solve" "$D lik=lean dyn=ops catch=baranov_lean" > output/adrep-baranov-$m.log 2>&1
done
echo DONE > output/queue3.done
