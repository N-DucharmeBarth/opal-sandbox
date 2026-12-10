# D1 `5-opal-0.2.0`: pre-PR review

Reviewer session_01DnfY2JoQ9z9qSRViSa7Ub7. Branch `5-opal-0.2.0` (fork
N-DucharmeBarth/opal-documentation) at `9567213`, base upstream `main`
`3f9bca5`; diff `3f9bca5...9567213` (6 files). opal checked at `v0.2.0`
(`02a0ad2`). Report only; nothing pushed to the fork.

Line numbers refer to `assets/opakapaka.qmd` at `9567213` unless stated.

**Summary: 0 blocking, 2 should-fix, 6 nits.** The migration is sound: the
cache loads and the page renders under 0.2.0. The FE fit reproduces
bit-for-bit from the page's code. The WP edits are compatibility-only, the MCMC
file is byte-identical, the lock is coherent, and the RE-start explanation is
correct and honestly presented.

## Blocking

None.

## Should-fix

### S1. The convergence text counts estimability as one of `opal_fit()`'s checks (verified)

`assets/opakapaka.qmd:610-614` says `opal_fit()`'s checks passed, "(optimiser
convergence, maximum gradient below 0.001, positive-definite Hessian,
parameters inside their bounds, all parameters estimable, and valid population
dynamics)". In opal 0.2.0, `opal_check()` (`R/opal-lifecycle.R:641-643`) sets
`passes` from convergence, max gradient, PD Hessian, `inside_bounds`,
`valid_population` and `metrics$biology$passes` (the `opal_diagnose()`
biological checks). Estimability is computed and stored in
`fit$fit$estimability`, but it is **not** part of `passes`, and the biological
checks, which are part of it, are not mentioned. The PR draft's Verification
section has the same framing.

* Failure scenario: a reader assumes a passing `opal_fit()` check implies
  estimability. A future fit with a non-estimable parameter would still show
  "checks passed TRUE".
* The statement itself is true for these fits: both stored fits have
  `estimability$status == "estimable"` (127/127 FE, 9/9 RE) and
  `biology$passes == TRUE`. Only the attribution is wrong.
* Fix: "...positive-definite Hessian, parameters inside their bounds, finite
  non-negative numbers at age and the biological checks of
  `opal_diagnose()`); the estimability check that `opal_fit()` also runs
  (`fit$fit$estimability`) found all parameters estimable, and
  `sdreport()`...". Optionally add an "All parameters estimable" row read from
  `fit$fit$estimability$status`.

### S2. A cache miss can save an RE fit that fails its checks, with the warnings hidden (verified by reading; plausible in practice)

`:513` `#| warning: false` and `:527-532`: after up to three refinement
passes the chunk goes on to `sdreport()` and `cache-save` whether or not
`fit_re$validation$fit$passes` is TRUE. The quickstart this loop copies ends
with `stopifnot(isTRUE(fit$validation$fit$passes))`. `warning: false`
also hides `opal_fit()`'s "checks failed" warning and the
`NA/NaN function evaluation` warnings from `nlminb()`. Both appear when this
model is fitted; I reproduced the `nlminb` one.

* Failure scenario: a later refit (new opal or RTMB, another platform) where
  the checks still fail after three passes. The cache is written, the page
  renders with "opal_fit() checks passed FALSE" in a table, and the render log
  shows nothing.
* Fix: add `stopifnot(isTRUE(fit_re$validation$fit$passes))` after the loop
  (and the same for `fit_fe`). Either drop `warning: false` or keep it with a
  comment saying which warnings it hides. It only affects cache-miss runs: on a
  cache hit the chunk does not execute.

## Nits

* **N1** `:61`: "the versions recorded with the cache are printed in
  [Cache resolution](#cache-resolution)". The version table (`tbl-versions`,
  `:593`) is under "Assemble and save the cache" (`:539`), two sections later.
  Point the link there, or move the table into "Cache resolution".
* **N2** `:593`: `tbl-versions` has no `tbl-cap`, so it renders as a bare
  "Table 1" (verified in the CI and local render). This matches the existing
  `tbl-convergence`, which now becomes a bare "Table 2". Add captions to both,
  or drop the `tbl-` prefix.
