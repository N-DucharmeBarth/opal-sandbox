#!/bin/bash
. /home/user/env.sh; cd /tmp/q; L=/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo
env P3_LIB=/home/user/p3-lib P3_LABEL=base DATASET=ioyft Rscript --no-init-file $L/scripts/32-tape-profile.R > $L/logs/32-tape-profile-ioyft-base.log 2>&1
DATASET=ioyft $L/scripts/32-run-combos.sh
