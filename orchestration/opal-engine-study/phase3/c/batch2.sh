#!/bin/bash
cd /home/user/opal-sandbox/orchestration/opal-engine-study/phase3/c
while pgrep -f batch1.sh >/dev/null; do sleep 20; done
P3="fixed=TRUE zero_cells=TRUE sel=batched dyn=lean dyn_skip0=TRUE"
PRE="fixed=TRUE zero_cells=TRUE"
./runcost.sh ioyft "o1-lf2-lik-rerun" K_LIK=lf=2 $PRE lik=lean
for lf in 3 2 1; do ./runcost.sh ioyft "o1-lf$lf-pre" K_LIK=lf=$lf $PRE; done
# option 3: estimated key (growth free), multinomial and DM
for lf in 1 3; do
  e="K_LIK=lf=$lf;K_GROWTH=free"
  ./runcost.sh ioyft "o3-lf$lf-off" $e
  ./runcost.sh ioyft "o3-lf$lf-pre" $e $PRE
  ./runcost.sh ioyft "o3-lf$lf-lik" $e $PRE lik=lean
done
# WCPO (weight and length compositions, multinomial)
./runcost.sh wcpo "w-off" none
./runcost.sh wcpo "w-pre" none $PRE
./runcost.sh wcpo "w-lik" none $PRE lik=lean
./runcost.sh wcpo "w-p3" none $P3 lik=lean
./runcost.sh wcpo "o3-off" K_GROWTH=free
./runcost.sh wcpo "o3-pre" K_GROWTH=free $PRE
./runcost.sh wcpo "o3-lik" K_GROWTH=free $PRE lik=lean
