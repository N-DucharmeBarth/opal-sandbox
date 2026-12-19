#!/bin/bash
# follow-up: stage 4 (sigma_R + par_sel[16],[19] fixed, all deviations free), stage 5 (sigma_R fixed alone); driver (d), reduced engine, 45 min each, side by side
. /home/user/env.sh; cd /tmp/q; L=/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo
export P3_LIB=/home/user/p3-lib-all P3_FIXED=1 P3_LIK=1 P3_SEL=1 P3_DYN=1 S3_CAP=2700 S3_DRIVER=d
S3_STAGE=4 Rscript --no-init-file $L/scripts/31-laplace-fit.R > $L/logs/31-stage4-d.log 2>&1 &
S3_STAGE=5 Rscript --no-init-file $L/scripts/31-laplace-fit.R > $L/logs/31-stage5-d.log 2>&1 &
wait
