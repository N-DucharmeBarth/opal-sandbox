#!/bin/bash
# All simulations, one worker of three: run-all.sh <0|1|2>. Finished replicates are skipped.
w=$1; r() { Rscript --no-init-file run-sim.R $1 1 $2 $w 3 $3; }
[ -f $OUTM/mcmc-$w.csv ] || Rscript --no-init-file mcmc.R 1 12 $w 3 0.25,4
r opaka 60 lam0.25_model,lam0.5_model,lam2_model,lam4_model,lam0.25_sigma,lam0.5_sigma,lam2_sigma,lam4_sigma
r opaka 200 id,id_t,pairs,pairs_t,leg,leg_t,leg_sig,leg_sig_t
r opaka 400 tied,tied_t,tied_ind,tied_ind_t
r io_yft 30 year_ind
r io_yft 90 year,year_leg
for c in id tied tied20 pairs leg; do OUT=$OUTM/tune Rscript --no-init-file tune.R $c 1 100 $w 3; done
f=$((w * 10 + 1)); OUT=${OUTB:-/tmp} Rscript --no-init-file bounds.R $f $((f + 9))
# Then: summarise.R, summarise-mcmc.R, summarise-tune.R, summarise-bounds.R. The tables of the report are rows of their output.
