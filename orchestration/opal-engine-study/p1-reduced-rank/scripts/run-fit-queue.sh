#!/bin/bash
# runs after the cost scan; one fit at a time
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
cd /home/user/opal-sandbox/orchestration/opal-engine-study/p1-reduced-rank
while ! grep -q SCAN-DONE logs/cost-scan.log; do sleep 20; done
run() { sc=$1; shift; SCALE=$sc Rscript --no-init-file scripts/04-fit.R "$@" >> logs/fits-yft.log 2>&1; }
runw() { sc=$1; shift; SCALE=$sc Rscript --no-init-file scripts/04-fit.R "$@" >> logs/fits-wcpo.log 2>&1; }
run 1 yft ar5 20 fixed; run 0 yft ar5 20 fixed
for r in 40 10 80; do run 1 yft ar5 $r fixed; done
for r in 20 40 10 80; do run 1 yft ar5 $r est; done
for r in 20 40; do run 1 yft ar9 $r fixed; run 1 yft ar9 $r est; done
for r in 20 40; do run 1 yft spl $r fixed; run 1 yft spl $r est; done
runw 1 wcpo ar5 20 est 3600
runw 1 wcpo ar5 40 est 3600
runw 1 wcpo spl 20 est 3600
runw 1 wcpo ar9 20 est 3600
echo FITS-DONE >> logs/fits-wcpo.log
