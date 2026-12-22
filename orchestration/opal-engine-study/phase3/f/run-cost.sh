#!/bin/bash
# usage: run-cost.sh <lib> <model> <label> [opt=val ...]; one R job at a time
. /tmp/env.sh
cd /home/user/opal-sandbox/orchestration/opal-engine-study/phase3/f
Rscript --no-init-file cost.R "$@" > output/log-$3.txt 2>&1
tail -n 40 output/log-$3.txt | grep -E "objective_joint|tape_joint|grad_joint|laplace_gr|inner_hess_steady|tape_laplace|peak_mb|load_end|Error" 
