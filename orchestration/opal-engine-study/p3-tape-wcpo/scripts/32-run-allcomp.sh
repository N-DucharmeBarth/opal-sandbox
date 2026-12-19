#!/bin/bash
. /home/user/env.sh; cd /tmp/q; L=/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo
for DS in wcpo ioyft; do
env P3_LIB=/home/user/p3-lib-all P3_LABEL=allcomp DATASET=$DS P3_FIXED=1 P3_LIK=1 P3_SEL=1 P3_DYN=1 Rscript --no-init-file $L/scripts/32-tape-profile.R > $L/logs/32-tape-profile-$DS-allcomp.log 2>&1
done
