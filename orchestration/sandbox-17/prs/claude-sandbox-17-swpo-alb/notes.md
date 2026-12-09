# Worker notes: sandbox #17 PR 6 (`claude/sandbox-17-swpo-alb`, swpo-alb)

Base: `origin/claude/sandbox-17-env` (PR #23, not on `main` at the final push).

## Environment

* `install-r-opal.sh` with `OPAL_REF=02a0ad2`: the first run failed on
  `openssl` (parallel make: `cannot find aes.o`). `MAKEFLAGS= R CMD INSTALL
  openssl` from `/root/r-setup/src/pkgs`, then re-running the script
  (it skips installed packages) completed. Worth a note in the script if it
  recurs.
* opal's `DESCRIPTION` has no `RemoteSha` in this install: `OPAL_SHA` was set
  to the full SHA, and the caches record it.

## Decisions

* `SWPO_ALB_REFIT` triggers MFCL only in script 01; 03-09 were run with it,
  01 never. No new switch.
* Only O1 and O1-mid are `opal_fit()` objects; the rest are bare
  `MakeADFun` + bounded `nlminb` (`fit_model()`). `opal_check()` is
  reported for O1/O1-mid only.
* Multistart: `fit_multistart()` (default start + 24 `opal_jitter()` draws,
  uniform 0.1, seed 17, from an `opal_obj` with the same data/start/map;
  `par` vectors checked identical), applied to every fit that estimates
  opal's selectivity except the `-fix` refits. First tried with 8 starts;
  O3 and O4 reached new minima from 1-2 starts, so it was raised to 24.
* Kept the lowest objective, as instructed, although it changes the case
  study's headline (O4-fix no longer near MFCL). Vignette and README
  rewritten; hard-coded numbers replaced by inline values.

## Runs (this container)

* 03: 1 min; 04: 7 min; 05: 17 min; 06: 0.5 min; 07: 7 min; 08: 9 min;
  09: 12 min (25 starts per multistart fit).

## Open questions for the orchestrator / user

1. O4-fix's stock is now 487 kt (0.64) against MFCL's 860 (0.75); the old
   886 kt point is a local minimum 24.7 higher. Accept the lower minimum as
   the case study's result (done here), or keep the old point as an
   explicitly fixed start?
2. O2-split, O3, O3-SD2 and O3-all reach their best from 1 of 25 starts;
   more starts could go lower. Not pursued.
