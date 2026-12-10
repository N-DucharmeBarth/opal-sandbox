#!/usr/bin/env bash
# Runs every timing case one at a time, each in a fresh R process.
# Usage: bash run-timings.sh [part ...]   (appends to results.csv next to this script)
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
out="$here/results.csv"
export OMP_NUM_THREADS=1
parts="${*:-M K P3}"
run() { Rscript --no-init-file "$here/timing-one.R" "$out" "$@" > /dev/null; echo "$(date +%T) done: $*"; }
for part in $parts; do case $part in
M)
  for P in 4 8; do for mv in none scalar atomic dense dense_scalar age_scalar age_atomic; do
    run part=M name=tuna P=$P move=$mv
  done; done ;;
K)  # parts K and P2: fractions x method x product
  for nm in shark tuna; do
    for kp in scalar atomic; do run part=K name=$nm P=2 frac_mode=fixed1 frac_method=exact kprod=$kp; done
    for fm in fixed4 fixed12 jitter; do for mt in exact grid interp; do for kp in scalar atomic; do
      run part=K name=$nm P=2 frac_mode=$fm frac_method=$mt kprod=$kp
    done; done; done
  done ;;
P3)
  for nm in shark tuna; do
    for n in 1 4 12; do run part=P3 name=$nm P=2 catch=pope npulse=$n comp_type=catchwt kprod=atomic; done
    for k in 2 3 4 6; do run part=P3 name=$nm P=2 catch=baranov newton_k=$k comp_type=catchwt kprod=atomic; done
    run part=P3 name=$nm P=2 catch=baranov newton_k=3 comp_type=catchwt kprod=scalar
    run part=P3 name=$nm P=2 catch=pope npulse=4 comp_type=snapshot kprod=atomic
    run part=P3 name=$nm P=2 catch=baranov newton_k=3 comp_type=snapshot kprod=atomic
  done ;;
esac; done
# Part U (sdreport): bash run-timings.sh U
if [[ " $parts " == *" U "* ]]; then
  outU="$here/results-sdreport.csv"; wd="${TMPDIR:-/tmp}/sdreport-work"; mkdir -p "$wd"
  for P in 1 2 4 8; do
    for st in prep a b c d draws; do
      if [ "$st" = d ]; then lim=600; else lim=7200; fi
      if timeout $lim Rscript --no-init-file "$here/timing-sdreport.R" "$outU" $P $st "$wd" > /dev/null; then
        echo "$(date +%T) done: U P=$P $st"
      else
        echo "\"U\",$P,\"$st\",NA,NA,NA,NA,NA,NA,NA,NA,NA,NA,\"stopped after ${lim} s or failed\"" >> "$outU"
        echo "$(date +%T) stopped: U P=$P $st"
      fi
    done
  done
fi
