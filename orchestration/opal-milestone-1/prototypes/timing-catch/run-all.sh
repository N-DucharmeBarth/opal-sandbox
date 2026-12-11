#!/usr/bin/env bash
# Waits for the R install, then runs P3 accuracy and every timing part in
# sequence (one R process at a time) from a frozen copy of the scripts.
set -uo pipefail
src="$(cd "$(dirname "$0")" && pwd)"; run="$1"; log="$2"
while pgrep -f install-r-opal.sh > /dev/null; do sleep 30; done
[ -z "${ONLY_U:-}" ] && rm -rf "$run"; mkdir -p "$run"; cp "$src"/*.R "$src"/*.sh "$src"/accuracy.csv "$src"/equality.csv "$run"/
cd "$run"
export OMP_NUM_THREADS=1
{ echo "$(date +%T) start; machine:"; nproc; grep -m1 "model name" /proc/cpuinfo; free -g | head -2
  if [ -z "${ONLY_U:-}" ]; then
  Rscript --no-init-file equality.R P3 > equality-P3.log 2>&1; echo "$(date +%T) equality P3 exit $?"
  Rscript --no-init-file accuracy.R P3 > accuracy-P3.log 2>&1; echo "$(date +%T) accuracy P3 exit $?"
  bash run-timings.sh M K P3 U; echo "$(date +%T) timings exit $?"
  else bash run-timings.sh U; echo "$(date +%T) U exit $?"; Rscript --no-init-file accuracy.R P3 > accuracy-P3b.log 2>&1; echo "$(date +%T) accuracy P3 exit $?"; fi; } >> "$log" 2>&1
