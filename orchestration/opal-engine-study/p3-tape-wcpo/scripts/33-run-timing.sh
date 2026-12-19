#!/bin/bash
# one configuration after the other, nothing else running
. /home/user/env.sh; cd /tmp/q; L=/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo
DS=${DATASET:-wcpo}
run() { lab=$1; shift; env P3_LIB=/home/user/p3-lib-all P3_LABEL=$lab DATASET=$DS "$@" Rscript --no-init-file $L/scripts/33-timing.R > $L/logs/33-timing-$DS-$lab.log 2>&1; }
run base
run lik P3_FIXED=1 P3_LIK=1
run dyn P3_FIXED=1 P3_DYN=1
run all P3_FIXED=1 P3_LIK=1 P3_SEL=1 P3_DYN=1
