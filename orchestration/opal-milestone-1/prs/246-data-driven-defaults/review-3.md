# #246 data-driven defaults: review of the second fix commit

* Fix commit: fork branch `tmp-246-review-fixes` at **eab549b** (c5fe40b + ba6b8ab + eab549b), base upstream `dev` 6e7878b.
* Answers: `review-2.md` (S1, S2, N1-N4).
* Worker notes: sandbox `claude/opal-milestone-1-246-data-driven-defaults` at faa5c22.
* Reviewer: a fresh session, report only (nothing pushed to the fork). R 4.6.2, packages from the lock (`shared/setup/install-r-opal.sh`).
* Scripts next to this file (run with `OPAL_DIR=<opal checkout>`):
  * `review3-data-weights-terms.R`: S1 by hand;
  * `review3-bounds.R`: N1 on real fits;
  * `review3-weights-round-trip.R`: S2 round trips per preset.

**Counts:** blocking 0, should-fix 2, nit 3, design questions 2.

## Should-fix

### S1. The at-bound flag is never set when a dispersion vector has one active element (verified; regression from ba6b8ab)

Location: `R/opal-data-weights.R:152-163` (`.opal_dispersion_bounds()`) and its test (`test-config-biology.R`, "the dispersion at-bound flag reads the fit's bounds (N1)").

`.opal_dispersion_bounds()` looks up the key `"log_lf_tau[k]"` in `names(fit$bounds$lower)`. The stored names come from `.opal_expand_parameter_names()` (`R/opal-fit.R:12-17`), which adds `[k]` **only when the parameter has more than one active element**. With one active element the name is plain `log_lf_tau`. The key is then never found, the bounds fall back to -Inf/Inf, and `theta_at_bound` is `FALSE` whatever theta is. ba6b8ab's hard-coded ±9 did flag this case, so eab549b makes it worse.

This case is common:

* a model with one composition fleet per type. WCPO bigeye A's weight compositions are one fleet (`fleet_02`), and that fleet carries 67% of the objective in the worker's example;
* one fleet's theta estimated and the others mapped off;
* every fleet sharing one level.

Reproduction (`review3-bounds.R`). `opal_example_inputs("Dirichlet-multinomial")`, log theta starting at -1, the upper bound of the active `log_lf_tau` elements set to -0.5 through `opal_obj(bounds = )`, `opal_fit(newton_steps = 0)`. The optimum sits on the bound in every case:

| map of `log_lf_tau` | stored names | par | upper | `theta_at_bound` |
|---|---|---|---|---|
| `factor(c(1, NA))` | `log_lf_tau` | -0.5 | -0.5 | FALSE, FALSE |
| `factor(c(1, 1))` | `log_lf_tau` | -0.5 | -0.5 | FALSE, FALSE |
| none (two active) | `log_lf_tau[1]`, `log_lf_tau[2]` | -0.5, -0.5 | -0.5, -0.5 | TRUE, TRUE |

In the first row, fleet 2's FALSE is correct (it is fixed); fleet 1's is wrong. In the second row, both are wrong.

The unit test uses a fake fit with `map = factor(c(NA, 1))` (one active element) and the name `"log_lf_tau[1]"`, a name a real fit never has in that case. The test therefore encodes the bug.

**Fix:** find the element by position, not by a constructed name. `fit$bounds` is in `opt$par` order (`.opal_normalize_bounds()`), so:

```r
pos <- which(names(par) == name)[k]
lo <- fit$bounds$lower[pos]; hi <- fit$bounds$upper[pos]
```

(with `NA` meaning no bound). Alternatively, build the key with `.opal_expand_parameter_names(names(par))`. Replace the fake-fit test with a real fit that has one active element at a bound, as in `review3-bounds.R`.

### S2. `weights()` leaves an existing dispersion row's `estimate` as it was, so the default-preset Dirichlet-multinomial can still end up with theta fixed at 1 (verified)

Location: `R/opal-verbs.R:733-755`; roxygen `:579-595`; spec 6.2 `weights()` row.

The fix sets `estimate` only when `weights()` **adds** a dispersion row. A row that already exists is kept as it is. Under the default preset (`review3-weights-round-trip.R`, `bio_data()`):

