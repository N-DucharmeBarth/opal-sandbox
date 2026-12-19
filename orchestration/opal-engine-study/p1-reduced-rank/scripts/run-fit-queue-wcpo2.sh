#!/bin/bash
# more WCPO fits after queue 1 (stream C)
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
cd /home/user/opal-sandbox/orchestration/opal-engine-study/p1-reduced-rank
while ! grep -q FITS-WCPO-DONE logs/fits-wcpo.log; do sleep 20; done
runw() { sc=$1; shift; SCALE=$sc Rscript --no-init-file scripts/04-fit.R "$@" >> logs/fits-wcpo.log 2>&1; }
runw 1 wcpo ar5 10 est 3600
runw 1 wcpo ar5 80 est 3600
runw 1 wcpo spl 40 est 3600
runw 1 wcpo ar5 40 fixed 3600
runw 0 wcpo ar5 20 est 3600
runw 1 wcpo ar9 40 est 3600
echo FITS-WCPO2-DONE >> logs/fits-wcpo.log
