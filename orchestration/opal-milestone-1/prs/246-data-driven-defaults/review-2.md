# #246 data-driven defaults: review of the fix commit

* Fix commit: fork branch `tmp-246-review-fixes` at **ba6b8ab**, one commit on c5fe40b (`246-data-driven-defaults`), base upstream `dev` 6e7878b.
* Answers: `review.md` (S1-S3, N1-N5, DQ4) and the project lead's three decisions (Dirichlet-multinomial default, `opal_data_weights()`, "Closes #246").
* Worker notes and draft: sandbox `claude/opal-milestone-1-246-data-driven-defaults` at e271ad2.
* Reviewer: a fresh session, report only (nothing pushed to the fork). R 4.6.2, packages from the lock (`shared/setup/install-r-opal.sh`).
* Scripts next to this file: `review2-data-weights-opakapaka.R` (hand check on a fit) and `review2-data-weights-terms.R` (objective terms, effective-n simulation).

**Counts:** blocking 0, should-fix 2, nit 5, design questions 2.

## Should-fix

### S1. `opal_data_weights()` does not sum to the objective when the initial-recruitment term or a lambda is in play (verified)

`R/opal-data-weights.R:60-61` (`total`) and `:118-122` (the recruitment, prior and penalty rows).

The engine's objective (`R/model.R:383-384`) is

```
lp_prior_w + lp_penalty_w + lp_rec_w + lp_init_rec_w + sum(lp_cpue_w) + sum(lp_lf_w) + sum(lp_wf_w)
```

`opal_data_weights()` sums `lp_prior`, `lp_penalty` and `lp_rec` **unweighted**, and leaves out `lp_init_rec(_w)` entirely. The shares still sum to 1, because they are divided by this same `total`. But both the `objective` attribute and the docs' claim ("the shares are of the objective, the sum of the weighted terms (invariant 6)") are wrong whenever:

* the model has initial recruitment deviations (`init_rdev_a`): the bundled `io_yft_parameters` has them, so this is not hypothetical;
* or `data$lambdas` sets `rec`, `prior`, `penalty` or `init_rec` to something other than 1.

