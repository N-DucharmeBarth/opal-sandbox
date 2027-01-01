#!/bin/bash
# The simulations: 200 seeds of each scenario, in parts, on three processors (about 15 minutes).
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
for first in 1 51 101 151; do for s in all last15 two sigma; do echo $s $first $((first + 49)); done; done |
  xargs -P 3 -L 1 Rscript --no-init-file 01-simulation.R
