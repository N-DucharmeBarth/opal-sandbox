# D1 `5-opal-0.2.0`: notes (worker session_01DnfY2KY1UVtvsNNQirrWfw)

* Fork: N-DucharmeBarth/opal-documentation, branch `5-opal-0.2.0`.
* Base: upstream `main` = `3f9bca54015603db87644e37e52e24b0b35e75e1`.
* Head: `fc95d22b6b7f33427541f335f8dc5bd5c03ff33a` (two commits: `9567213`
  migration, `fc95d22` pre-PR review fixes).
* PR into N-DucharmeBarth-NOAA/opal-documentation `main`; text in
  `pr-draft.md` (title on line 1). Does not close #5 (D2 does).

## Files

| File | Change |
| --- | --- |
| `renv.lock` | opal 0.0.3 (`dev` @ `5f4e10f`) -> 0.2.0 (`RemoteRef v0.2.0`, `RemoteSha 02a0ad2f...`, Imports/Suggests from 0.2.0's DESCRIPTION); RTMB 1.9 -> 2.0, TMB 1.9.21 -> 1.9.25, RTMBdist 1.0.4 -> 1.2.1, Matrix 1.7-1 -> 1.7-6 (records copied from opal 0.2.0's lock, `Repository` kept as `CRAN` like the rest of the site lock). Their requirements (MASS, Rcpp, RcppEigen, lattice, circular, sn, statmod, movMF) were already in the lock at sufficient versions: nothing else changes. CRLF line endings kept. R 4.5.2. |
| `assets/opakapaka.qmd` | 0.2.0 API (below), version note and table, new convergence text, next-steps links. |
| `assets/cached/opakapaka-0.2.0/` | new: `paka.rds` (2.2 MB: sdreports, reports, 500 simulated CPUE draws, runtimes, session record), `opal_fe_fit.rds`, `opal_re_fit.rds` (`opal_save()`, ~45 kB each). |
| `assets/opal-sc22-wp.qmd` | cache-miss branch reads `opaka_mcmc_fit.rds` from `paka_cache_dir` (the repository's `assets/cached/opakapaka/`) instead of `system.file(..., package = "opal")`; md5 `a4364344...` is the same for the repository copy, opal 0.0.3 (`5f4e10f`) and opal 0.2.0. "pinned to commit 5f4e10fe" comment reworded. Both are in code not shown (`include: false`/`echo: false`) and only the cache-miss branch reads the file. CRLF kept. |

Not changed: `deploy-connect.yml`, the SC22 presentation (shows code only as
text and cached ggplot objects), all existing caches, `_quarto.yml`,
`index.qmd`.

## opakapaka.qmd migration

* `cpue_creep` (opal >= 0.1, 0 and fixed) added to parameters and map, as in
  `opaka_quickstart_inputs()`. Rest of the data/parameter set-up unchanged.
* Fits: `opal_obj()` + `opal_fit()`. Default bounds (`get_bounds()`) equal
  the page's hand-written ones (log_sigma_r gets [log 0.1, log 2] in the RE
  model). FE: 3 passes + `newton_steps = 5L`. RE: starts from
  `fit_fe$fit$parameters`, 2 passes, then up to 3 refinement passes with
  `rel.tol = 1e-10` until checks pass (one was needed).
* Why the RE start changed: with the page's original start, `opal_fit()`
  stops with "`obj` does not reproduce `opt$objective` at `opt$par`". The
  optimiser reaches 1868.41, but `opal_attach_fit()` re-evaluates on a fresh
  runtime that has already been evaluated at the start (objective 67,371),
  whose inner Newton then starts from wild random effects and gets
  non-finite gradients (NaN) at the optimum. Same with plain
  `MakeADFun()`: `fn(start)` then `fn(opt)` gives NaN; `fn(opt)` first gives
  1868.41. From the FE estimates it works and the optimum is the same
  (par diff 5e-6, objective diff 2e-10 vs the original-start optimum).
  opal issue drafted: `../../issue-draft-opal-attach-fit-re.md`.
* SEs: `RTMB::sdreport(opal_rtmb(fit, fresh = TRUE), par.fixed = opt$par)`.
  Simulation from the FE runtime after `fn(opt$par)`, `set.seed(124)` as before.
* Cache hit path: `readRDS()` the bundle, `opal_read()` the two fits (no
  rebuild). Convergence table reads `fit$validation$fit` (passes,
  `metrics$max_gradient`) and `fit$fit$opt`.
* Run once in full with opal 0.2.0 (cache miss), R 4.6.2, RTMB 2.0,
  TMB 1.9.25, `OPAL_SHA=02a0ad2...` (installed from a clone, so RemoteSha is
  empty; the bundle falls back to the env var as the sandbox caches do).
  3 min 42 s. FE: checks pass, max gradient 8.83e-9, objective 1832.412,
  127 parameters. RE: checks pass, max gradient 2.17e-4, objective 1868.41,
  9 fixed + 119 random, sigma_R 0.46. PD Hessians, all estimable.