Reproduction (`review2-data-weights-terms.R`, `opal_example_inputs("Dirichlet-multinomial")` as in the worker's test, `opal_fit(newton_steps = 2)`):

| case | objective | sum(w$nll) | difference |
|---|---|---|---|
| worker's test case | 309.231227 | 309.231227 | 0 |
| + `init_rdev_a = rep(0, n_age)` | 307.423373 | 307.054825 | -0.3685 (= `lp_init_rec_w`) |
| + `lambdas = list(rec = 2, prior = 0.5)` | 309.395567 | 309.240637 | -0.1549 |

The test (`test-config-biology.R`, last block) checks `sum(w$nll) == opt$objective` only on a model with neither, so it passes.

**Fix:** sum the seven `_w` terms of the report. Report `recruitment` from `lp_rec_w`, `prior` from `lp_prior_w` and `penalty` from `lp_penalty_w`, and add an `initial_recruitment` row from `lp_init_rec_w`; the likelihood table has that row too. Add the two cases above to the test, both checking `sum(w$nll)` against `opt$objective`.

### S2. Under the default preset, `weights()` writes a fixed theta, so it cannot restore the default it is presented as undoing (verified; the requested judgement)

`R/opal-verbs.R:736-746`, roxygen `:586-593`, spec 6.2 `weights()` row (`dev/CONFIG-SPEC.md:1129`).

The decision was: Dirichlet-multinomial by default, theta estimated per fleet from 1, normal(0, 2) prior on log theta, and `weights()` writes the prior when it adds dispersion rows. The worker gives the rows `weights()` adds the prior but leaves them fixed at 1, as #244 does. On `bio_data()`:

```
opal_config():                               length_comp_theta estimate TRUE,  prior lognormal 1 2
weights(, distribution = "multinomial") then
weights(, distribution = "dirichlet_multinomial"):  estimate FALSE, prior lognormal 1 2
```

I think this is not consistent with the decision, for three reasons:

* **Theta fixed at 1 gives an unusable weighting.** Under the DM, a sample of any size then counts as n·2/(n+1), i.e. **about 2 fish**. Under the default preset, `weights(distribution = "dirichlet_multinomial")` therefore silently down-weights every composition to almost nothing. That is the opposite of the self-weighting the decision chose the DM for.
* **The round trip breaks.** The new message `config_default_likelihood` says `weights(distribution = "multinomial")` restores the multinomial. A user who does that and then switches back with `weights(distribution = "dirichlet_multinomial")` does not get the default model back.
* **A prior on a fixed row only adds a constant** (1.61 per row, normal(0, 2) at 0) to `lp_prior`. That constant then shows up in `opal_data_weights()`'s prior row.

#244's "fixed" was 0.2.0's `get_map()`, which is the legacy preset's rule. Under the default preset, the default distribution is now estimated.

**Recommendation:** under the default preset, `weights()` writes the rows it adds as estimated, with the prior, the same rows `opal_config()` writes. Under the legacy preset it keeps them fixed with no prior, as now. Update the roxygen ("fixed at 1 by default" becomes per preset), spec 6.2's `weights()` row (which also does not mention the prior) and `test-opal-verbs.R`'s expected row. The weights() line of the DM default test then also checks `estimate`.

## Nits

* **N1** `R/opal-data-weights.R:113`: `theta_at_bound` uses a hard-coded |log theta| >= 9. The table's bounds are editable (`parameter_values(lower = , upper = )`), and the fit stores its bounds (`opal_fit()` checks them against `opt$par`). Read the bounds of `log_lf_tau`/`log_wf_tau` from the fit, as `opal_check()` does for at-bound parameters.
* **N2** Docs of `opal_data_weights()`: the effective n of the Dirichlet with concentration n·theta·p is **n·theta + 1**, not n·theta. A Monte Carlo check (n 60, theta 0.5) gives 31.0 against 30 and 31. The DM formula n(1 + theta)/(n + theta) is right: Monte Carlo 12.65-12.87 against 12.8 (n 60, theta 15), and it matches the engine (`alpha = pred * exp(log_lf_tau[f])`, `sum(pred) = 1`, size the integer n).
* **N3** Stale docs after the DM default:
  * `R/opal-config.R:201` (`@param preset`): "In this version both write the same tables otherwise". They no longer do: under the default preset the compositions are DM with dispersion rows, and default priors are written. On the merge with #242 the same sentence reads "both write the same tables, except that rows written as defaults have origin preset", equally stale.
  * `R/opal-verbs.R:590`: "The dispersion parameter is fixed at 1 by default" (see S2).
* **N4** `opal_data_weights()` counts samples that the likelihood skips in `n_obs` and the medians: samples of a fleet with `removal_switch_f != 0`, or whose integer n is 0 under the DM (the adapter reports one such Opakapaka-legacy sample, "skipped 1 observations"). It also uses the unrounded n where the DM uses the integer n. These are small; count only included samples, or say so in the docs.
* **N5** `notes.md` "Verification" (first round) still says "`dev/CONFIG-SPEC.md` merged cleanly with dd71442". It is qualified in the same bullet, so this is fine; nothing to do unless the notes are rewritten.

## Design questions (not blocking)

* **DQ1 (DESIGN §7, partitions).** The default writes one dispersion row per likelihood row (target and group), but the engine has one `log_lf_tau` per fishery. With sex-specific compositions (stage 11), the per-group rows would need a per-group theta in the engine, or an adapter rule. `opal_data_weights()` groups by engine fishery only. This is fine for stage 1a; record it for the partition stage.
* **DQ2 (§2, principle 3).** `opal_data_weights()` rebuilds the tape (`opal_rtmb(fit)`) to call `report()`. That is fine for a diagnostic. If #243's setup message for effective n lands, the two should share the per-fleet computation (the DM experiment recommended a setup diagnostic as well).

## Findings and decisions, checked one by one

| item | applied | evidence |
|---|---|---|
| S1 legacy origin | yes | under the legacy preset, `.opal_config_defaults()` relabels "default" to "preset" in `parameters` and `likelihood` after its rules. The test checks selectivity "preset", fecundity "preset", B0 "data", growth "user" and no dispersion rows. |
| S1 merge with #242 (ae6861b) | yes, as described | conflicts only in `R/opal-config.R` (roxygen; end of `opal_config()`) and the one `dev/CONFIG-SPEC.md` row. Resolved as the notes say (#242's loop, then `structure()` and `.opal_config_defaults()`; both spec rows), the full suite gives exactly the 3 expected #242 failures (`test-opal-legacy.R` :226, :229, :449). With the notes' patch applied, `test-opal-legacy.R` passes: 831 expectations, 0 failures. |
| S1 CONFIG-SPEC overlap | yes | recorded in the notes; trivial to resolve. |
| S2 `form()` priors | yes | `.opal_form_priors()` now wraps only the rows `form()` creates (`R/opal-verbs-form.R:441-445`). A row re-derived as a "reset" gets the default prior again, which is right for a reset. |
| S3 B0 not derived | yes | both branches (`no positive catch`; per-recruit not positive or not finite, with `!is.finite(pr$biomass)` added) give origin "default", init 1, no prior and the message `config_b0_not_derived`. `.opal_default_priors()` gives B0 a prior only with origin "data"/"user". No B0 row exists without `biology`, so nothing changes there. |
| N1, N2 wording | yes | spec 5.9, roxygen and the message: "prior types and SDs, centred on the starts (0.2.0 centres selectivity on 0)"; catchability bounds "scaled by its start". |
| N3 (min_age) not applied | **the worker is right** | `opal_model()` calls `get_growth()` without `min_age` (`R/model.R:118,130`), so the engine's growth ages are 1..n_age whatever `min_age` is, and `.validate_growth_values()` says so (`R/growth.R:362`). `.opal_growth_curve()` matches the engine. The first review's 6.00 cm was L1 at A1 = 0, not the engine's class 1. Passing `min_age` would part the curve from the engine. |
| N4, N5 | yes / notes | |
| DQ4 | yes | constant documented (code, roxygen, spec 5.9), "a multiple calibrated on the bundled models" and a "catch in numbers weighed at the unfished mean weight" note in the message; tested. |
| Decision 1 (DM default) | yes, except `weights()` (S2) | default preset only: every composition row DM, one dispersion row per fleet and type after the index observation rows, init 1, estimated, origin "default", prior lognormal(1, 2) (engine normal(0, 2) on log theta, tested). Message `config_default_likelihood` with id in spec 9.2 and 11. Legacy keeps the multinomial (tested). |
| Decision 2 (`opal_data_weights()`) | yes, except S1 | exported, NAMESPACE (+ print method), `_pkgdown.yml`, Rd, error id `weights_fit` in spec 9.2. |
| Decision 3 (PR text) | yes | "Closes #246" with the DM acceptance table and WCPO bigeye B reported as a fit problem. |

## Hand check of `opal_data_weights()` (Opakapaka A, defaults under DM, on the merge)

`review2-data-weights-opakapaka.R`: config from `opal_from_legacy()$data` plus `biology()` as in the first review, `.opal_adapter()`, `opal_fit(newton_steps = 5)`. The fit passes, with objective 1782.21921, the same as the worker's table and `dm-experiment.md`.

* Report terms at `opt$par`: lp_prior_w 40.56516, lp_penalty_w 0, lp_rec_w 43.77341, lp_init_rec_w 0, lp_cpue_w -108.42593, lp_lf_w 1806.30657, lp_wf_w 0. Their sum, `fn(par)`, `sum(w$nll)` and the `objective` attribute all equal 1782.21920982 (difference 1e-11). Opakapaka has no `init_rdev_a` and lambdas of 1, so S1 does not show here.
* Per fleet by hand, from `lp_lf_w`, `lf_n_fi` and `exp(log_lf_tau)`:

| fleet | nll | theta | median n | median n_eff | n_obs |
|---|---|---|---|---|---|
| fleet_1 | 1610.986 | 798.4 | 115.4 | 100.9 | 75 |
| fleet_3 | 195.320 | 17.66 | 60 | 14.42 | 7 |

  These match `opal_data_weights(fit, cfg)` and `dm-experiment.md` (798, 17.7, 101, 14.4).
* Fleet names: the engine's fishery f is `cfg$data$fleets$fleet[f]` (the adapter's fleet order), and the targets agree with the dispersion rows (`fleet_1`, `fleet_3`).
* Dispersion rows' bounds in the table are exp(±9) (0.000123 to 8103), so the hard-coded ±9 agrees with the defaults (N1 is about edited bounds only).

