#!/bin/bash
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
cd /home/user/opal-sandbox/orchestration/opal-engine-study/phase3/a
for n in 16 32 64 128; do
  for st in deterministic random; do
    Rscript --no-init-file 04-cost.R /home/user/lib-proto trunc$n $st a2 > output/cost-trunc$n-$st.log 2>&1
  done
done
Rscript --no-init-file 04-cost.R /home/user/lib-proto ioyft deterministic a2 > output/cost-ioyft-deterministic.log 2>&1
echo DONE > output/cost-series.done
