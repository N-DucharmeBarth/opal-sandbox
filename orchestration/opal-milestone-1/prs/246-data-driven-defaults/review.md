# #246 data-driven defaults: pre-PR review

* Branch `246-data-driven-defaults` (fork) at **c5fe40b**, base `upstream/dev` 6e7878b (one commit, based on the base).
* Worker notes and draft: sandbox `claude/opal-milestone-1-246-data-driven-defaults` at 58c09ba.
* Reviewer: fresh session, report only (nothing pushed to the fork).
* R 4.6.2, packages from the lock (`shared/setup/install-r-opal.sh`).

**Counts:** blocking 0, should-fix 4, nit 5, design questions 6.

## Should-fix

### S1. The merge with #242's current head (ae6861b) breaks three #242 tests, and legacy-preset selectivity rows get origin "default" (verified)

`R/opal-config.R:290-300` after the merge; `R/config-defaults.R:153-185`.

The notes say the merge (made with `tmp-242-rebase` dd71442) conflicts only in `R/opal-config.R`. Against `242-legacy-preset` ae6861b:

* `dev/CONFIG-SPEC.md` also conflicts. The `verb_form_values` row is next to #242's new `verb_phase_table` row; the fix is trivial (keep #246's text and #242's new row).
* With the conflicts resolved as the notes say (the legacy origin loop, then `structure()`, then `.opal_config_defaults()`), full tests on the merge give **3 failures**, all in `test-opal-legacy.R`:
  * `:226`: `all(pre$parameters$origin == "preset")` fails. Under the legacy preset, #246's selectivity rows are written after #242's loop renames `"default"` to `"preset"`. Rows without compositions keep origin `"default"` (the probe shows all 12 selectivity rows as `"default"`), against #242's rule (spec 5.3: rows written as defaults have origin `"preset"` under the legacy preset). The catchability rows go from `"preset"` to `"data"`, which is intended.
  * `:229`: `all(def$parameters$origin == "default")` fails because of the new `"data"` origins, which are intended.
  * `:449`: `form(cfg, ..., "double_normal")` on the imported Opakapaka now starts from the compositions (`0.396 -4 -0.009 -2.156 -9 -9`), not 0.2.0's zeros. This is intended (#244's `form()` hook), but the #242 test hard-codes the old start.
* The `identical()` round trips of #242 still hold on the merge: the per-model import/adapter tests at `test-opal-legacy.R:45-123` pass, as do `opal_config(cfg)` identity and `.opal_adapter()` against the direct build for all four bundled models.

**Fix:** under the legacy preset, give the default-origin rows that `.opal_config_defaults()` writes origin `"preset"`. Either the relabelling loop runs after `.opal_config_defaults()`, or `.opal_config_selectivity()` takes the preset's origin. Whichever PR lands second updates the three #242 expectations: `"preset"`/`"default"`/`"data"` origins at `:226`/`:229`, and at `:449` the start from the data (or `expect_identical(out$parameters$par_sel[2, 5:6], c(-9, -9))` plus the data rule). Record the CONFIG-SPEC conflict in the notes.

### S2. `form()` on growth re-adds default priors to kept rows whose prior the user removed (verified)

`R/opal-verbs-form.R:421` (`rows <- list(keep)`), `:458` (`.opal_form_priors(cfg, out)`), `:470-473`.

`.opal_form_priors()` gives every row with `prior == "none"` a default prior, including the shared rows that `form()` keeps unchanged (`growth_L1`, `growth_L2`, `growth_k`, CVs). A user's explicit `priors(cfg, "growth_L1", prior = "none")` cannot be told apart from "no prior yet", so a later form change silently restores it. Reproduction on the branch (default preset, `bio_inputs()` of the new tests):

```r
cfg <- priors(cfg, "growth_L1", prior = "none")      # growth_L1 prior none
cfg <- form(cfg, "growth", form = "richards")        # growth_L1 prior lognormal, par1 30
```

