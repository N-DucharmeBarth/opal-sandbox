#!/bin/bash
# tape lines of the full objective for each patch combination (flags only matter in the p3-lib-all engine build)
. /home/user/env.sh; cd /tmp/q; L=/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo
DS=${DATASET:-wcpo}
run() { lab=$1; shift; env P3_LIB=/home/user/p3-lib-all P3_FULLONLY=1 P3_LABEL=$lab DATASET=$DS "$@" Rscript --no-init-file $L/scripts/32-tape-profile.R > $L/logs/32-tape-profile-$DS-$lab.log 2>&1; }
run dyn P3_FIXED=1 P3_DYN=1
run dynskip0 P3_FIXED=1 P3_DYN=1 P3_SKIP0=1
run all P3_FIXED=1 P3_LIK=1 P3_SEL=1 P3_DYN=1
run allskip0 P3_FIXED=1 P3_LIK=1 P3_SEL=1 P3_DYN=1 P3_SKIP0=1
