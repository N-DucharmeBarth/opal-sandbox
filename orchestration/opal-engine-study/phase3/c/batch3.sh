#!/bin/bash
cd /home/user/opal-sandbox/orchestration/opal-engine-study/phase3/c
while pgrep -f batch2.sh >/dev/null; do sleep 20; done
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
(cd /home/user && rm -rf lib-c4 && mkdir lib-c4 && R CMD INSTALL --no-docs -l lib-c4 opal > /tmp/inst-c4.log 2>&1)
export OPAL_LIB=/home/user/lib-c4
P3="fixed=TRUE zero_cells=TRUE sel=batched dyn=lean dyn_skip0=TRUE"
PRE="fixed=TRUE zero_cells=TRUE"
# option 4: per-step selectivity (data multiplier on the AD selectivity)
./runcost.sh ioyft "o4-lf3-walk" "K_LIK=lf=3;K_SELMULT=1" $PRE dyn=walk
./runcost.sh ioyft "o4-lf3-lean" "K_LIK=lf=3;K_SELMULT=1" $P3 lik=lean
# combined, estimated key: P3 + C on io-yft DM / WCPO with growth free
./runcost.sh ioyft "c-lf3-g" "K_LIK=lf=3;K_GROWTH=free" $P3 lik=lean