The spec says the verbs write only the rows they own (#244), and `opal_config()` applies the priors once, so this is specific to `form()`.

**Fix:** apply `.opal_form_priors()` only to the rows `form()` creates, not to `keep`. Add a test: `priors(..., "none")`, then `form()`, and the prior stays `"none"`.

### S3. B0 silently stays at 1 when the catch rule cannot apply (verified)

`R/config-defaults.R:403-415`.

`.opal_config_biology()` writes `B0` with `init = 1`, origin `"data"`, estimated. `.opal_config_b0()` returns without a message, leaving that row unchanged, in either case:

* `.opal_annual_catch()` gives NULL: no catch rows in the calendar, or every annual total `<= 0`;
* `.opal_per_recruit()` gives NULL, or a non-positive or non-finite value.

The default preset then centres the B0 prior on 1 (lognormal SD 1). Reproduction: `bio_data()` with every catch value 0 gives B0 init 1, origin "data", prior lognormal par1 1, and no `config_default_derived` item for B0. Principle 3 asks for a message per default, and origin `"data"` is false here.

**Fix:** in that branch, say so (e.g. "B0 not derived: no positive catch; set it with `parameter_values()`") and give the row origin `"default"`. Better, skip the default prior on a B0 that was not derived. Add a test.

### S4. The PR text says "Closes #246", but the issue's acceptance is not met for WCPO bigeye (and io_yft B/C fail `opal_check()`)

`pr-draft.md` (sandbox) first line; notes, acceptance table.

The issue's acceptance reads: for each bundled model, `opal_config()` from observations plus biology gives a finite objective and gradient, **and the fit converges without hand-tuning**. The worker reports this honestly: `opal_baseline`/`wcpo_bet` pass in no variant, and io_yft with the bundled double-normal forms fails the check. Closing the issue on merge would hide that.

**Fix (user decision):** either "Part of #246" plus a follow-up issue (composition weighting default and `n_cap`, KKT acceptance in `opal_check()`, double-normal width bounds; the notes' open questions 1-2), or the user explicitly accepts the partial acceptance and the PR text says so. See "Acceptance" below for my reading of the results.

## Nits

* **N1** `dev/CONFIG-SPEC.md:832` says "Bounds are 0.2.0's (above) under both presets". Catchability bounds are 0.001-10 **times the start** under both presets (`R/config-defaults.R:133-137`), so under the legacy preset `opal_config()` no longer writes 0.2.0's 0.001-10. The accepted Q4 covers data starts, and the bounds go with them, but the sentence is wrong. Say "except catchability, scaled by its start".
* **N2** Docs and messages call the default priors "opal 0.2.0's priors (`get_priors()`) centred on the starting values". For selectivity, 0.2.0 centres `par_sel` on **0** (`R/priors.R:24-25`), not on the start. U5 as revised asks for centring on the starts, so the behaviour is as decided, but the text should say "0.2.0's types and SDs, centred on the starts" (roxygen in `R/config-parameters.R`, spec 5.9 and the `config_default_priors` message). 0.2.0's `log_lf_tau` normal(0, 2) has no counterpart; the notes' open question 5 covers it.
* **N3** `R/config-biology.R:495-510`: `.opal_growth_curve()` calls `get_growth()` without `min_age`, so the curve is always at engine ages 1..n_age (min_age = dt). That is right for every `opal_config()` (which fixes `min_age = dt`). On a legacy import with `min_age = 0` (Opakapaka), `.opal_config_growth_curve()` is shifted by one class against the engine (class 1: 19.22 cm against the engine's 6.00). Today's callers index the curve by engine age, so the results are still right: the age-selectivity start from `form()` on the imported Opakapaka puts 50% at engine age 2.997, as intended. But `A1 = 0` is clamped to age 1 in `.opal_form_reference_lengths()` (the M1 SDs under cessation after `form()`), and any caller that indexes by class will be off. Pass `min_age = .opal_setting(cfg, "min_age") / dt` through.
* **N4** `tests/testthat/test-opal-verbs.R:32-41`: the S4 "equal the direct edit" tests now build their expected rows with `with_selectivity()`, which calls the code under test (`.opal_selectivity_rows()`, `.opal_form_priors()`). These tests no longer check start values independently. The explicit slot checks added beside them (estimate, lower, slots 5-6) and the rule tests in `test-config-biology.R` cover the values, so this is acceptable. Keep the explicit checks if the helper is reused.
* **N5** `notes.md`: the claim "`dev/CONFIG-SPEC.md` merged cleanly" is true only for dd71442 (see S1).

## Design questions (not blocking)

* **DQ1 (DESIGN §7, pools).** `.opal_config_b0()` gives **every** stock-recruit version the whole-stock B0, from all fleets' largest annual catch and the `"base"` biology. With several pools the total unfished biomass is multiplied by the number of pools. `opal_config()` writes one pool today, so this cannot happen yet. A per-pool share (e.g. by the pool's recruitment fraction) would fit §7.
* **DQ2 (§7, partitions).** `.opal_config_growth_curve()` returns NULL unless exactly one growth version is mapped (`R/config-defaults.R:295`), and `.opal_per_recruit()` reads rows by parameter name across versions. With sex-specific growth (stage 11), the age-selectivity starts and B0 would silently not be derived. The spec text promises "per growth version"; the code is single-version for now.
* **DQ3 (R6, form registry).** New code still hard-codes six slots: `index = 1:6` in `.opal_selectivity_rows()` (`R/config-defaults.R:217`), and the length-6 `init` vectors in `.opal_selectivity_start()`. These are the same as `.opal_selectivity_forms`, so they move together into the registry. A spline form with k nodes will need the slot count from the registry.
* **DQ4.** The B0 multiple (20) is a package constant calibrated on two models (fitted ratios 18.6 and 9.7). Should it be documented as a tunable (an argument or setting) and reported in the message, as it is now? Also, catch in numbers is weighted at the unfished mean weight, which overstates the weight of typically younger catch. That is conservative in the same direction as the multiple, but worth a sentence in the rule's docs.
* **DQ5 (D5).** The catchability start is in today's centred unit (accepted Q3). Follow-up issue 19 must rewrite both the start and the scaled bounds; spec 5.9 says so.
* **DQ6.** The worker's open questions 1-2 (an `n_cap` default for composition weighting; KKT acceptance or wider double-normal width bounds) are user decisions and gate S4.

## Acceptance (reproduced and judged)

On a local merge of c5fe40b with `242-legacy-preset` ae6861b (conflicts resolved as in S1), through `.opal_adapter()`, `opal_obj()` and `opal_fit(newton_steps = 5)`, plus up to three refinement passes (quickstart). Scripts: `review-acceptance-opakapaka.R` and `review-acceptance-io-yft.R` next to this file.

| model | run | start finite | passes | objective | max gr | B0 | lp_prior |
|---|---|---|---|---|---|---|---|
| opakapaka | A: defaults | TRUE | TRUE | 1839.63 | 7.2e-12 | 4062 | 30.7 |
| io_yft | A: defaults (dt 0.25) | TRUE | TRUE | 12240.72 | 6.2e-11 | 3.249e6 | 167.8 |

Both rows match the worker's table (objective, B0 and lp_prior to the digits shown).

* Opakapaka: biology from `opaka_quickstart_inputs()`, with maturity and fecundity at length. The index `sd_log` is set to sqrt(se^2 + 0.1^2), as the notes say.
* io_yft: biology from the legacy import's table rows (M, maturity, fecundity and sex ratio at age, growth L1 22, L2 145, k 0.455/yr, A1 0.25, A2 7). io_yft needs `dt = 0.25`: with the default dt = 1, the adapter stops with "Long composition edges must be finite, increasing and contiguous" (quarterly samples collapse into one year). The notes should say which dt the acceptance used.

**Reading of the other rows (not rerun):**

* **io_yft B/C** (C2's double-normal forms): the KKT reading is fair. The projected gradient is 6e-9 and 2e-11, and the only large raw gradient component is a selectivity width at its ±7 bound. So the fit is a constrained optimum, and `opal_check()` rejects it on the raw gradient alone.
  * It is not close to the bundled fit: B0 6.9-7.3e6 against 4.1e6, and end depletion 0.46 against 0.33. The bound-limited width plausibly drives this.
  * "Converges" is true only in the KKT sense. The comparison with C2 is not like for like (17 against 20 fleets, priors, min_age), as the notes say.
* **WCPO bigeye** (`opal_baseline_data`): not met.
  * Run A is not a fit: max gradient 8.8e4, end depletion 1.88, minimum 0.008.
  * Run B converges only in the KKT sense, with 14 selectivity slots at bounds.
  * The bundled REF failing as well (B0 at its upper bound) shows that this route cannot validate the bigeye model. That route is the adapter with large composition sample sizes and the 0.2.0 weight grid. The defaults are not obviously at fault.
  * The `n_cap = 50` diagnostic is informative but is a modelling choice, rightly not made a default here.
  * Substituting `opal_baseline_data` for `wcpo_bet` (whose bundled list has no compositions) is reasonable and stated.

## Checked and clean

* **Tests:** full suite on c5fe40b: 0 failures, 32 warnings, all from untouched tests (prep-wf, schemes, portable fit), as reported. On the merge: only the 3 failures of S1.
* **Roxygen:** `roxygen2::roxygenise()` on c5fe40b leaves the tree unchanged (Rd and NAMESPACE in sync). `biology` is in `_pkgdown.yml`. NEWS.md is untouched; the entry is in the draft.
* **Each rule has a documented, message-producing default, and each message id is triggered by a test:** `config_biology_missing`, `config_biology`, `config_biology_default` (n_age, grid, fecundity, sex ratio, growth SDs, cessation start), `config_default_derived` (selectivity own/pooled, catchability, B0), `config_default_priors`, and the `opal_config(biology = list())` error. All are listed in spec 9.2 and 11.
* **Priors against 0.2.0 `get_priors()`:** B0 1, q 1.5, selectivity 2, L1 0.1, L2 0.2, k and k_mult 0.3, Richards b 0.5 normal, L0 0.1, rmax 0.3, k_gc 0.5, t50 2 steps as `2 * dt` years normal, CV and SD 0.3. All match. R11 holds: values in table units, lognormal = median plus SD of the log, applied on the row's transform. A test checks the engine translation for B0. The legacy preset writes none (tested).
* **Units:**
  * B0: catch in a mass unit is converted to model biomass units; catch in numbers or a count unit is weighted at the unfished mean weight (tested with "1000s"). Per recruit, R0 = biomass / biomass per recruit and B0 = R0 x spawning per recruit (kg per fish x count units = model biomass units; message in tonnes as tested).
  * Weight compositions: bins are converted to `mass_units`, then to lengths through `(w/a)^(1/b)` with table-unit a and b (tested: equal to the length start within 5%). Without length-weight rows they are skipped.
* **Composition edge cases:** opal_data guarantees finite, increasing edges with `upper > lower` and positive index values, so the `overlap / (upper - lower)` and `log(value)` steps are safe. Empty samples are dropped by `opal_data()`.
* **No engine change:** no file under the model, likelihood, object or lifecycle code is touched. 0.2.2 files and `R/opal-legacy.R` are untouched as briefed, and every bundled fit is unchanged.
* **Selectivity and catchability rows without `biology`:** a configuration without biology stays valid and round-trips (`opal_config(cfg)` identical; `.opal_check_structure()` silent).
