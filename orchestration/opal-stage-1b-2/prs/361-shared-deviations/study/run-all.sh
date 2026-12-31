#!/bin/bash
# All simulations, one worker of three: run-all.sh <0|1|2>. Finished replicates are skipped.
w=$1; r() { Rscript --no-init-file run-sim.R $1 1 $2 $w 3 $3; }
r opaka 60 lam0.25_model,lam0.5_model,lam2_model,lam4_model,lam0.25_sigma,lam0.5_sigma,lam2_sigma,lam4_sigma
r opaka 200 lam0.25_model,lam0.5_model,lam2_model,lam4_model,lam0.25_sigma,lam0.5_sigma,lam2_sigma,lam4_sigma
r opaka 200 id,id_t,pairs,pairs_t,leg,leg_t,leg_sig,leg_sig_t
r opaka 600 tied,tied_t,tied_ind,tied_ind_t
r io_yft 60 year,year_ind,year_leg
