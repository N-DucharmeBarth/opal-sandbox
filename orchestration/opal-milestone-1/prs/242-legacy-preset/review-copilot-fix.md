# #242 legacy preset and adapter: review of the Copilot fix commit

Fork branch `tmp-242-copilot-fixes` at e945cdf, one commit on ae6861b (PR
287's head, on upstream `dev` 6e7878b). Answers the 11 Copilot comments on
`R/opal-legacy.R`. Worker notes: sandbox
`claude/opal-milestone-1-242-legacy-preset` @ e92904b, section "Copilot
review of PR 287". Reviewer session 2026-12-15, R 4.6.2, NOT_CRAN=true,
both commits installed into separate libraries. Report only; nothing pushed
to the fork.

Counts: **0 blocking, 2 should-fix, 3 nits, 0 design questions.**

Line numbers are `R/opal-legacy.R` at e945cdf unless stated.

## A. The Copilot comments

| # | Comment (paraphrased) | Fix | Verdict |
|---|---|---|---|
| 1 | unedited import changes the objective when index or row order differ from the source | record keeps `columns$index_order` (`:806-810`) used by `.opal_adapter_context()` (`:987-990`), and `columns$cpue_keys` (`:760-765`) restoring source row order under the cpue hash (`:1387-1396`) | answered for the unedited import (test: unsorted cpue_data with nonzero creep, `identical()` data and objective; after a B0 edit q, creep and cpue_data unchanged). Not after an index edit: **S2** |
| 2, 5 | bounds (import and adapter) include random-effect elements | active positions without `random` (`:522-523`, `:590`); adapter accumulates bounds only for non-random parameters (`:1203`) | answered. Checked against `.opal_normalize_bounds()` (`R/opal-fit.R:136`): `opal_obj()` bounds must have `length(obj$par)`, which holds no random effects. Recompute with `random = "rdev_y"`, a changed B0 bound and cumulative phases builds through `opal_obj()`/`opal_build()` (52 bounds) |
| 3 | recycled scalar index parameters lose their shared identity after an edit | import: one share label (`:582-583`); adapter writes one value back while the rows are one element and the record says the source had one (`:1178-1196`) | answered for `log_cpue_q`, `log_cpue_tau`, `log_cpue_omega`, `cpue_creep` (estimated, fixed by `factor(NA)`, and `log_cpue_q` with `map = factor(1)`): values path `identical()`, recompute gives the source's parameter and map, same objective. 0.2.0 recycles only these four (`R/likelihoods.R:61-64`), so the sweep is complete. The collapse breaks explicit phases: **S1** |
| 4 | spawning output other than legacy ignored | `stage_spawning` also for `output` and `share` (`:960-961`) | answered (output and `share = 0.5` both rejected) |
| 6 | phases of estimated rows without a share became NA | `ifelse(!r$estimate, ...)` (`:1216`) | answered |
| 7 | biology fields read every version | rows of the version `base_version` selects (`:1311-1313`) | answered; `one_version()` already aborts on several mapped versions, so the filter only drops unused ones |
| 8 | model without index observations | `cpue_switch` needs index rows (`:1304`); per-index parameters not written without a 0.2.0 index (`:1119-1124`) | the `if (NA)` path is indeed unreachable (agree with the worker); the two real failures are fixed. Checked also: no `log_cpue_q` prior entry is written, `lambdas` not written |
| 9 | `weights(use = FALSE)` left scalar terms on | scalar lambda 0 when `use = FALSE` (`:1463-1470`) | answered for rec, init_rec, prior, penalty |
| 10 | `n_cap` equality ignored NA | `unique(r$n_cap)` with NA counted (`:1562`) | answered; equal caps still applied; matches `?weights` ("one value per component") |
| 11 | `init_from()` mapped a recycled scalar to index 1 only | `rep_len()` to the per-index count (`:1663`) | answered |

**Each new test fails on ae6861b.** The e945cdf `test-opal-legacy.R` run
against the ae6861b package: all nine new `test_that` blocks fail (index
order 5 failures, bounds error, recycled scalar 3, spawning 1, phase 1,
biology 1, no-index error, scalar use 4, n_cap 1). The ae6861b test file on
ae6861b: 0 failures.

**The changed round-trip test is a correction, not a weakening.** The old
block built bounds from an objective without random effects (one per
element, `rdev_y` included) and imported them with `random = "rdev_y"`.
Those bounds cannot be used: `opal_obj(..., random = "rdev_y", bounds =
<them>)` then `opal_build()` stops with "Stored bounds do not match
`opt$par`" (verified). The new block builds them from the random-effects
objective, as `opal_obj()` takes them; every assertion is kept unchanged.

**Still hold at e945cdf.** `test-opal-legacy.R` (four `identical()` round
trips included): 40 blocks, 0 failures/errors/warnings/skips;
`test-golden-opaka.R`: 0 failures. Also `test-opal-verbs.R`,
`test-opal-config.R`, `test-config-parameters.R`, `test-opal-phases.R`:
0 failures.

**Sweep for edits the adapter ignores or mis-applies.** Read every verb in
`R/opal-verbs*.R` and each column it writes against `.opal_adapter_supported()`
and the adapter's readers: `timing()` (fractions and `fraction_end` rejected),
`recruitment()`/`spawning()` (rows, fraction, delay, deviations, output,
share rejected unless legacy), `initial_state()` (method rejected;
`deviations = FALSE` drops `init_rdev_a`, which 0.2.0 treats as none:
runs), `process_error()` (deviations rejected), `weights()` (catch is not a
component; use/lambda/n_cap/add_to_comp/tails/distribution read or
rejected), `priors()`, `parameter_values()`, `form()`, `vary()`. Settings not
read by the adapter are the continuous-F ones (rejected with
`catch_method`) and `biology_timing`/`biology_grid_months` (review-rebase
N2, equivalent at fraction 0). Found: S1, S2 and N1-N2 below; nothing else.

## Should-fix

* **S1. A collapsed recycled scalar keeps one phase entry per index under
  explicit phases.** `:1238-1247`: the explicit-phases block sizes each
  entry with `size(name)` (`n_index`), but `:1187` has just written the
  parameter as one value. Source: opakapaka with scalar `log_cpue_q` (prior
  `par1` scalar), `phases = list(list(log_cpue_q = FALSE, rdev_y = FALSE),
  list())`; values path is `identical()`, but after a B0 edit
  `out$phases[[1]]$log_cpue_q` has length 2 against a parameter of length 1,
  and `.opal_obj_phases()` (as `opal_obj()` runs it) stops: "Invalid
  phases[[1]] for `log_cpue_q`: its shape differs from the parameter".
  New in e945cdf (on ae6861b nothing collapses). Verified. Fix: size the
  entry from the written parameter (`n <- length(parameters[[name]])`, the
  matrix case for `par_sel` unchanged) and look up the slots with that `n`,
  or record the collapsed names and take the first element's `free`; add the
  case to the recycled-scalar test.
* **S2. After any edit of an index value, an unsorted source's rows go back
  to sorted order and creep is applied to a different row sequence.** The
  row-order restore (`:1391`) needs `.opal_legacy_hash_cpue()` (`:768-772`)
  to match, and that hashes the whole indices table, values and `sd_log`
  included. With the test's source (index 2 first, rows in reverse time,
  creep `c(0.01, -0.02)`), `cfg$data$indices$value[1] * 1.01` and the same
  edit on the source data: objective difference -479.41; with the rows put
  back in source order the difference is 0, and with creep 0 it is 0
  (verified). So an unrelated value edit changes the creep pattern; spec
  §8.3 states the condition ("while the index rows are unchanged"), but the
  rows' placement has not changed. Fix: restore whenever the keys still
  match (index, step and the placement inputs), i.e. hash only the key
  columns (`index`, `fleet`, `year`, `month`, `season`) with timing, fleets
  and the catchability `version_map`; the restore already reorders by key,
  so edited values stay on their rows. This also answers review-3 N2
  (io_yft's `year` column lost on a value edit). Affects only sources whose
  rows are not in index-then-time order with nonzero creep (none of the
  bundled four).

## Nits

* **N1. Editing one row of a recycled scalar gives one element with two
  starting values and its prior counted twice.** After import the two
  catchability rows share label `"1"`; `cfg$parameters$init[q[2]] * 1.1`
  then fails the collapse (`:1184`, unequal values), so the adapter writes
  `log_cpue_q` of length 2 with map `c(1, 1)` and a two-element prior: RTMB
  starts the shared element at the mean of the two (verified: -3.6965), and
  the prior on the one element is counted twice. Consistent with what any
  shared rows do, but the source's one-prior objective is lost. Either drop
  the equal-`init` condition when the rows share one label (write the first
  row's value), or say in §8.3 that rows of one element must keep equal
  `init`. Verified.
* **N2. Bounds on random-effect rows are dropped without a message.** With
  `random = TRUE` rows, non-default `lower`/`upper` on those rows (e.g.
  `parameter_values(cfg, "recruitment_deviation", lower = -3)`) leave no
  trace in the 0.2.0 inputs (`:1203`), correct for `opal_obj()` but silent.
  A `.opal_inform()` when a random parameter's bounds differ from the
  defaults would make it visible. Plausible (read).
* **N3. The PR draft and `?opal_from_legacy` do not reflect e945cdf.**
  `pr-draft.md` was last changed for ae6861b (a873044). User-visible
  changes: `opal_from_legacy(bounds = )` now takes bounds over the fixed
  effects only (full-length bounds with `random` now error); `stage_spawning`
  for `spawning(output =, share =)`; `setup_likelihood` for caps on some
  fleets only; lambda 0 for scalar terms with `use = FALSE`. The `bounds`
  roxygen ("in active parameter order") and the length error at `:531-533`
  could add "(random effects excluded, as `obj$par`)".

## B. General review of e945cdf

1. **Bugs**: S1 (new), S2. Edge cases run: scalar q/tau/omega/creep,
   estimated and fixed and `factor(1)`; one recycled row edited (N1);
   unshared recycled rows (two elements, two priors, correct); `init_from()`
   with a longer fit vector (truncated silently by `rep_len()`; before, the
   extra element was dropped by `!duplicated()`: no change); no index rows
   with catchability/likelihood rows left (no prior entry for
   `log_cpue_q`); `spawning(share = 0.5)`; `initial_state(deviations =
   FALSE)`; random + changed bound + cumulative phases through
   `opal_obj()`/`opal_build()`.
2. **Consistency**: aborts reuse §9.5 ids (`stage_spawning`,
   `setup_likelihood`) and the "configuration is kept" phrasing; spec §8.3,
   8.4 and 9.5 rows updated with the code. `.opal_legacy_recorded_length()`
   (`:1097-1102`) tests `is.null(shape)` after using it (harmless: `match()`
   on NULL gives NA).
3. **Downstream**: no exported signature changes; `opal_from_legacy()`'s
   `bounds` contract narrowed (N3). The record (`cfg$legacy`) gains
   `cpue_keys` and `index_order`; it is in-memory only (no writer serialises
   it; `opal_config()`'s check accepts it, `identical(opal_config(cfg), cfg)`
   holds). Records from ae6861b lack them and fall back to the table order.
   No engine, contract or checksum change.
4. **Test integrity**: nine new blocks, each fails on ae6861b; the changed
   block is a correction (above). No tolerances loosened, expectations
   removed or skips added; caches through `.opal_test_cache`; no option,
   env, RNG or file leaks.
5. **Forward compatibility** (DESIGN §2, 6, 7, 8): the recycled-scalar
   share label lives in the configuration as an ordinary `share`, and the
   collapse to one value is adapter-only, keyed on the record; no 0.2.0
   artefact enters the tables. No design questions.

## Not run

Full `R CMD check` (worker reports 2 NOTEs as on dev, FAIL 0 at e945cdf);
`check_pkgdown()`.
