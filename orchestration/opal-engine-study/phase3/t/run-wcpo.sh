#!/bin/bash
# lane B: WCPO bigeye, one job at a time (Laplace rows: per-year deviation map)
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
T=/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/t; D=/home/user/lib-dev; P=/home/user/lib-proto
run() { lab=$1; shift; Rscript --no-init-file $T/fit.R "$@" > $T/logs/$lab.log 2>&1; }
run wcpo-pen-dev        $D wcpo pen default dev wcpo-pen-dev
run wcpo-pen-rec        $P wcpo pen default rec wcpo-pen-rec
run wcpo-lap-fast-rec   $P wcpo lap fast rec wcpo-lap-fast-rec rdev=year4 cap_min=40
run wcpo-lap-fast-dev   $P wcpo lap fast dev wcpo-lap-fast-dev rdev=year4 cap_min=40
run wcpo-lap-def-rec    $P wcpo lap default rec wcpo-lap-def-rec rdev=year4 cap_min=40
run wcpo-lap-def-dev    $P wcpo lap default dev wcpo-lap-def-dev rdev=year4 cap_min=90
echo lane B done > $T/logs/laneB.done
