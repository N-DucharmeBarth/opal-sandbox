#!/bin/bash
# FD-Newton: NITER iterations from state $1 (an rds with $par and $full). Workers in parallel, then the combine step.
. /home/user/env.sh; cd /tmp/q; L=/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo
FROM=$1; NITER=${2:-4}; NW=${NW:-3}
export P3_LIB=/home/user/p3-lib-all P3_FIXED=1 P3_LIK=1 P3_SEL=1 P3_DYN=1 S3_STAGE=${S3_STAGE:-3} NW=$NW
for it in $(seq 1 $NITER); do
  for w in $(seq 1 $NW); do IT=$it W=$w FROM=$FROM Rscript --no-init-file $L/scripts/35-newton-worker.R > $L/logs/35-newton-it$it-w$w.log 2>&1 & done
  wait
  IT=$it FROM=$FROM Rscript --no-init-file $L/scripts/35-newton-combine.R > $L/logs/35-newton-it$it-combine.log 2>&1
  FROM=$L/output/35-state-it$it.rds
  cat $L/logs/35-newton-it$it-combine.log | tail -4
  m=$(grep "after step" $L/logs/35-newton-it$it-combine.log | sed 's/.*max|g| //'); awk -v m="$m" 'BEGIN{exit !(m<1e-3)}' && break
done