| path | `length_comp_theta` estimate |
|---|---|
| `opal_config()` | TRUE (DM) |
| `-> multinomial -> dirichlet_multinomial` | TRUE: identical to `opal_config()`'s row except origin, and the likelihood rows are identical except origin (the S2 round trip holds) |
| `-> multinomial -> dirichlet -> dirichlet_multinomial` | **FALSE**: the DM with theta fixed at 1 |
| `opal_config() -> dirichlet` | TRUE: the Dirichlet with theta estimated, though a Dirichlet row that `weights()` adds is fixed |

The third path gives exactly the model that review-2 S2 called unusable: under the DM, a sample of any size counts as about 2 fish. It gives no message, and the roxygen ("the Dirichlet-multinomial's dispersion is estimated with the default prior") and spec 6.2 imply otherwise. The fourth path is the reverse inconsistency. The result depends on the order of the edits, not on the distribution asked for.

**Fix (suggested):** under the default preset, when `distribution` is given and a dispersion row exists, set its `estimate` by the same rule as a new row: TRUE for `dirichlet_multinomial`, FALSE for `dirichlet`. A user's own `parameter_values(estimate = )` after the distribution change then still wins. Leave the legacy preset as it is. Document it in the roxygen and spec 6.2, and add the third path to the S2 test. If changing an existing row is unwanted, `weights()` should at least message when it switches to the DM and leaves theta fixed.

## Nits

* **N1** `print.opal_data_weights()` (`R/opal-data-weights.R:167-183`, from ba6b8ab) fails on a column subset, which keeps the class but drops columns and the `objective` attribute. For example, `w[w$component == "length_composition", c("target", "theta", "theta_at_bound")]` gives `replacement has 0 rows` (verified). A row subset prints. Suggested fix: fall back to `NextMethod()` when the expected columns are missing. Or drop the class in `[.opal_data_weights`.
* **N2** `R/opal-data-weights.R:69-74`: the seven-term list copies `R/model.R:383-384`. If a term is added to the engine objective, the shares go silently wrong again, which is the S1 failure mode of review 2. A cheap guard: compare `total` with `fit$fit$opt$objective` (or `rt$fn(par)`), and warn or abort on a difference greater than 1e-8 relative. A test with a lambda on every term would then also cover future terms.
* **N3** `tests/testthat/test-config-biology.R:7`: `bio_data()` calls `set.seed(246)` and does not restore the RNG state, a global-state leak (area 4). It also draws nothing: the counts are `round(1000 * dnorm(...))`. The call dates from c5fe40b, not from this commit. Remove it, or use `withr::local_seed()`.

## Design questions (not blocking)

* **DQ1 (§2, principle 3; §6 invariant 6).** Under the default preset, the Dirichlet's dispersion row is written fixed but with the lognormal(1, 2) prior. A prior on a fixed parameter only adds a constant (1.61 per row) to `lp_prior`. That constant then shows in `opal_data_weights()`'s prior row and share. This follows 0.2.0 (priors on fixed growth parameters, notes Q5), and spec 6.2 now says so. A rule could still be clearer: "no prior on fixed rows", or "estimate the Dirichlet's theta as well under the default preset". The second would also remove half of S2's order dependence.
* **DQ2 (§7, partitions).** This is review-2 DQ1, still open: `opal_data_weights()` groups by engine fishery, and the per-group dispersion rows map onto one `log_lf_tau` per fishery. S1's fix should look up the element by position, so the lookup survives a per-group theta later.

## Review-2 findings, checked one by one

