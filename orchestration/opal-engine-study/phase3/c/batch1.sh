#!/bin/bash
cd /home/user/opal-sandbox/orchestration/opal-engine-study/phase3/c
P3="fixed=TRUE zero_cells=TRUE sel=batched dyn=lean dyn_skip0=TRUE"
for lf in 3 2 1; do
  e="K_LIK=lf=$lf"
  ./runcost.sh ioyft "o1-lf$lf-off" $e
  ./runcost.sh ioyft "o1-lf$lf-lik" $e fixed=TRUE zero_cells=TRUE lik=lean
  ./runcost.sh ioyft "o1-lf$lf-p3" $e $P3
  ./runcost.sh ioyft "o1-lf$lf-p3lik" $e $P3 lik=lean
done
