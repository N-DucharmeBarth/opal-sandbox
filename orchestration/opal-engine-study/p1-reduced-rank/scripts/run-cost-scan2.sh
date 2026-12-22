#!/bin/bash
# remaining synthetic cost jobs (runs concurrently with the fit queue; load recorded in every log line)
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
cd /home/user/opal-sandbox/orchestration/opal-engine-study/p1-reduced-rank
while pgrep -f 03-cost-synth.R > /dev/null; do sleep 10; done
run() { Rscript --no-init-file "$@" >> logs/cost-scan.log 2>&1; }
for j in "2 40" "2 21" "4 20" "4 40" "4 85" "8 20" "8 40" "8 171"; do set -- $j; run scripts/03-cost-synth.R $1 ar5 $2; done
echo SCAN-DONE >> logs/cost-scan.log
