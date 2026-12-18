# 338 cleanup: pre-PR review (v2 template)

Branch `338-milestone-1-cleanup` (fork) at `1394dc2`, base `upstream/dev` `361e3e9`.
Reviewer: pre-PR review session, 2026-12-18. Report only; nothing pushed to the fork.

Set-up: R 4.6.2 from `install-r-opal-fast.sh`; head and dev (361e3e9) installed into
separate libraries; every snippet below was run with `Rscript --no-init-file`, using
the head library unless it says "dev". Stored objects with invalid catch were made by
bypassing `.opal_validate_catch_observations()` for one session (a 0.2.x-style object):
`inf-unbuilt.rds`, `inf-built.rds`, `inf-fit.rds` (opaka, `catch_obs_ysf[3, 1, 1] <- -Inf`,
fitted with `newton_steps = 5L`), written with `opal_save()`.

**Counts: 0 blocking, 5 should-fix, 8 nits, 4 design questions.** All findings are new
(there is no earlier review of this PR).

## Should-fix

### S1. `opal_obj_index_q_length` rejects a layout the model accepts (verified)

`R/opal-object.R:857-861`. The check compares `length(log_cpue_q)` with `data$n_index`.
The engine does not: `get_cpue_like()` (`R/likelihoods.R:52-58`) takes
`n_index = max(cpue_data$index, length(log_cpue_q), ..., data$n_index)`, and
`R/lambdas.R:29` says so explicitly ("an index above `n_index` extends the index
count"). A data list whose `n_index` is lower than its highest `cpue_data$index`, with
one q per series, builds and fits on dev and is now refused.

```r
inp <- opaka_quickstart_inputs()          # n_index 2, cpue index 1:2, q length 2
d1 <- inp$data; d1$n_index <- 1L
opal_fit(opal_obj(d1, inp$parameters, inp$map), newton_steps = 3L)$fit$opt$objective
```
```
dev:  1832.412
head: Error <opal_obj_index_q_length> `parameters$log_cpue_q` has length 2 but `data$n_index` is 1; ...
```
The same happens through `opal_update(x, data = d1)` (head: error; dev: OK). Bundled
models, the SS3 converter (`ss3-convert.R:160`) and the config path set `n_index`
consistently, so only hand-built or legacy lists are hit. No test covers it (the spec
tests use the bundled models, where `n_index` equals the highest index).
Fix: compare with the engine's count, `max(c(data$n_index, data$cpue_data$index, 1L))`
(as `R/lambdas.R:31` does), and say that count in the message.

### S2. The catch remedy is wrong for legacy fits, the other stored-object entry path (verified)

`R/opal-validation.R:224`. The new error text ends "for a stored object,
`opal_update(x, data = )` with the corrected `catch_obs_ysf`". A legacy `opal_fit` with
`-Inf` catch fails `opal_read()` (even with `rebuild = FALSE`, since conversion goes
through `opal_obj()`), `opal_from_fit()` and `opal_save()` with this text, but
`opal_update()` does not take an `opal_fit`:

```r
fit <- make_opal_fit_fixture(); bad <- fit; bad$data$catch_obs_ysf[1, 1, 1] <- -Inf
f <- tempfile(fileext = ".rds"); save_opal_fit(bad, f)
opal_read(f)
#> opal_data_catch_invalid ... Give each a finite catch, or 0 for no catch (for a stored
#> object, opal_update(x, data = ) with the corrected `catch_obs_ysf`).
opal_update(bad, data = fit$data)
#> Error: Invalid or unsupported opal_obj schema.
```
(dev gives the same error class without the remedy; the remedy is new.) The accepted
design's "A stored -Inf object reads" holds for `opal_obj` files only; for a legacy
fit, reading is refused (pre-existing since #322). No test covers a legacy fit with
invalid catch.
Fix: for an `opal_fit`, name a route that works (edit `x$data$catch_obs_ysf`, then
`save_opal_fit()` to refresh the identity, then `opal_read()`; or `update_opal_fit()` if
that is the supported route), or make the remedy conditional on the object kind. Say in
?opal_read/?opal_from_fit that a legacy fit with invalid catch cannot be read.

### S3. Plots and projections now refuse a stored -Inf fit; report, OSA and residuals do not (verified)

`R/plots.R:5` and `R/opal-projections.R:12` call `opal_build()`, which now validates
catch (`R/opal-object.R:800`). Every `plot_*()` taking an `opal_obj`, and
`opal_project()`, now fail on a stored `-Inf` fit, while `opal_report()`, `opal_rtmb()`,
`opal_osa()`, `opal_catchability()` and `opal_data_weights()` (which also evaluate the
model with the stored data) keep working. Entry-path matrix, `inf-fit.rds`:

| call | dev | head |
|---|---|---|
| `plot_cpue(F)`, `plot_catch(F)` | OK | `opal_data_catch_invalid` |
| `opal_project(F)` | other error (`rdev_y` missing) | `opal_data_catch_invalid` |
| `opal_mcmc(F, ...)`, `opal_jitter(F, 1)` | OK | `opal_data_catch_invalid` |
| `opal_grid(F, list(a = ...))` | row fitted | row failed with the catch message |
| `opal_report(F)`, `opal_rtmb(F)`, `opal_osa(F)`, `opal_catchability(F)`, `opal_data_weights(F)` | OK | OK |

The design's "anything that builds" covers this literally, so it may be intended, but
then the plots (which only show the stored state) are on the refusing side while
`opal_report()` is on the other, and a user cannot plot the fit the diagnose warning is
about. The NEWS text ("`opal_build()`, `opal_fit()`, `opal_profile()` and
`opal_read(rebuild = TRUE)`") and the CONFIG-SPEC row ("so `opal_fit()` and the other
builders") do not name plots, projections, MCMC, jitter or the grid. No test covers
these paths.
Fix (lead's call): either exempt the read-only consumers (plots could build without
the check, e.g. an internal flag, or use `opal_rtmb()` as `opal_report()` does), or keep
it and list the affected functions in NEWS, CONFIG-SPEC and ?opal_build.

### S4. The functions that raise the new errors do not document them; two docs claim more than the code (verified)

* `man/opal_build.Rd`, `man/opal_fit.Rd`, `man/opal_profile.Rd` and `man/opal_io.Rd`
  (`rebuild`) say nothing about `opal_data_catch_invalid`, although a stored
  object that read fine now fails there (A4 is the PR's main behaviour change).
* `?opal_update` (new text) says the `log_cpue_q` length error is raised "as in
  [opal_obj()]", but `?opal_obj` does not mention `opal_obj_index_q_length` or
  `opal_bounds_layout` (`grep -n "index_q\|bounds_layout" man/opal_obj.Rd`: nothing).
* CONFIG-SPEC's `bounds_layout` row and the pr-draft ("`opal_obj()`, `opal_update()`,
  `opal_build()`: `opal_bounds_layout`") say `opal_obj()` and `opal_update()` raise it.
  They accept wrong bounds; the error comes at build:
  ```r
  bl <- list(lower = head(b$lower, -1), upper = head(b$upper, -1))   # 126 of 127
  opal_obj(inp$data, inp$parameters, inp$map, bounds = bl)           #> OK
  opal_update(x, bounds = bl)                                        #> OK
  opal_build(opal_obj(inp$data, inp$parameters, inp$map, bounds = bl))
  #> <opal_bounds_layout> Supplied `bounds` have 126 lower and 126 upper values but the model has 127 ...
  ```
Fix: one sentence each in the four Rd files; add both classes to `?opal_obj`; word the
row and NEWS as "raised when the object is built (`opal_build()`, so `opal_fit()` ...)".

### S5. Held review nits from the brief are not done, and the pr-draft does not say so (verified)

Brief D lists the held nits. The worker's notes leave out #244 review 3, #242 review 3
N1-N4, the #242 Copilot re-review nits and #279 N2, saying the review files were not
readable. `prs/242-legacy-preset/review-3.md` is on
`claude/opal-milestone-1-orchestrator` (N1-N4 are fully specified there). At head:
N3 is unchanged (`R/opal-legacy.R:1314`, `if (!all(r$random[r$estimate]))` with no
`any()` guard), and the N1 sentence is not in CONFIG-SPEC (no match for the objective
offset after `weights(distribution = "multinomial")`). N2 was already fixed on dev
(`.opal_legacy_hash_cpue()` hashes the key columns only). The pr-draft opens with
"the held review nits" and does not list which were left.
Fix: the orchestrator decides (attach the review files to the worker, or move the items
back to the backlog); the pr-draft should say what was left.

## Nits

* **N1. `bounds_layout` siblings and wording** (`R/opal-fit.R:140`, `:158`). A data-frame
  bounds in another order still gives the unclassed "Stored bounds are not ordered like
  `opt$par`." (verified: `opal_build(opal_update(x, bounds = bdf[c(2, 1, 3:127), ]))`).
  The new text says "Supplied `bounds`" also when `validate_opal_obj()` meets a stored
  fit's bounds (`R/opal-object.R:262`) or `opal_from_fit()` a legacy fit's
  (`R/opal-io.R:50`). Plausible; say "The bounds" or pass the caller's word.
* **N2. The in-memory recovery snippet hard-codes `x`** (`R/opal-io.R:29`). For
  `opal_save(my_fit, f)` the snippet starts `y <- x` and fails unless the fit is in `x`
  (the message does say "the fit `x`"). Verified that it runs when it is.
* **N3. Failure-line fallback** (`R/opal-lifecycle.R:460-462`). With no
  `max_gradient_kkt` the line falls back to `max_gradient`, the gradient of all
  parameters, still labelled "of the free parameters". Plausible (a check that errors
  early); label the fallback "max gradient".
* **N4. `?opal_data` example** (`R/opal-data.R:195-201`). Right after "never 2001.25" it
  prints a calendar whose `t_start` is 2001.25: correct (it is the model's step start),
  but a reader may take it as a contradiction. A comment "(t_start is the model's
  internal step time)" would do.
* **N5. `cpu_models` after a full run** (`tests/testthat/helper-benchmark.R:956-960`).
  A full run replaces every row, but `measurement_runs` keeps the history, so
  `cpu_models` also names CPUs of runs whose rows no longer exist. The comment says
  "the runs that make up the baseline". Plausible; for `subset = FALSE` use `run$cpu`.
* **N6. The "AMD/Intel note" test** (`test-spec-338-docs.R:58`) greps the helper source for
  the words "AMD" and "Intel" (a comment); the `cpu_models` test in
  `test-benchmark-models.R` is the real one. The runner-layer half is also a string match.
* **N7. The recovery snippet calls `opal:::.opal_stored_model()`.** It runs, but tells users
  to call an internal function; an exported or inlined resolver would read better.
* **N8. `weights(distribution = "dirichlet_multinomial_linear")`** says "is not a length
  composition distribution", not that it is reserved (`stage_distribution` is raised only
  by `opal_setup()` on a hand-edited table). Pre-existing (same for the old name on dev);
  `?weights` now says "reserved ... not available yet", which matches loosely.

## Design questions (non-blocking)

1. **Where the catch check sits (DESIGN §6, §7).** Putting it in `opal_build()` makes the
   boundary "builds" rather than "evaluates with stored data": `opal_report()`,
   `opal_osa()` and reference points evaluate but pass; plots fail (S3). A named list of
   the refusing entry points in CONFIG-SPEC would make the contract checkable.
2. **Index count as a stored field.** S1 comes from `n_index` being advisory in the
   engine. When the stage 1a data path becomes the only path, should `n_index` be derived,
   not stored?
3. **Message terms (§6).** The catch messages and remedy speak of `catch_obs_ysf` cells by
   1-based year/season indices. Fine for stored 0.2.x lists, the only source of these
   values; worth keeping in mind if the check moves to configured objects.
4. **Readability without a benchmark:** none; the build cost was measured (below).

## Entry-path table (invalid catch, A4)

`F` = `opal_read("inf-fit.rds", strict = FALSE)`; `U`, `B` the unbuilt and built files.

| Path | Kind | head | dev | Verdict |
|---|---|---|---|---|
| `opal_read(rebuild = FALSE)` U/B/F | non-evaluating | OK | OK | as designed |
| `opal_read(rebuild = TRUE)` U/B/F | evaluating | classed error | OK | as designed |
| `opal_build()` U/B/F, `opal_fit()` U/F | evaluating | classed error | OK | as designed |
| `opal_profile()` `prior_mapped_only` TRUE / FALSE | evaluating | classed error, up front | OK | as designed |
| `opal_mcmc()`, `opal_jitter()`, `opal_grid()` row | evaluating | classed error | OK | as designed (not documented, S3) |
| `plot_cpue()`, `plot_catch()`, `opal_project()` | read-only display | classed error | OK / other error | S3 |
| `opal_rtmb()`, `opal_report()` U/F | non-evaluating per design | OK | OK | as designed |
| `opal_diagnose()` U/F, `opal_check()` F, `summary()` F | non-evaluating | OK (warning) | OK | as designed |
| `opal_update(lambdas, priors, metadata, control)` F | non-evaluating | OK | OK | as designed |
| `opal_osa()`, `opal_catchability()`, `opal_data_weights()`, `opal_phases()`, `opal_save()` F | | OK | OK | S3 (inconsistent with plots) |
| `opal_update(F, data = corrected)` then `opal_fit()` | remedy | fits, check passed | - | remedy works for `opal_obj` |
| legacy `opal_fit` via `opal_read()`/`opal_from_fit()` | conversion | classed error, wrong remedy | classed error | S2 |
| `opal_config()` + verbs | | not reachable (`opal_data()` rejects non-finite catch) | | clean |
| `opal_from_legacy()` / legacy preset | | not reachable for -Inf (data from `opal_data` tables) | | not tested |
| `init_from()` | non-evaluating | not tested | | |
| bundled models | | clean (spec tests; wcpo_bet warns on -1) | | not re-run by me |
| sandbox converters | | produce finite catch (`ss3-convert.R`, MFCL -1 is finite) | | clean by reading |

Other behaviour changes, by entry path: makeadfun_args recovery (A2/A3) via `opal_read()`
of an `opal_obj` file and of a legacy fit, `opal_from_fit()`, `opal_save()`: snippets
evaluated (below). `log_cpue_q` length: `opal_obj()`, `opal_update(data =)`,
`opal_update(parameters =)`, random `log_cpue_q`, shared q via map (S1). Bounds:
`opal_obj()`, `opal_update()`, list and data frame, random effects (S4, N1).

## Caller sweep

| Changed item | Readers / writers | Verdict |
|---|---|---|
| `.opal_validate_catch_observations()` | `opal_obj()`, `opal_update(data=)` (dev); `opal_build()`, `opal_profile()`, `opal_read(rebuild)` (new); `opal_build()` callers: `opal_fit`, `opal_mcmc` (x2), `opal_jitter`, `opal_multistart`, `opal_grid`, `opal_profile` loop, `.opal_model_input` (plots), `.opal_projection_input`, `opal_read` | affected; S3 |
| `opal_rtmb(x, fresh = TRUE)` evaluators (`opal_report`, `opal_check`, `opal_osa`/residuals, reference points, posterior, data weights) | not checked | as designed; DQ1 |
| catch messages (`.opal_catch_observation_warning`, error text) | `opal_diagnose`, `opal_check`, tests in test-biological-validation.R (updated), vignettes (none quote it) | consistent |
| `.opal_read_check_args(x, source, read)` | `opal_read` (opal_obj file), `.opal_from_fit` (opal_read legacy, `opal_from_fit`, `opal_save`, `.opal_model_input`, `.opal_projection_input` via `opal_from_fit`) | one check per path; message says "opal_from_fit() or saved with opal_save()" also when reached from a plot (fine) |
| `.opal_makeadfun_formals()` | `.opal_makeadfun_resolve_names`, `.opal_read_check_args` | clean |
| `.opal_validate_index_q_length()` | `opal_obj`, `opal_update` | S1 |
| `bounds_layout` (`.opal_normalize_bounds`) | `opal_build` (`R/opal-object.R:838`), `validate_opal_obj` (`:262`), `.opal_from_fit` (`R/opal-io.R:50`), legacy fit (`R/opal-fit.R:713`) | N1 (wording on the stored paths, sibling error unclassed) |
| `max_relative_catch_error` target | `.opal_diagnose_report` only; `opal_check` reads it | clean (head and dev agree on a test fleet, 2.38e-10) |
| `.opal_reserved_distributions` rename | `opal-setup-stage.R:313`, `opal-setup.R:1135`, test-string-options.R, test-opal-setup.R, CONFIG-SPEC 1047, 2546, `?weights` | clean; no other `_saturating` left in R/, man/, vignettes/, dev/, data-raw/ |
| "dirichlet_multinomial" = saturating wording | config-defaults.R, opal-data-weights.R, opal-verbs.R, CONFIG-SPEC 1011, io-yft-new-interface.qmd (already saturating), likelihoods.R docs (concentration `pred * exp(tau)`) | consistent with the likelihood |
| failure-line wording | `.opal_optimise_report_end` only; test-fit-verbose.R:53 matches the prefix | clean (N3) |
| `benchmark_updated_metadata` `cpu_models` | `dev/update-benchmark-baseline.R` | N5 |
| `opal_read(rebuild)` build count | `opal_read` | 1 `MakeADFun()` at cache size 0 for unbuilt, built and fitted files, head and dev alike (already fixed on dev) |

## Contributor-style run

Fresh clone at 1394dc2, `devtools::test(filter = "spec-338|cleanup-338|makeadfun-args-reserved|biological-validation|benchmark-models|opal-setup$|string-options|opal-setup-catalogue")`
with `NOT_CRAN` and `OPAL_SOURCE_ROOT` unset: all pass. Two skips, both pre-existing:
the benchmark gate (needs `OPAL_BENCHMARK=true`) and `test-opal-setup.R:38` (wcpo_bet
without `len_lower`). The `spec338_root()` tests ran (no skip) from the source tree; they
skip in an installed-package check by design. No path or quoting that differs on
Windows/macOS: the snippets use `encodeString()` and no file paths; `tempfile()`s in
`test-spec-338-catch.R:145,155` are unlinked inline (not on failure; harmless).
`roxygen2::roxygenise()` on a clean clone leaves `man/` unchanged.

## Performance (CI gates)

`bench::mark`, this container, `opal.runtime_cache_size = 0`, two alternating runs:

| case | dev | head |
|---|---|---|
| opaka `opal_obj()` | 7.0 / 6.9 ms, 0.442 MB | 7.2 / 6.9 ms, 0.442 MB |
| opaka `opal_build()` | 0.374 / 0.486 s, 203.706 MB | 0.412 / 0.397 s, 203.710 MB |
| io_yft `opal_obj()` | 19.4 / 19.5 ms, 8.413 MB | 19.2 / 19.9 ms, 8.413 MB |
| io_yft `opal_build()` | 14.0 / 13.4 s, 36437.90 MB | 13.7 / 18.7 s (noisy), 36438.00 MB |
| `.opal_validate_catch_observations()` alone | - | opaka 0.20 ms / 4.5 KB; io_yft 0.25 ms / 0.10 MB |

The gated cases are `opal_setup()` (untouched) and `opal_obj(setup)` (one O(1) length
check added); `opal_build()` gains one scan of the catch array, under 0.01% of its time
and memory. Clean against the +10% gates. The pr-draft's table (different settings) is
consistent with this.

## Pass 2

**Would a test have caught the pass-1 findings?** S1: no (bundled models only). S2: no
legacy fit with invalid catch. S3: no plot/projection/MCMC path. S4, S5: docs/scope, no
test expected. N1: the "invalid bounds keep their unclassed message" test covers NA and
lower > upper, not the order error.

**Mutation checks** (fresh clone, one mutation each, filtered `devtools::test()`):

| Mutation | Tests failing |
|---|---|
| drop the check in `opal_build()` | 3 (A4 build/fit, random effects, bundled models) |
| drop the check in `opal_profile()` | 2 |
| drop the check in `opal_read(rebuild)` | 1 |
| A1: no `-Inf` group (`minus <- FALSE`) | 5 |
| A2: drop only `drop`, not the kept duplicate | 1 (snippet runs) |
| A3: check only when `read` | 2 |
| A5: compare only kind "negative" | 1 |
| `opal_update()` without the q-length check | 1 |
| `bounds_layout` renamed | 3 |

Every main fix is pinned.

**Leaks and weakened assertions.** Options via `withr::local_options`; mocks via
`local_mocked_bindings`; counters via `<<-` in local closures; no `Sys.setenv`. Changed
assertions: `test-makeadfun-args-reserved.R:138` now matches the new snippet and still
evaluates it; `test-biological-validation.R:343` is stricter. The A4 test of
`opal_update(fitted, data = fitted$data)` checks the refusal; nothing checks that the
remedy fits (I ran it: it does).

**Claims in notes and pr-draft.**
* "A stored object with -Inf catch still reads ..." holds for `opal_obj` files, not
  legacy fits (S2).
* "`opal_obj()`, `opal_update()`, `opal_build()`: `opal_bounds_layout`" overstates
  (S4).
* "the held review nits": partly done (S5). The notes say why; the pr-draft does not.
* "`opal_read(rebuild = TRUE)` builds the runtime once": true, and already true on dev
  (the change is a test); the pr-draft lists it under "What changes".
* Performance table: consistent with my measurements.
* "Full suite 1183 tests, 0 failures; R CMD check 2 NOTEs": not re-run by me (I ran the
  touched files only).
* NEWS: the DM rename and `CompError` numbers are right against `R/likelihoods.R`
  (concentration `pred * exp(log_lf_tau)`, so effective n = n(1+θ)/(n+θ), saturating).
  The catch bullet should list the other refusing functions or say "anything that builds"
  (S3).

## Checked and found clean

* A1 wording: per value, two groups in order, one error text with both sentences, first 5
  cells per group, singular/plural; the remedy (`opal_update(x, data =)`) refits a stored
  `opal_obj` and its check passes.
* A2: printed snippets evaluated for `list(p = NULL, prof = "log_B0")`,
  `list(r = TRUE, ri = FALSE, intern = TRUE)`, `list(profile = ...)`,
  `list(ri = TRUE, prof = ..., p = NULL)`, `list(inter = 1, intern = TRUE)`: each yields
  an `opal_obj` (the kept `p = NULL` becomes an inert `profile = NULL`). Duplicate exact
  names and empty names still give the earlier names error.
* A3: `opal_from_fit()` and `opal_save()` of a legacy fit with both reproductions give
  the advice, and the snippet runs with the fit in `x`; `opal_read()` checks once.
* Model labels: the hint resolves through `.opal_stored_model()`.
* A5: metric change confined to the diagnose report; `passes` unchanged.
* `opal_check()`: failure line, Hessian-error comment, BLAS probe as on dev (lead's ruling).
* `weights()` zero-length vectors: no `c(ll = NA)` on head or dev.
* DM rename: no `_saturating` left; reservation fires in `opal_setup()` with the new name.
* `?opal_data` example runs; README quick start fit passes `opal_check()`.
* Bounds error with random effects counts the fixed effects only (52 of 127 for random
  `rdev_y`).

---

## Fix check 1 (fork `tmp-338-review-fixes` at 7710955, one commit on 1394dc2)

**Verdict: ready.** Every should-fix is fixed as ruled. Each fix has a test that fails
when the fix is reverted. The full suite and R CMD check pass. `upstream/dev` is still
361e3e9, so the branch is its own merge with dev.

| Finding | Status | Evidence (run on 7710955) | Mutation check |
|---|---|---|---|
| S1 index count | fixed | n_index 1 + CPUE index 1:2 + 2 q: builds (67665.47), fits (1832.412, as dev); `opal_update(data =)` OK; q length 3 there: "but the model has 2 indices (`data$n_index` is 1, and the CPUE data go up to index 2)"; lengths 0 and 3 on opaka still refused | `count <- n`: 1 test fails |
| S2 legacy remedy | fixed | legacy -Inf fit: `opal_read()`, `opal_from_fit()`, `opal_save()` all give the "for a legacy fit, set the cells in `x$data$catch_obs_ysf`, save ... save_opal_fit() ... opal_read()" remedy. **Following it** (`x <- readRDS(f)`, set the cell, `save_opal_fit(x, f2)`, `opal_read(f2)`) gives an `opal_obj`; `rebuild = TRUE` works; `catch_observations_valid` TRUE | drop the `.opal_from_fit` check: 1 test fails |
| S3 plots exempt | fixed as ruled | stored -Inf fit: `plot_cpue`, `plot_catch` OK; `opal_build/fit/profile/mcmc/jitter/project`, `opal_read(rebuild = TRUE)` refuse; `opal_report/rtmb/osa/diagnose/check/summary/update(lambdas, priors, metadata)` OK (full matrix re-run) | plots back to `catch = TRUE`: 1 test fails |
| S4 docs | fixed | ?opal_build lists refusing and inspecting functions; ?opal_fit, ?opal_profile, ?opal_io (rebuild, legacy route) and ?opal_obj (all three classes) updated; CONFIG-SPEC rows now match the code ("raised when the object is built"); roxygen-generated Rd committed | n/a |
| S5 held nits | partly, now stated | #242 r3 N1 (CONFIG-SPEC sentence), N3 (`R/opal-legacy.R:1314`, with test), N4 (§8.4 wording) done; the rest listed under "Left for later" in the pr-draft | N3 guard reverted: 1 test fails |
| N1 order error | fixed | reordered data-frame bounds: `opal_bounds_layout` "The `bounds` are not ordered like the estimated parameters (...)"; "Supplied" changed to "The" | back to `stop()`: 1 test fails |
| N3 fallback label | fixed | "of the free parameters" only when `max_gradient_kkt` exists | label always: 1 test fails |
| N4 example | fixed | comment on `t_start` | n/a |
| N5 cpu_models | fixed | a full run names only its own CPUs | reverted: 1 test fails |
| N2 (`x` in snippet), N6 (string-grep test), N7 (`opal:::`), N8 (weights reserved name) | not changed | the pr-draft does not mention them; all four are nits (N8 is pre-existing) | n/a |

**Caller sweep of `.opal_build(catch = FALSE)`.** Its only caller is `.opal_model_input()`
(`R/plots.R:6`), which only runs for an `opal_obj`. `.opal_model_input()` is called by:
* `plot_catch`, `plot_cpue`, `plot_initial_numbers`, `plot_hrate`, `plot_recruitment`
  (`R/plots.R:31-328`): inspection, as ruled.
* `.opal_projection_input()` (`R/opal-projections.R:7`, `:30`). Line 7 is reached only
  for input that is not an `opal_obj`. Line 30 runs after `opal_build(data)` at line 12,
  which has already refused.
* `project_selectivity()` (`R/projections.R:245`). This is the one projection function
  that reaches `catch = FALSE`: given an `opal_obj` with -Inf catch, it is not refused.
  It projects selectivity from the report, which catch does not enter, and neither the
  refusing nor the inspecting list names it. Nit: add it to ?opal_build's inspection list.

No other caller exists: `opal_build()` is the only wrapper, and it always passes
`catch = TRUE`. Skipping the check never caches a "checked" state that would bypass it
later: `opal_build()` checks the catch before it looks at the cache, and
`opal_read(rebuild = TRUE)` checks the catch itself.

**New nits** (non-blocking):
* NEWS in the pr-draft now has two catch bullets that overlap: the first still lists four
  functions, the new second one lists them all. Merge them.
* The legacy remedy says "save the fit with save_opal_fit()". Saving back to the same
  file needs `overwrite = TRUE`; the error says so, but the remedy could too.
* The worker's notes.md was not updated for this round (the pr-draft was).

**Full suite** (fresh clone at 7710955, `NOT_CRAN=true`, `OPAL_SOURCE_ROOT` set,
`devtools::test()`): 1190 tests, 0 failures, 0 errors, 11 skipped. The skips are the
extended io_yft replication and refit tests, the benchmark gate, the installed-package
stage-load test, the wcpo_bet `len_lower` case, the baseline quickstart refit and two
opaka self-test plumbing tests. All are gated by environment variables or extended-test
flags, as on dev.

**R CMD check** (`--no-manual --ignore-vignettes`, with tests): Status 2 NOTEs, both
from code this PR doesn't touch: the hidden file `.renvignore`, and `head`/`tail` with no
visible global function definition (`R/composition-schemes.R`, `plot_composition`).

**Memory against dev** (`bench::mark`, `opal.runtime_cache_size = 0`; times were taken
while the suite ran, so only memory is compared):

| case | dev mem_alloc | fix mem_alloc |
|---|---|---|
| opaka `opal_obj()` | 0.4420 MB | 0.4455 MB (+0.8%) |
| opaka `opal_build()` | 203.706 MB | 203.710 MB |
| io_yft `opal_obj()` | 8.413 MB | 8.420 MB (+0.08%) |
| io_yft `opal_build()` | 36437.90 MB | 36438.00 MB |

These are well inside the +10% gates. The `opal_obj()` increase comes from the index
scan of the q-length check. `opal_setup()` is unchanged.
