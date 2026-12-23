#!/bin/bash
# Worker D: WCPO (opal_baseline) cells: catch x lik x dyn, constant selectivity, multinomial (WCPO's own likelihoods), one at a time.
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
D=/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/d
for catch in pope pope_cap_scalar; do for lik in plain lean; do for dyn in walk lean ops; do
  lab="det-c${catch#pope_cap_}-lf1-$lik-s0-$dyn"
  [ -f $D/output/cells/wcpo-$lab.rds ] && continue
  D_LF=1 D_SELSTEP=0 D_SPARSE=0 Rscript --no-init-file $D/cell.R /home/user/lib-proto wcpo $lab state=deterministic catch=$catch lik=$lik dyn=$dyn > $D/output/logs/wcpo-$lab.log 2>&1 || echo "FAILED $lab"
done; done; done
echo "wcpo done"
