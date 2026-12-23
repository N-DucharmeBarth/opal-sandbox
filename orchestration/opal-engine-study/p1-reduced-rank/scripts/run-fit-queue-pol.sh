#!/bin/bash
# polynomial bases (MFCL-style), random vs penalised-fixed coefficients (stream D)
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
cd /home/user/opal-sandbox/orchestration/opal-engine-study/p1-reduced-rank
run() { fz=$1; log=$2; shift; shift; FIXEDZ=$fz SCALE=1 Rscript --no-init-file scripts/04-fit.R "$@" >> logs/$log 2>&1; }
for r in 20 40; do run 0 fits-yft-pol.log yft pol $r fixed; run 1 fits-yft-pol.log yft pol $r fixed; done
for r in 20 40; do run 0 fits-wcpo-pol.log wcpo pol $r est 3600; run 1 fits-wcpo-pol.log wcpo pol $r fixed 3600; done
for r in 20 40; do run 0 fits-yft-pol.log yft pty $r fixed; done
run 0 fits-wcpo-pol.log wcpo pty 20 est 3600
echo FITS-POL-DONE >> logs/fits-yft-pol.log