| item | answered | evidence |
|---|---|---|
| S1 sum of the weighted terms | **yes** | `review3-data-weights-terms.R`, `opal_example_inputs("Dirichlet-multinomial")`, `log_lf_tau` estimated, `newton_steps = 2`. Objective = `sum(w$nll)` = the hand sum of the seven `_w` report terms in every case: base 309.23122747 (diff -3e-13); `init_rdev_a = 0` 307.42337259 (diff -3e-13, `lp_init_rec_w` 0.36855, review-2's missing amount); lambdas rec 2 and prior 0.5: 309.39556716 (diff 2e-13); `init_rdev_a = 0.1` with lambdas on rec, prior, init_rec, penalty, lf and cpue: 241.83537089 (diff 9e-14). The `initial_recruitment` row is present and equals `lp_init_rec_w`. |
| S2 weights() under the default preset | **yes for the round trip** | the multinomial-and-back round trip gives `opal_config()`'s dispersion row exactly, except origin "user" (estimate TRUE, lognormal 1 2, same bounds), with and without `biology()`, and the likelihood rows also match except origin. Legacy: fixed, no prior. Other edit orders: see S2 above. |
| N1 bounds from the fit | **partly** | correct with two or more active elements; with one, never flagged (S1 above). |
| N2 Dirichlet effective n | yes | n theta + 1 in code and roxygen; tested (`120 * theta + 1`). |
| N3 stale docs | yes | `@param preset` and the `weights()` roxygen are current; spec 5.10 and 6.2 updated. The merge with #242 needs `@param preset` merged by hand (below). |
| N4 counted samples | yes | `included` matches the engine's `include` (`R/likelihoods.R:194-195, 306-307`): removal fleets out, integer n > 0 under the DM (the `n_int_fi` fallback `floor(n + 0.5)` is the engine's), n > 0 otherwise. Tested with `removal_switch_f = c(0, 1)`. |

## Test integrity

* **Each new or changed test fails on ba6b8ab.** I ran eab549b's `test-config-biology.R` and `test-opal-verbs.R` against ba6b8ab's code:
  * DM default `estimate`: 1 failure;
  * S1: 6;
  * N4/N2: 2;
  * N1: error (no `.opal_dispersion_bounds`);
  * S2: 2;
  * `test-opal-verbs.R` direct edit: 1.
* **Full suite on eab549b** (`testthat::test_local()`): 0 failures, 0 errors, 4 skipped (as dev), 32 warnings, all from untouched tests as in the earlier reviews.
* **Roxygen:** `roxygen2::roxygenise()` on eab549b leaves the tree unchanged.
* **Assertions:** no assertion is loosened. The one changed expectation (`test-opal-verbs.R`, `estimate <- TRUE`) follows the S2 change. The N1 test's fake fit does not match a real fit's names (S1 above).
* **Leaks:** no new `options()`, env vars, files or `skip_*()`. `fit_example()` uses `opal_example_inputs()`, whose seed is local (`.opal_with_seed`). For `bio_data()`'s `set.seed`, see N3.

## Merge with #242 (`242-legacy-preset`, now f3335dd = `tmp-242-copilot-fixes`)

* Conflicts:
  * `R/opal-config.R`: `@param preset`/`@param biology` roxygen; end of `opal_config()`;
  * `dev/CONFIG-SPEC.md`: one row;
  * `man/opal_config.Rd`: generated.
* Resolved as the notes say:
  * `R/opal-config.R` roxygen: eab549b's text, plus #242's "`opal_from_legacy()` imports an opal 0.2.0 model with this preset" sentence;
  * end of `opal_config()`: #242's legacy origin loop, then `structure()` and `.opal_config_defaults()`;
  * spec: #246's `verb_form_values` row plus #242's `verb_phase_table` row.
* eab549b's new `@param preset` text replaces review-2's stale sentence on the merge as well (review-2 N3).
* **Full suite on the merge:** 3 failures, all expected #242 changes. They are in `test-opal-legacy.R`: "opal_config(preset = 'legacy') writes the import's structure" (2, the :226/:229 origins) and "verbs keep the legacy record, and their edits reach the adapter" (1, the :449 `form()` start). There are 0 errors, 4 skipped and 32 warnings.
* **With the notes' patch:** it applies cleanly, and `test-opal-legacy.R` passes (831 expectations, 0 failures). So the merge with #242 still gives only the expected #242 test changes.

## Other checks (clean)

* **Downstream:**
  * `opal_data_weights()` and `.opal_dispersion_bounds()` have no other callers;
  * `weights()`'s change affects only rows it adds, under the default preset;
  * no vignette, `data-raw/`, `inst/` or sandbox case-study script calls `opal_config()`, `weights()` on a configuration, or `opal_data_weights()`;
  * no engine, object, lifecycle or saved-fit file is touched.
* **Consistency:**
  * the new `initial_recruitment` row follows the other term rows (`target` NA, `n_obs` the length of the term);
  * the docs and spec 5.10 list the same seven terms as `R/model.R:383-384`.
* **Pkgdown, NAMESPACE:** unchanged by this commit, still correct from ba6b8ab.
