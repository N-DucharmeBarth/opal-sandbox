# sandbox #17 (2/7): io-yft refitted under opal 0.2.0 (`02a0ad2`) and R 4.6.2

## Summary

* Re-ran io-yft scripts 00-03 and 05 under R 4.6.2 and opal 0.2.0
  (`02a0ad2ffcbdee4dafcd811474ed40319cb2b430`, model contract v6). This
  refits the caches in `case-studies/io-yft/vignettes/data/`, including the
  stored workflow fit `io-yft-workflow-fit.rds`, which was v5 and is now v6.
* Each cache's `session` records R 4.6.2, opal 0.2.0 and the new field
  `opal_sha` = `02a0ad2…`. opal is installed from a git clone, so the SHA
  comes from `RemoteSha` or, failing that, the `OPAL_SHA` environment
  variable.
* Scripts 00, 04 and 05 call PR 1's `check_opal_contract()`
  (`shared/ss3-to-opal/opal-contract.R`) on what they save with
  `opal_save()`, so a saved object that is not contract v6 stops the script.
* Ran 04 and checked its export against opal's stored `io_yft_*` data at
  `02a0ad2` (below). Nothing under `opal-export/` is committed.
* Re-rendered the three vignettes (HTML + PDF). They now name the opal
  commit, and the two comparison vignettes note the #155 `lp_lf` reporting
  change. The workflow guide states the ≥ 0.1.3 requirement for reading
  the v6 fit.
* `case-studies/io-yft/README.md`: build versions and the `opal-export/`
  caveat. `.gitignore` whitelists `orchestration/` notes (the same lines as
  PR 1).

## Old vs new (objective, convergence, key quantities, elapsed)

Old values come from the committed caches: opal 0.0.4 (01) or 0.1.1 (03,
05), R 4.5.3, Xeon 2.8 GHz with 4 cores. New values: opal 0.2.0, R 4.6.2,
Xeon 2.3 GHz with 4 cores. "Max grad" and "check" are after the Newton
polish; every old fit also passed `opal_check()`, with max gradient
≤ 1.2e-9. Elapsed is the sum of the cache's timed stages: convert, build,
fit, polish and check.

| Fit | Objective old | Objective new | Rel. change | Max grad (new) | `opal_check()` | B0 (new; rel. change) | SB/SB0 final old → new | Elapsed old → new (s) |
|---|---|---|---|---|---|---|---|---|
| endgrowth (01) | 17519.176915 | 17519.176915 | 0 | 9.2e-12 | pass | 3,592,748; 0 | 0.26669 → 0.26669 | 266 → 94 |
| control (01) | 21394.534802 | 21394.534802 | 0 | 6.1e-10 | pass | 2,025,039; 0 | 0.15951 → 0.15951 | 317 → 111 |
| endgrowth_no_lf (01) | 111.472218 | 111.472218 | -2.0e-15 | 2.3e-09 | pass | 4,722,781; -2e-12 | 0.39904 → 0.39904 | 158 → 77 |
| endgrowth_free_growth (01) | 14777.421372 | 14777.421372 | -1.2e-16 | 1.3e-11 | pass | 9,391,939; 0 | 0.52808 → 0.52808 | 350 → 84 |
| endgrowth_laa_beg (01) | 14217.177625 | 14217.177625 | -1.3e-16 | 1.6e-11 | pass | 4,780,127; 0 | 0.40446 → 0.40446 | 218 → 81 |
| endgrowth_laa_mid (01) | 14208.586935 | 14208.586935 | 1.3e-16 | 8.2e-12 | pass | 4,221,770; 0 | 0.36745 → 0.36745 | 219 → 75 |
| A1 (03) | 14214.612461 | 14214.612461 | -2.6e-16 | 8.7e-12 | pass | 4,780,150; 0 | 0.40446 → 0.40446 | 159 → 95 |
| A2 (03) | 14214.612470 | 14214.612470 | 0 | 8.2e-12 | pass | 4,781,887; 0 | 0.40450 → 0.40450 | 183 → 99 |
| C (03) | 14393.324598 | 14393.324609 | 7.6e-10 | 1.3e-11 | pass | 4,095,727; -3.0e-08 | 0.307187 → 0.307187 | 171 → 106 |
| C2 (03; = 05 workflow fit) | 14406.584798 | 14406.584809 | 7.6e-10 | 1.1e-11 | pass (positive Hessian) | 4,095,647; -3.0e-08 | 0.307179 → 0.307179 | 177 → 104 (05 fit only: 103 → 83) |

