cd /home/user
Z_LIB=/home/user/z-lib-base Z_SKIP=FALSE Z_TAG=base R --no-init-file -q -f /home/user/wt-z/orchestration/opal-engine-study/z-zero-cell-osa-sim/scripts/02-compare.R > z-cache/02-base.log 2>&1
Z_LIB=/home/user/z-lib-patched Z_SKIP=FALSE Z_TAG=patched-off R --no-init-file -q -f /home/user/wt-z/orchestration/opal-engine-study/z-zero-cell-osa-sim/scripts/02-compare.R > z-cache/02-off.log 2>&1
Z_LIB=/home/user/z-lib-patched Z_SKIP=TRUE Z_TAG=patched-on R --no-init-file -q -f /home/user/wt-z/orchestration/opal-engine-study/z-zero-cell-osa-sim/scripts/02-compare.R > z-cache/02-on.log 2>&1
R --no-init-file -q -f /home/user/wt-z/orchestration/opal-engine-study/z-zero-cell-osa-sim/scripts/05-build-cost.R > z-cache/05.log 2>&1