* Versus the 0.0.3 cache: SSB differs by up to 2.5% (FE) / 2.7% (RE);
  sigma_R 0.448 -> 0.46. The page says the SC22 documents keep 0.0.3 results.
* Links to the package articles (opakapaka-fit-review, quickstart,
  projections, assessment-tools) follow pkgdown's `articles/<vignette>.html`
  for vignettes that exist in v0.2.0; github.io is blocked here, so they
  were not fetched.

## Verification

* Local (R 4.6.2, opal 0.2.0, bayesplot added from mirrors): full page code
  (cache miss, above); `quarto render assets/opakapaka.qmd` (cache hit; no R
  warnings in the output; the version table and cross-reference
  `#cache-resolution` resolve); `quarto render assets/opal-sc22-wp.qmd --to html`
  succeeds under 0.2.0 (in a copy without the renv `.Rprofile`).
* The WP's live BET decomposition (`bet_switch_objective_components()`,
  rebuilds `opal_model` from the installed opal and stops if the all-on
  objective differs from the cached one by > 1e-5) passes under 0.2.0 for
  both BET fits.
* `grep` for `0.0.3`/`5f4e10f`: only the intended mentions (opakapaka note,
  the WP comments).
* tmp render: fork branch `tmp-5-render` (`77e3888`, upstream `main` + a
  render-only copy of `deploy-connect.yml`'s set-up, matrix `before` =
  `3f9bca5`, `after` = `5-opal-0.2.0`, plus a compare job), run
  **48444465782**, all jobs success (render after 148804366482, before
  148804366759, compare 148810755020).
  * after: R 4.5.2, opal 0.2.0 (RemoteSha 02a0ad2...), RTMB 2.0, TMB 1.9.25,
    RTMBdist 1.2.1, Matrix 1.7-6. Opakapaka: cache hit, version table
    (cache R 4.6.2 / render R 4.5.2), convergence table as above, no warnings.
  * before: opal 0.0.3 (5f4e10f), TMB 1.9.21, RTMBdist 1.0.4, Matrix 1.7-1,
    but **RTMB 2.0** although `main` locks 1.9 (setup-renv installed 2.0),
    so the live site already uses RTMB 2.0.
  * Compare: WP HTML text identical; presentation text identical; WP 29/30
    and presentation 31/32 embedded images byte-identical. The differing
    image is the CPUE trajectory panel of the 'opakapaka PPC figure
    (`sample(unique(sim), nsims)` at WP line 2047, before any executed
    `set.seed()`; the WP writes it to `cached/pres/paka-cpue-ppc.rds`, which
    the presentation shows). WP PDF text differs only in that panel's axis
    ticks. Inferred to be render-to-render randomness from the code (not
    confirmed by a second render of the same ref).
* `tmp-5-render` NOT deleted: `git push --delete` is cut off by the session's
  git proxy ("remote end hung up") and `gh api -X DELETE .../git/refs/...`
  is refused (403). The user must delete it (command in the report).

## Decisions

* RE model starts from the FE estimates (see above); documented on the page.
* Kept the plain-R bundle for sdreports and simulations alongside the saved
  `opal_obj` fits (an `opal_obj` holds neither).
* The page links the SC22 page (`sc22.qmd`), which embeds the WP.
* The WP's unseeded PPC panel left as is (plan: no WP text/figure changes);
  flagged for the user.

## Pre-PR review fixes (`fc95d22`, review on `claude/opal-doc-5-review`)

* S1: convergence text now lists what `opal_fit()`'s checks are
  (`opal_check()`: convergence, max gradient, PD Hessian, bounds,
  `valid_population` = finite non-negative numbers at age, `opal_diagnose()`
  biology) and reports estimability (`fit$fit$estimability`) separately; new
  table row "All parameters estimable" (TRUE/TRUE). PR draft wording too.
* S2: `stopifnot(isTRUE(fit_*$validation$fit$passes))` after the FE fit and
  after the RE refinement loop; the RE chunk keeps `warning: false` with a
  comment naming the hidden warnings. Cache-miss only; the cached fits pass
  both, so no refit (cache unchanged).
* N1: version-note link now targets "Assemble and save the cache", where the
  version table is. N2: `tbl-cap` for both tables ("Table 1: Versions...",
  "Table 2: Convergence..."). N3: PR draft mentions the RE `log_sigma_r`
  bound. N4: issue draft written. N5, N6: no change (orchestrator's call).
* Verified: local `quarto render assets/opakapaka.qmd` (opal 0.2.0, R 4.6.2):
  cache hit, both captions, estimability row TRUE/TRUE, link anchor exists,
  no warnings in the output.
