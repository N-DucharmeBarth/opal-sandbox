#!/bin/bash
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
T=/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/t
while kill -0 1495 2>/dev/null; do sleep 10; done
Rscript --no-init-file $T/fit.R /home/user/lib-proto ioyft lap fast rec ioyft-step-fast-rec selstep=1 > $T/logs/ioyft-step-fast-rec.log 2>&1
echo done > $T/logs/laneA2.done
