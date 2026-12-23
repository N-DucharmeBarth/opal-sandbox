#!/bin/bash
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
cd /home/user/opal-sandbox/orchestration/opal-engine-study/p2-state-space/scripts
run() { f=$1; T=$2; F=$3; c=$4; n=$5; lab=$(printf "%s-T%04d-F%d-c%d" $f $T $F $c)
  echo "$(date +%T) start $lab"; timeout 2400 nice -n 10 Rscript --no-init-file 01-measure.R $f $T $F $c $n > ../logs/$lab.log 2>&1; echo "$(date +%T) end $lab rc=$?"; }
fit() { lab=$(printf "fit-%s-T%04d" $1 $2); echo "$(date +%T) start $lab"; timeout 3300 nice -n 10 Rscript --no-init-file 03-fit.R $1 $2 45 > ../logs/$lab.log 2>&1; echo "$(date +%T) end $lab rc=$?"; }
for T in 1000 2000 4000; do run ss $T 1 0 3; done
fit ss 256; fit ss 1000
run ss 256 0 0 3; run ss 500 0 0 3; run ss 1000 0 0 3
run cur 256 0 1 3; run cur 500 0 1 3; run cur 1000 0 1 3
fit cur 256
