#!/bin/bash
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
T=/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/t
Rscript --no-init-file $T/fit.R /home/user/lib-dev ioyft lap default dev ioyft-lap-def-dev cap_min=100 > $T/logs/ioyft-lap-def-dev.log 2>&1
echo done > $T/logs/laneA3.done