## Test integrity

* **Every new or changed test fails on c5fe40b**, run with ba6b8ab's three test files against c5fe40b's code:
  * `test-config-biology.R`: no-biology rows (1 failure), S1 (4), S2 (1), S3 (5), DM default (7 + error), `opal_data_weights()` (error).
  * `test-config-parameters.R`: the parameters rows (2) and likelihood rows (1).
  * `test-opal-verbs.R`: the `weights()` direct edit (1).
* **Full suite on ba6b8ab:** 9572 pass, 0 failures, 0 errors, 4 skipped, 32 warnings, as the notes report. All 32 warnings are from untouched tests, as in the first review.
* **Merge with ae6861b:** the 3 expected failures; 0 with the notes' patch to `test-opal-legacy.R`.
* **Loosened assertions:**
  * Existing tests that now start `weights()` from the multinomial are adjusted, not weakened: the direct-edit identity still holds, with the prior written in the expected row.
  * The no-prior check in `test-config-parameters.R` now excludes dispersion rows, which have their own explicit check.
  * #242's `:226` and `:229` become set-membership checks plus `!any(origin == "default")`, which still detects the S1 regression.
* **Leaks and skips:** no `options()`, env vars, `set.seed`, files or `setwd()` in the new tests. No new `skip_*()`.
* **Roxygen:** `roxygen2::roxygenise()` on ba6b8ab leaves the tree unchanged.

## Downstream and other checks

* No caller of `opal_config()` in `vignettes/`, `data-raw/`, `inst/` or the sandbox case studies, so the DM default changes no article or bundled fit. No engine, object, lifecycle or 0.2.2 file is touched, and `R/opal-legacy.R` is untouched.
* `opal_data_weights()` accepts `opal_obj`/`opal_fit` with `fit$opt$par`; bad input gives `weights_fit` (tested). It writes nothing.
* DM with small n: the adapter's integerisation skips samples whose integer n is 0, and the engine excludes them (N4 is only about the counts in the diagnostic).
* An edge case left for #243 (not a finding): a composition likelihood row with `use = FALSE` still gets an estimated theta, which only its prior then identifies (it stays at 1).
