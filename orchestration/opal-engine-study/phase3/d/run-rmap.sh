#!/bin/bash
# Worker D: the deviation-map option (rdev = matrix) with the recommended combination: identity map (exact
# against rdev = step) and a year-4 map (one deviation per 4 steps), io-yft deterministic (Laplace sparsity over
# rdev_z) and the state-space prefix. Cells go to output/cells-rmap/.
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
D=/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/d
REC="catch=pope_cap_scalar lik=lean dyn=ops"
mkdir -p $D/output/cells-rmap
run() { model=$1; lab=$2; shift 2; env "$@" Rscript --no-init-file $D/cell.R /home/user/lib-proto $model $lab $CELLOPTS > $D/output/logs/$model-$lab.log 2>&1 || echo "FAILED $lab"; mv $D/output/cells/$model-$lab.rds $D/output/cells-rmap/ 2>/dev/null; }
CELLOPTS="state=deterministic $REC";              run ioyft rmap-det-step     D_SPARSE=1
CELLOPTS="state=deterministic $REC rdev=matrix";  run ioyft rmap-det-identity D_SPARSE=1 D_RDEV_MAP=identity
CELLOPTS="state=deterministic $REC rdev=matrix";  run ioyft rmap-det-year4    D_SPARSE=1 D_RDEV_MAP=year4
CELLOPTS="state=random $REC";                     run trunc64 rmap-ran-step     D_SPARSE=1
CELLOPTS="state=random $REC rdev=matrix";         run trunc64 rmap-ran-year4    D_SPARSE=1 D_RDEV_MAP=year4
echo "rmap done"
