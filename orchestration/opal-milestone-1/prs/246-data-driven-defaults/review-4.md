# #246 data-driven defaults: review of the third fix commit

* **Fix commit:** fork branch `tmp-246-review-fixes` at **806f5c8** (c5fe40b + ba6b8ab + eab549b + 806f5c8), base upstream `dev` 6e7878b.
* **Answers:** `review-3.md` (S1, S2, N1-N3) on `claude/opal-milestone-1-246-review3`.
* **Worker notes:** sandbox `claude/opal-milestone-1-246-data-driven-defaults` at 98d6f26.
* **Reviewer:** a fresh session, report only (nothing was pushed to the fork). It ran R 4.6.2 with the packages from the lock (`shared/setup/install-r-opal.sh`).
* **Scripts** are next to this file. Run each one with `OPAL_DIR=<opal checkout>` and `Rscript --no-init-file`:
  * `review4-respecify.R`: the `weights()` re-statement case (S1 below);
  * `review4-random.R`: `opal_data_weights()` on a random-effect fit (S2 below);
  * `review4-bounds.R`: the at-bound flag with maps whose level order differs from the fleet order.

**Counts:** blocking 0, should-fix 2, nit 3, design questions 1. The requested judgement on the Dirichlet is in its own section.

## The requested judgement: "Dirichlet fixed, Dirichlet-multinomial estimated" under the default preset

**Is it consistent with the decision and with #244? In letter, yes. In spirit, only partly.**

* **The project lead's decision covers the Dirichlet-multinomial (DM) only.** The decision was: the DM is the default composition likelihood, with theta estimated per fleet from 1, with the prior. 806f5c8 follows it on every path. Any edit order that ends on the DM now has theta estimated (review-3 S2, verified below). The decision says nothing about the plain Dirichlet.
* **#244's verb docs** (upstream `dev`, `R/opal-verbs.R:586-589`) say the dispersion is "fixed at 1 by default, as opal 0.2.0's `log_lf_tau` and `log_wf_tau`", for both distributions. That is 0.2.0's `get_map()` rule. #246 now limits that rule to the legacy preset, with one exception: under the default preset, the Dirichlet keeps #244's rule. The roxygen and spec 6.2 say this per preset. The text is therefore consistent with the code, and the Dirichlet still matches #244.
* **Statistically, the asymmetry can be defended.** A fixed theta of 1 does not do the same thing in the two likelihoods:
  * DM: a sample counts as about 2 fish, an unusable weighting (review-2 S2);
  * Dirichlet (concentration n·theta·p): a sample counts as n + 1 fish, close to the multinomial's weighting.

  So a fixed Dirichlet is not the trap that a fixed DM was.
* **The spirit of the decision is self-weighting without hand-tuning.** A user who switches to the Dirichlet under the default preset gets the input n again. If they wanted that, they would have chosen the multinomial. The fixed Dirichlet row also carries the default prior, which on a fixed row only adds a constant to `lp_prior` (review-3 DQ1, still true). And the two-rule design is the cause of S1 below: `weights()` has to rewrite `estimate` on every switch.

**Recommendation (for the project lead; not blocking).** Use one rule under the default preset: **every composition dispersion row is estimated with the default prior**, Dirichlet and DM alike. Under the legacy preset, keep 0.2.0's rule: fixed, no prior. Then:

