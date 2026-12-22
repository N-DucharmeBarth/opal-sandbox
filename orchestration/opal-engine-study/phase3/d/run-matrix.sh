#!/bin/bash
# Worker D: the compatibility matrix. One line per cell: env model label options...
# Usage: bash run-matrix.sh <set> <parallel>; sets: ioyft-det, prefix-rand, wcpo-det
set -u
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
D=/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/d
LIB=/home/user/lib-proto
set_name=$1; P=${2:-2}
gen() {
  model=$1; state=$2; sparse=$3; lfs=$4
  for catch in pope pope_cap_scalar; do for lf in $lfs; do for lik in plain lean; do for ss in 0 1; do for dyn in walk lean ops; do
    lab="${state:0:3}-c${catch#pope_cap_}-lf$lf-$lik-s$ss-$dyn"
    echo "D_LF=$lf D_SELSTEP=$ss D_SPARSE=$sparse $model $lab state=$state catch=$catch lik=$lik dyn=$dyn"
  done; done; done; done; done
}
case $set_name in
  ioyft-det) gen ioyft deterministic 0 "1 3" ;;
  prefix-rand) gen trunc64 random 1 "1 3" ;;
  prefix-det) gen trunc64 deterministic 1 "1 3" ;;
  wcpo-det) gen wcpo deterministic 0 "1" ;;
esac > $D/output/cells-$set_name.txt
cat $D/output/cells-$set_name.txt | xargs -P $P -I{} bash -c '
  line="{}"; envs=$(echo $line | cut -d" " -f1-3); rest=$(echo $line | cut -d" " -f4-); model=$(echo $rest | cut -d" " -f1); lab=$(echo $rest | cut -d" " -f2)
  [ -f '$D'/output/cells/$model-$lab.rds ] && exit 0
  env $envs Rscript --no-init-file '$D'/cell.R '$LIB' $rest > '$D'/output/logs/$model-$lab.log 2>&1 || echo "FAILED $model $lab"'
echo "set $set_name done"
