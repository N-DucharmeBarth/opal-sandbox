#!/bin/bash
# one job at a time (4-core machine); load average recorded in each log line
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
cd /home/user/opal-sandbox/orchestration/opal-engine-study/p1-reduced-rank
run() { Rscript --no-init-file "$@" >> logs/cost-scan.log 2>&1; }
run scripts/02-cost-yft.R full 256
for r in 10 40 80; do run scripts/02-cost-yft.R ar5 $r; done
for r in 10 20 40 80; do run scripts/02-cost-yft.R ar9 $r; done
for r in 20 40; do run scripts/02-cost-yft.R spl $r; done
for m in 2 4 8; do for r in 20 40 $((256*m/12)); do run scripts/03-cost-synth.R $m ar5 $r; done; done
echo SCAN-DONE >> logs/cost-scan.log