* **N3** PR draft, Changes: "bounds from `get_bounds()`, the same values the
  page set by hand". This is true for the FE model. The RE model now also
  bounds `log_sigma_r` to [log 0.1, log 2], which the old page did not. The page
  (`:475`) says so; the PR draft should too ("plus a bound on `log_sigma_r` in
  the RE model").
* **N4** RE start (focus d). The explanation at `:478-484` is **correct and
  presented honestly**; I reproduced it with opal 0.2.0 and RTMB 2.0 on R 4.6.2:
  * `opal_fit()` on the RE `opal_obj` from the page's original start stops
    with "`obj` does not reproduce `opt$objective` at `opt$par`".
  * Plain `MakeADFun()` plus `nlminb()` (3 passes, last with
    `rel.tol = 1e-10`) from the original start reaches objective 1868.41,
    max |par difference| 5.2e-6 against the cached RE fit. It is the same
    optimum.
  * A fresh object gives `fn(start)` = 67371.29, then `fn(opt)` = NaN and a
    non-finite gradient; evaluated at `opt` first, `fn(opt)` = 1868.41.
  * Mechanism, from the code: `opal_attach_fit()` builds `opal_rtmb(x, fresh = TRUE)`,
    whose `.opal_obj_make_runtime()` (`R/opal-object.R:426`) first evaluates
    `fn(object$par)` at the start when no fit is stored. The inner Newton then
    starts from those random effects at the optimum.
  * This is an opal robustness issue (re-evaluating a Laplace fit depends on
    the runtime's evaluation history). Suggest the orchestrator draft an opal
    issue (`orchestration/<job>/issue-draft-*.md`) with the reproduction
    above. It is not needed for this PR.
* **N5** Article links: all four targets exist on the live pkgdown site
  (`gh-pages`, `articles/{opakapaka-fit-review,quickstart,projections,assessment-tools}.html`,
  titles checked). That site is built from opal `dev` (last deploy
  `34e7515`), not `v0.2.0`, so the articles may drift from the 0.2.0 API the
  page describes. Optional: say "package articles (development version)".
* **N6** Housekeeping, not in the diff:
  * The fork branch `tmp-5-render` still exists (confirmed via the branches
    API); the user must delete it.
  * The WP's unseeded `sample()` in the PPC panel (`opal-sc22-wp.qmd:2047`) is
    pre-existing, and leaving it as is follows the plan.
  * renv prints "The project is out-of-sync" in both the before and after
    renders; this is pre-existing.

## Checked and clean

* **Diff scope**: 6 files. The existing caches (`assets/cached/opakapaka/`),
  `opal-sc22-pres.qmd`, `_quarto.yml`, `index.qmd` and `deploy-connect.yml`
  are unchanged. CRLF line endings are kept.
* **(a) WP invariance**: the WP diff has two comment edits and one path
  change, all in non-shown code (`opal-sc22-wp.qmd:98`, `:469-472`).
  * The `readRDS(file.path(paka_cache_dir, "opaka_mcmc_fit.rds"))` is inside
    the cache-miss `else` (`:213` onward), so on a cache hit it is never read.
  * `paka_cache_dir` resolves to the repository's `assets/cached/opakapaka/`
    (`:194-198`).
  * `md5(assets/cached/opakapaka/opaka_mcmc_fit.rds)` =
    `md5(opal v0.2.0 inst/extdata/opaka_mcmc_fit.rds)` =
    `md5(opal 5f4e10f inst/extdata/...)` = `a43643446f307c0866b3b701331c8ce0`.
  * The CI comparison (run 48444465782, job 148810755020, artifact
    `comparison` read) shows:
    * WP HTML text and presentation text identical;
    * 29/30 and 31/32 embedded images identical (positions 10 and 19);
    * the PDF text diff is confined to one panel's y-axis ticks and label
      placement.
  * The only `set.seed()` before WP line 2047 is at `:408`, inside the
    cache-miss branch, so the unseeded `sample(unique(sim), 50)` differs on
    every render. The "render-to-render randomness" explanation is right.
* **(b) renv.lock**:
  * The RTMB, TMB, Matrix and RTMBdist records equal opal 0.2.0's lock
    except `Repository` (`CRAN`, as in the rest of the site lock).
  * Scripted check: every `Depends`/`Imports`/`LinkingTo` version constraint
    of every package in the new lock is satisfied by the locked versions and
    by R 4.5.2. Examples: RTMB needs Rcpp >= 1.0.9 and TMB >= 1.9.7; TMB needs
    Matrix >= 1.0-12; RTMBdist needs RTMB >= 2.0 plus circular, sn, statmod
    and movMF; Matrix needs R >= 4.4. No dependency is missing.
  * The opal record matches 0.2.0's DESCRIPTION. `RemoteRef v0.2.0` and
    `RemoteSha 02a0ad2ffcbdee4dafcd811474ed40319cb2b430` point to the same
    commit (`git rev-parse v0.2.0`).
  * In CI, setup-renv installed `n-ducharmebarth-noaa/opal@02a0ad2f`, RTMB
    2.0, TMB 1.9.25, RTMBdist 1.2.1 and Matrix 1.7-6 on R 4.5.2. The
    "Versions" step confirms them, with RemoteSha `02a0ad2...`.
  * The claim that the before render installed RTMB 2.0 although `main`
    locks 1.9 is confirmed in the before log: "RTMB [* -> 1.9]" then
    "✔ RTMB 2.0".
* **(c) Claims vs code** (opal v0.2.0 source), all correct unless listed above:
  * `opal_obj(data, parameters, map, random =, metadata =)`;
    `opal_fit(n_passes, newton_steps, control)`; `opal_rtmb(fresh = TRUE)`;
    `opal_report()`; `opal_save(overwrite =)`; `opal_read()`, which checks
    the payload checksum and stops on contract incompatibility with
    `strict = TRUE` and does not rebuild.
  * `get_bounds()` values match the page's text: log_B0 [log 1, 22],
    log q [log 0.001, log 10], rdevs [-5, 5], par_sel [-7, 7], log_sigma_r
    [log 0.1, log 2].
  * Passes chain from the previous end (`.opal_optimise_passes`).
  * Newton polish: bounded, never raises the objective, ignored with a warning
    for RE models.
  * `control` is not in the object's identity, so the refinement continues
    from the stored optimum, as the code comment says.
  * The quickstart wording and refinement loop correspond.
  * The article descriptions match the vignettes' content: fit review with
    `opal_multistart()` and save/read; quickstart and projections with
    `opaka_quickstart_inputs()`, MCMC and constant catch; assessment-tools
    with OSA residuals, posterior, profiles and reference points.
  * `cpue_creep` is optional in 0.2.0 (`likelihoods.R:60`, NULL means 0);
    adding it fixed at 0 is harmless and matches `opaka_quickstart_inputs()`.
  * Numbers checked against the cached objects: FE max gradient 8.83e-9,
    objective 1832.412, 127 parameters, Newton polish 1 step. RE max gradient
    2.17e-4, objective 1868.41, 9 fixed + 119 random, sigma_R 0.458.
  * Both `sdreport`s were taken at the stored optimum (`par.fixed` equal),
    with PD Hessians. Runtimes are 3.1 s and 3.09 min. `paka$report` equals
    `opal_report(fe)`.
  * SSB versus the 0.0.3 bundle differs by at most 2.51% (FE) and 2.73% (RE);
    sigma_R went from 0.448 to 0.458. The PR draft's "~2.7%" and the notes
    are right.
* **Reproducibility**:
  * The page's set-up chunks (purled), run under opal 0.2.0 and R 4.6.2, then
    `opal_fit(opal_obj(data_lf, parameters, map_lf), n_passes = 3L,
    newton_steps = 5L)` give objective 1832.412 with max |par difference| 0
    against the cached FE fit.
  * The cached RE fit's start equals `fe$fit$parameters`.
  * `opal_rtmb(re, fresh = TRUE)` rebuilds and reproduces 1868.41, so the
    stored RE fit is re-usable even though fitting from the original start
    is fragile.
* **Render**:
  * Local `quarto render assets/opakapaka.qmd --to html` (copy; `tidyverse`
    swapped for its core packages, which are not installable here) succeeds
    with "Cache hit -> cached/opakapaka-0.2.0", both tables populated and no
    warnings.
  * CI after-render: 45/45 chunks, cache hit, versions table "0.2.0 (02a0ad2)
    / R 4.6.2" (cache) versus "R 4.5.2" (render), convergence table as above.
  * The `#cache-resolution` anchor exists.
* **(e) tmp render evidence**: run 48444465782 (`tmp-render.yml` on
  `tmp-5-render` @ `77e3888`) concluded success.
  * The after job checked out `5-opal-0.2.0` = `9567213` (log line 114); the
    head commit was pushed 10 s before the run started.
  * The before job checked out `3f9bca5`. The compare job ran as described.
  * The workflow copies `deploy-connect.yml`'s set-up (R 4.5.2,
    `use-public-rspm`, setup-renv, Quarto 1.8.27, TinyTeX) and has no deploy
    step.

---
_Written by Claude Code (reviewer), 2026-12-10._
