# Notes: `claude/sandbox-17-io-yft` (sandbox #17, PR 2)

* Base: `origin/main` `644497b`. `origin/main` was merged in after PR 1
  (#23) landed. The `.gitignore` conflict, a blank line, was resolved to
  main's version. The inline v6 checks were replaced with
  `check_opal_contract()`. 00 and 04 were re-run (pass, and
  `opal-export/` was restored); 05's stored fit was checked directly.
* Environment: `install-r-opal.sh` with `OPAL_REF=02a0ad2…`, giving R 4.6.2
  and opal 0.2.0. Runs used `OPAL_SHA=02a0ad2ffcbdee4dafcd811474ed40319cb2b430`
  so the caches record the SHA; an `R CMD INSTALL` from a clone records no
  `RemoteSha`.
* Run order: 00, 01, 02, 03, 05, 04 (04 last, because it checks against
  03). Total ~25 min on 4 cores.
* Results: see `pr-draft.md`. Every fit is on the same optimum (≤ 7.6e-10
  relative). C/C2's 7.6e-10 comes from R 4.6.2's `optim()` path in
  `ss3_seed_par_sel()`, which shifts the fixed seeded selectivity
  parameters by ≤ 8.8e-7; with opal's stored (old) parameters, the
  objective is the old one. Reported `lp_lf` is -1.3% (opal#155).
* 04: the export was compared with opal's `io_yft_*` data, then
  `git restore case-studies/io-yft/opal-export`.
* Script 01's local `opal_model()` patch (`ss3_patch_opal_external_laa()`)
  still applies to 0.2.0; the `laa_*` fits reproduce.
* Open:
  * `simulations/timing/01-om-inputs.r` reads
    `opal-export/inst/extdata/io_yft_c2_fit.rds`, which is still v5. That
    file is out of scope here; the simulation needs either the refreshed
    export or opal's own data.
