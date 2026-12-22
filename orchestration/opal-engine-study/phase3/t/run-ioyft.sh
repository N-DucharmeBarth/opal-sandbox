#!/bin/bash
# lane A: io-yft, one job at a time
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
T=/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/t; D=/home/user/lib-dev; P=/home/user/lib-proto
run() { lab=$1; shift; [ -f $T/output/fit-$lab.rds ] && grep -q . /dev/null; Rscript --no-init-file $T/fit.R "$@" > $T/logs/$lab.log 2>&1; }
run ioyft-lap-fast-rec   $P ioyft lap fast rec ioyft-lap-fast-rec
run ioyft-lap-fast-dev   $D ioyft lap fast dev ioyft-lap-fast-dev
run ioyft-lap-def-rec    $P ioyft lap default rec ioyft-lap-def-rec
run ioyft-pen-dev        $D ioyft pen default dev ioyft-pen-dev
run ioyft-pen-rec        $P ioyft pen default rec ioyft-pen-rec
run ioyft-step-fast-walk $P ioyft lap fast walk ioyft-step-fast-walk selstep=1
run ioyft-step-fast-rec  $P ioyft lap fast rec ioyft-step-fast-rec selstep=1
run ioyft-lap-def-dev    $D ioyft lap default dev ioyft-lap-def-dev cap_min=100
echo lane A done > $T/logs/laneA.done
