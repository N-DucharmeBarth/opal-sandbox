#!/bin/bash
# runcost.sh <model> <label> <env or none> <options...>   (one cost row; alone on the machine)
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
m=$1; lab=$2; e=$3; shift 3
cd /home/user/opal-sandbox/orchestration/opal-engine-study/phase3/c
[ "$e" = none ] && e=K_X=0
env $(echo $e | sed 's/;/ /g') Rscript --no-init-file cost.R ${OPAL_LIB:-/home/user/lib-proto} $m "$lab" "$@" > output/cost-$m-$lab.log 2>&1
echo "$m $lab $e $@ : exit $? load $(cut -d' ' -f1 /proc/loadavg)"
