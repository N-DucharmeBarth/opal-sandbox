#!/bin/bash
# the three 60-minute fits run side by side (fast engine: patches pre + lik + sel + dyn; objective identical to the W engine) plus the roughness diagnostic
. /home/user/env.sh; cd /tmp/q; L=/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo
export P3_LIB=/home/user/p3-lib-all P3_FIXED=1 P3_LIK=1 P3_SEL=1 P3_DYN=1 S3_CAP=3600
S3_STAGE=2 S3_DRIVER=d Rscript --no-init-file $L/scripts/31-laplace-fit.R > $L/logs/31-stage2-d.log 2>&1 &
S3_STAGE=3 S3_DRIVER=d Rscript --no-init-file $L/scripts/31-laplace-fit.R > $L/logs/31-stage3-d-60min.log 2>&1 &
S3_STAGE=3 S3_DRIVER=default Rscript --no-init-file $L/scripts/31-laplace-fit.R > $L/logs/31-stage3-default.log 2>&1 &
Rscript --no-init-file $L/scripts/37-roughness.R > $L/logs/37-roughness.log 2>&1 &
wait
