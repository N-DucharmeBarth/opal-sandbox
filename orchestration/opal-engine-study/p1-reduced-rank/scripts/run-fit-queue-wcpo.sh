#!/bin/bash
# WCPO bigeye fits, one at a time (stream C), 60 min cap each
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
cd /home/user/opal-sandbox/orchestration/opal-engine-study/p1-reduced-rank
runw() { sc=$1; shift; SCALE=$sc Rscript --no-init-file scripts/04-fit.R "$@" >> logs/fits-wcpo.log 2>&1; }
runw 1 wcpo ar5 20 est 3600
runw 1 wcpo ar5 40 est 3600
runw 1 wcpo spl 20 est 3600
runw 1 wcpo ar9 20 est 3600
echo FITS-WCPO-DONE >> logs/fits-wcpo.log
