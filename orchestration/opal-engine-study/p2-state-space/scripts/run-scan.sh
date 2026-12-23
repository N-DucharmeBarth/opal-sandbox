#!/bin/bash
# one run at a time; nice 10; per-run cap 40 min
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
cd /home/user/opal-sandbox/orchestration/opal-engine-study/p2-state-space/scripts
run() { f=$1; T=$2; F=$3; c=$4; n=$5; lab=$(printf "%s-T%04d-F%d-c%d" $f $T $F $c)
  echo "$(date +%T) start $lab"; timeout 2400 nice -n 10 Rscript --no-init-file 01-measure.R $f $T $F $c $n > ../logs/$lab.log 2>&1; echo "$(date +%T) end $lab rc=$?"; }
for T in 256 500 1000 2000 4000; do run ss $T 1 1 3; done
for T in 256 500 1000 2000; do run cur $T 1 1 3; done
for T in 256 500 1000 2000; do run cur $T 0 1 3; run ss $T 0 1 3; done
for T in 256 500; do run ss $T 1 0 2; run cur $T 1 0 2; done
run ss 4000 0 1 3; run cur 4000 1 1 2