F final for C2 is the largest harvest rate at age (`hrate_ysa`) in the last
time step, evaluated in the 0.2.0 model at the old and the new estimates:
0.135115 → 0.135115. The other caches store no F.

**Every change is below 1e-6 relative, and every fit is on the same
optimum.** None needed `opal_multistart()`: the IO yellowfin second optima
opal reported (AGE B0 +12%, a worse AGE-SF) belong to opal's own age-based
fits, which this case study does not refit.

* 01 and A1/A2 reproduce to rounding (≤ 3e-16).
* C and C2 rise by 1.1e-5 in the objective (7.6e-10 relative). The cause is
  the starting `par_sel` from `ss3_seed_par_sel()`, an `optim()` fit, which
  differs under R 4.6.2 by up to 8.8e-7 in the selectivity parameters that
  C/C2 hold fixed. Evaluated with opal's stored `io_yft_parameters` (the old
  seeds), the new C2 estimates give the old objective, 14406.5847983.
  Estimates differ by at most 5.9e-7.
* Reported `lp_lf` is about 1.3% lower in every fit (e.g. C2 14236.18 →
  14054.76), with the objective unchanged. This is opal#155 (0.1.3):
  reported multinomial terms now use unrounded counts. `lp_cpue` and
  `lp_rec` are unchanged.
* Elapsed is 1.6-4x shorter on a slower clock: opal#172's atomic matmul and
  RTMB 2.0. The timings remain indicative.
* The truth cache (02) has the same data. Only `files_md5` changed: its
  order follows the locale's sort, and the truth folder's README has been
  edited since.

## 04 export vs opal's stored data at `02a0ad2`

* `io_yft_map`: identical.
* `io_yft_data`: every shared field is equal (1e-8). The export adds
  seven composition-scheme fields (`lf_scheme`, `lf_scheme_edges`,
  `lf_rebin_s`, `lf_native_i`, `lf_nbins_i`, `lf_tails`, `lf_edge_tol`)
  that the converter now writes and opal's stored data lacks.
* `io_yft_parameters`: `par_sel` differs by up to 2.6e-5 (estimated
  entries) and 8.8e-7 (fixed entries), from the R 4.6.2 seeding above.
* `io_yft_reference`: equal apart from `source` and `history` (B0 and
  depletion of C2, 3e-8 and 1e-8 relative).
* The exported C2 fit is v6, reproduces 03's C2 objective and passes
  `opal_check()`.

So opal's stored `io_yft_*` data need no update from this PR.

## Verification

* Scripts 00-05 ran start to finish (~25 min); logs are kept in the
  worker session.
* After merging `main` (PR 1, #23), 00 and 04 were re-run with
  `check_opal_contract()` and pass. 05's stored fit passes the same check
  (05 was not re-run: its cache is unchanged). A v5 object is rejected with
  the helper's refit message.
* `tests/testthat/test-ss3-to-opal-io-yft.r`: 10 expectations, 0
  failures. `test-opal-contract.r`: 7 expectations, 0 failures.
* `quarto render` of the three vignettes: HTML + PDF. The workflow guide
  was re-rendered after the switch, because it shows 05's `save` chunk.

## NEWS text (for PR 7)

* io-yft: caches, the stored workflow fit (now model contract v6) and the
  three vignettes rebuilt under R 4.6.2 and opal 0.2.0 (`02a0ad2`). Every
  fit reproduces its previous optimum (objective within 7.6e-10 relative).
  Reported `lp_lf` is about 1.3% lower (opal#155). Caches record
  `opal_sha`. Scripts 00, 04 and 05 check that saved opal objects are
  contract v6.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HvoNcTQ9jWHgooDSy