* `weights()` sets `estimate` only on the rows it **adds**. An existing row stays as it is (eab549b's code path), and the result still does not depend on the order of the edits;
* S1 below goes away;
* review-3 DQ1 goes away: no prior sits on a fixed row;
* the docs simplify to "default preset: estimated with the prior; legacy: fixed, no prior".

The cost is one estimated parameter per fleet for Dirichlet users, the same cost the DM already has. If the lead prefers to keep the Dirichlet fixed, fix S1 as described there.

## Should-fix

### S1. Re-stating a composition's distribution silently overrides the user's own `estimate` (verified; new in 806f5c8)

**Location:** `R/opal-verbs.R:744-757`, and the roxygen at `:589-596`.

Under the default preset, `weights(distribution = )` now sets an existing dispersion row's `estimate` **whenever `distribution` is given**, even when the distribution does not change. A user often repeats the distribution while changing another column. Doing so undoes their `parameter_values()` edit, with no message. From `review4-respecify.R` (`bio_data()`, default preset):

| steps | distribution | `estimate` | `init` |
|---|---|---|---|
| `opal_config()` | DM | TRUE | 1 |
| `parameter_values(init = 5, estimate = FALSE)` | DM | FALSE | 5 |
| then `weights(n_cap = 500, distribution = "dirichlet_multinomial")` | DM | **TRUE** | 5 |
| `weights(distribution = "dirichlet")`, then `parameter_values(estimate = TRUE)` | Dirichlet | TRUE | 1 |
| then `weights(lambda = 2, distribution = "dirichlet")` | Dirichlet | **FALSE** | 1 |

The roxygen says "[parameter_values()] afterwards still decides", but here `weights()` comes after `parameter_values()`. The test covers switches only, not a repeat of the same distribution.

**Fix:** set `estimate` only when the row's distribution actually changes, by comparing it with the likelihood row's `distribution` before the edit. With the single rule recommended above, no change of `estimate` on existing rows is needed at all. Add the two re-statement rows above to the S2 test.

### S2. `opal_data_weights()` on a fit with random effects: a raw R error now, an all-NA table before (verified; the guard is new in 806f5c8, the cause dates from ba6b8ab)

**Location:** `R/opal-data-weights.R:63-80`.

opal supports random effects (for example `rdev_y`; `small_opal_object(random = TRUE)` in the tests' helper). For such a fit, `opt$par` holds only the fixed effects:

* `rt$report(par)` returns NA terms (`lp_rec_w`, `lp_cpue_w`), so `total` is NA;
* `rt$fn(par)` is the Laplace marginal objective, which is not the sum of the joint terms in any case.

**Before and after** (`review4-random.R`):

* **eab549b:** `opal_data_weights()` printed a table of `NA` values and `NA%` shares with "objective NA", and gave no error.
* **806f5c8:** `Error in if (abs(total - objective) > ...): missing value where TRUE/FALSE needed`. This is an R internals message, not an `.opal_abort()` with a class.

Both are wrong. The new one is worse to read, and the fit is a supported model type.

**Fix (pick one):**

* abort early with a classed `weights_fit` error that says random-effect fits are not supported yet, and add a test;
* or report at the full parameter vector, `fit$fit$last_par_best` / `rt$env$last.par.best`. The weights would then be those of the joint objective at the held random effects, and the guard would compare against the joint objective, not `rt$fn(par)`. The docs would need to say so.

Either way, the guard should treat a non-finite `total` as a failure with its own message.

## Nits

* **N1.** The N2 guard itself is untested. The new test (`test-config-biology.R`, "prints a column subset and checks its total") checks `attr(w, "objective") == sum(w$nll)`, and that passes on eab549b too. Two ways to make it fail when the guard is removed:
  * `testthat::local_mocked_bindings()` on the report so that one term drops out, then `expect_error(class = "opal_error_weights_fit")` (or the class `.opal_abort()` gives);
  * a model with a term the list does not know.
* **N2.** `weights()` sets `origin` to `"user"` on an existing dispersion row even when it changes nothing in it. Under the single rule, or with S1's fix, this goes away.
* **N3.** The PR draft (`pr-draft.md`, sandbox 98d6f26) does not say that `weights(distribution = )` now writes the dispersion row differently per preset, and, under the default preset, changes an existing row. This changes the behaviour #244 documented, so it belongs in the PR text and its NEWS entry.

## Design question (not blocking)

* **DQ1 (§2, principle 3; §6 invariant 6).** This is the Dirichlet judgement above: one rule (dispersion estimated with the prior under the default preset), or two rules (DM estimated, Dirichlet fixed), with the order and re-statement logic that two rules need. Review-3's DQ2 (per-group dispersion, §7) is unchanged. The position lookup now survives a per-group theta, provided the per-group rows map to one element each.

## Review-3 findings, checked one by one

| item | answered | evidence |
|---|---|---|
| S1: at-bound flag by position | **yes** | The worker's test fits real models: one active element (named without `[k]`), one level shared by both fleets, and two elements, all at an upper bound of -0.5. `review4-bounds.R` adds maps whose level order differs from the fleet order. `factor(c(2, 1))` with only the first active element bounded flags fleet 2 alone (TRUE for fleet 2, FALSE for fleet 1); with only the second bounded, it flags fleet 1 alone. Both are correct, so the position follows the map's level and not the fleet. A map with an unused level (`factor(c(NA, 2), levels = 1:2)`) already fails in `opal_build()` ("Initial parameters are outside the bounds"), upstream of this function. That is outside #246. |
| S2: existing row set by the preset rule | **yes for switches** | multinomial -> Dirichlet -> DM: estimated. `opal_config()` -> Dirichlet: fixed. A removed prior stays removed. Legacy: an existing row keeps its `estimate` (`review4-respecify.R`: estimate TRUE survives DM -> Dirichlet). Re-stating the same distribution: see S1 above. |
| N1: column subset prints | yes | falls back to plain data-frame printing; tested. |
| N2: total checked against the objective | yes, but untested | The guard is in place (nit N1). On random-effect fits it errors cryptically (S2 above). |
| N3: `set.seed` in `bio_data()` | yes | removed. `bio_data()` draws nothing, so the data are unchanged. |

## Test integrity

* **The new tests fail on eab549b.** I ran 806f5c8's `test-config-biology.R` against eab549b's code:
  * the at-bound test (review-3 S1): 2 failures;
  * the column-subset print test (review-3 N1): error;
  * the `weights()` S2 test: 2 failures.

  The guard's assertion alone does not fail (nit N1).
* **No weakened assertions.** The fake-fit test that encoded the bug is replaced by real fits. No tolerance is loosened, and no `skip_*()` is added.
* **Leaks:**
  * `set.seed` is removed;
  * the new tests write no files and set no options or env vars;
  * `opal_example_inputs()` seeds locally.
* **Full suite on 806f5c8** (`testthat::test_local()`):
  * 0 failures, 0 errors, 4 skipped (as on dev), 9598 passed;
  * 32 warnings, all from untouched tests, as in the earlier reviews.
* **Roxygen:** `roxygen2::roxygenise()` on 806f5c8 leaves the tree unchanged.

## Other checks (clean)

* **Downstream:**
  * `opal_data_weights()` and `.opal_dispersion_bounds()` have no callers outside the file and its tests;
  * `weights()`'s change touches only existing dispersion rows under the default preset;
  * no vignette, `data-raw/`, `inst/`, `dev/` or sandbox case-study script calls `weights()` on a configuration or `opal_data_weights()`;
  * no engine, saved-fit or lifecycle file is touched.
* **The guard's call `rt$fn(par)` runs on the cached runtime.** For a fixed-effect fit this has no effect on later evaluations (`.opal_refit_runtime()`'s comment). It is a second objective evaluation per call, which is cheap.
* **Consistency:**
  * spec 6.2's `weights()` row, the roxygen (`man/weights.opal_config.Rd`) and the code agree on the per-preset rule;
  * the abort uses `.opal_abort("weights_fit", ...)`, like the function's other error.
