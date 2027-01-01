# Code Review: `catchability_unit` (`4baf5353..9c4168d6`, issue #302)

**Environment:** R 4.6.2 on Windows; `devtools::test(filter = "catchability|setup-catalogue|engine-walk|compare|init-from|names-v7")` passed (`[ FAIL 0 | WARN 0 | SKIP 0 | PASS 1584 ]`), and `git status` on `opal-review-302` remains clean.

---

## Blocking

### 1. `setting(cfg, "catchability_unit", ...)` corrupts valid `share`-labelled catchability rows so `opal_setup()` rejects the result
- **Where:** `R/config-catchability.R:154-170`, `R/config-catchability.R:196-208`, `R/config-catchability.R:216-227`
- **Status:** Verified (reproduced in R 4.6.2)
- **Failing input & what happens:**
  Two failure modes occur when two catchability versions of indices with different scales are tied by `parameters$share` (e.g. an `opal_from_legacy()` import with shared `map$log_cpue_q`, or user tables):
  1. **Mixed `by_rule` across one `share` label:** Build a two-index config (`"early"` with values `c(1.3, 1.1, 0.9)`, `"late"` with `c(0.8, 1.0)`), copy `"early"`'s row (`init`, `lower`, `upper`, `prior_par1`, `prior_par2`) onto `"late"`, and set `share = "one"` on both. `opal_setup(cfg, engine = "event_walk")` succeeds before conversion. Calling `out <- setting(cfg, "catchability_unit", "uncentred")` evaluates `.opal_start_by_rule()` per version against `.opal_index_scale()`: `by_rule` is `TRUE` for `"early"` (shifted by `-unfished`, giving `init = 0.001360`) and `FALSE` for `"late"` (shifted by `-centre`, the fished stock, giving `init = 0.001537`). Their `init`, `lower`, `upper`, and `prior_par1` diverge, and `opal_setup(out, engine = "event_walk")` aborts with `opal_setup_share_conflict` (`Parameter 'catchability' elements sharing 'one' differ in bounds`, plus differing priors).
  2. **Mixed `default$prior` across one `share` label:** Take the same `cfg`, set `parameter_values(cfg, "catchability", lower = 0, upper = Inf)`, and move `init` to `0.95` (as after `init_from()`). `opal_setup(cfg, engine = "event_walk")` succeeds. Calling `out <- setting(cfg, "catchability_unit", "uncentred")` checks `.opal_start_by_rule(cfg, p$prior_par1, centres)` per version in `.opal_default_catchability()`, updating `prior_par2` to `5` on `"early"` while leaving `1.5` on `"late"`. `opal_setup(out, engine = "event_walk")` aborts with `opal_setup_share_conflict` (`The rows sharing 'one' are one estimated parameter, but their priors differ`).
- **Suggested fix:** Group versions by their shared parameter identity (`ifelse(is.na(share), .opal_key("version", version), .opal_key("share", share))`) when evaluating `.opal_start_by_rule()` and `.opal_default_catchability()` (using the observation-weighted mean `level` in `.opal_version_centres()`), so every row sharing a `share` label receives the same `by_rule`, shift, `upper`, and `prior_par2`.

### 2. The 3-line `init_from()` conversion advice corrupts priors and bounds on uncentred `q`, and errors when `cfg`'s pre-`init_from()` stock is collapsed or incomplete
- **Where:** `R/init-from-names.R:59-67`, `R/init-from-names.R:87-96`
- **Status:** Verified (reproduced in R 4.6.2)
- **Failing input & what happens:**
  For both a `0.2.0` fit with `index_hyperstability != 1` and a bare parameter list / unconfigured fit, `init_from()` advises:
  ```r
  cfg <- setting(cfg, "catchability_unit", "centred")
  cfg <- init_from(cfg, fit)
  cfg <- setting(cfg, "catchability_unit", "uncentred")
  ```
  1. **Corrupts user (and default) priors and bounds:** Take an `"uncentred"` `cfg` with starting `B0 = 2000` and an informative user prior `priors(cfg, "catchability", prior = "lognormal", par1 = 0.005, par2 = 0.3)` (and `old_fit` from `engine = "0.2.0"` with `omega = 0.6` and fitted `B0 ~ 660`). Running the three advised calls multiplies `prior_par1` (and bounds) by `exp(centre)` at `B0 = 2000`, replaces `B0` with `~660` in `init_from()`, and divides `prior_par1` (and bounds) by `exp(centre)` at `B0 ~ 660` — silently moving the user's prior median on uncentred `q` from `0.005` to `0.01787` (`3.57x`) and bounds from `[1.25e-7, 12.5]` to `[4.47e-7, 44.7]`. Even for the default prior (`SD = 5`), this violates `?setting` (*"After `init_from()` the centre of a default prior stays where it was, in either unit"*).
  2. **Fails on the first line when `cfg` has poor/incomplete starts before `init_from()`:** Take the same `"uncentred"` `cfg` on an index in years `4:5` with pre-`init_from()` `B0 = 150` (the very situation where a user calls `init_from()` to get viable starting values). Line 1 (`setting(cfg, "catchability_unit", "centred")`) aborts with `opal_verb_catchability_unit` (`the catches leave almost nothing of the stock ... 0.00034 of the unfished one`) trying to convert `cfg`'s old `q` before `init_from()` can replace `B0` and `q`.
- **Suggested fix:** Note that `0.2.0`'s `log_cpue_q` has the exact same meaning as `event_walk`'s `log_cpue_q` under `catchability_unit = "centred"` even when `omega != 1` (since `(1 - omega) * log(V0)` is constant per index and cancels in centring). In `init_from()`, after placing all non-`catchability` values from `fit` into `cfg` (both in `.opal_init_by_name()` for `0.2.0` hyperstability fits and in the positional path when `cfg` can be set up on `event_walk`), compute `.opal_start_centres(cfg)$centre` at those placed parameters and convert `init` of `catchability` directly (`q_uncentred = q_centred * exp(-centre)`), leaving `lower`, `upper`, and `prior_*` untouched.

### 3. `?opal_config` (and `ENGINE-SPEC` R41) falsely states `"centred"` and `"uncentred"` give the same fit with one estimated `q` per index, omitting random-effect (Laplace) models
- **Where:** `R/opal-config.R:247-252`, `man/opal_config.Rd:191-196`, `dev/ENGINE-SPEC.md:1661-1663`
- **Status:** Verified (reproduced in R 4.6.2)
- **Failing input & what happens:**
  `?opal_config` tells assessment scientists:
  > *"With one estimated value for each index, both give the same fit but for the prior on it and for bounds that are reached. ... So change it when catchability is known, when indices share it or when a prior on it is meant."*

  Fit `cfg <- s301_random(s301_free(s301_config(rec_lambda = 1), c("B0", "catchability", "recruitment_deviation")))` (one index, one free `q`, `prior = "none"`, wide inactive bounds, `recruitment_deviation` integrated out via Laplace) under `"centred"` and `"uncentred"`:
  - At any fixed `(B0, q, rdev)`, the joint NLL is identical (`diff = 0`).
  - However, the Laplace marginal NLL differs by `0.180` (`0.5 * log|det H_uu|` differs by `0.197` at the `"centred"` optimum), and estimated `B0` changes from `1692.35` (`"centred"`) to `1709.06` (`"uncentred"`, `+0.99%`).
  - Under `"centred"`, `centre = log(mean(V(u)))` depends on the integrated random effects `u`, so holding `log_cpue_q` fixed in the outer optimisation integrates over `u` as if survey catchability rescaled inversely with `mean(V(u))` in every recruitment draw.
- **Suggested fix:** Qualify the statement in `?opal_config` and `dev/ENGINE-SPEC.md` R41: equality holds for penalised (fixed-effect) fits (with one free `q` per index and catchability block/season), whereas in random-effect (Laplace) fits `"centred"` and `"uncentred"` are different marginal models and `"uncentred"` should be used so `q` does not float with the random effects inside the integral.

---

## Should-fix

### 4. `.opal_index_scale()` ignores `version_map` steps/groups, producing wrong starts and immediate `setup_catchability_start` messages for `by_blocks()` and `by_seasons()`
- **Where:** `R/config-defaults.R:248-259`, called from `R/config-catchability.R:220` and `R/opal-verbs-form.R:390`
- **Status:** Verified (reproduced in R 4.6.2)
- **Failing input & what happens:**
  Build `cfg` from `opal_config()` on an index with `value = c(100, 100, 100, 0.01, 0.01)` in years `2001:2005`, split catchability with `cfg <- vary(cfg, "catchability", "cpue", by_blocks(2004))`, and run `out <- setting(cfg, "catchability_unit", "uncentred")` (or even reset explicitly with `out <- form(out, "catchability", "cpue", "estimated")`). Because `.opal_index_scale(cfg, version)` averages *all* in-calendar rows of `targets` without checking which steps map to `version`, both `cpue_2001` and `cpue_2004` get `init = 0.00314` instead of `0.125` and `1.25e-5`. Calling `opal_setup(out, engine = "event_walk")` immediately emits `setup_catchability_start` (*"B0 or another start may have been changed after catchability was calculated"*) right after `form()` calculated it; with wider block shifts (e.g. `1000` vs `0.001`), the default bounds `[0.001, 1000] * init` exclude the block's true `q`.
- **Suggested fix:** Filter `ind` in `.opal_index_scale(cfg, version)` to observations whose `(target, step)` resolves to `version` via `.opal_version_lookup(cfg, "catchability", target)` (or use `exp(of_version$level)` from `.opal_catchability_centres()`).

### 5. Unconverted catchability rows (no observations in use) still have `upper` and `prior_par2` mutated, and 0-observation conversion prints a malformed message
- **Where:** `R/config-catchability.R:201-208`, `R/config-catchability.R:288-304`
- **Status:** Verified (reproduced in R 4.6.2)
- **Failing input & what happens:**
  Build `cfg` from `opal_config()` where `indices` has rows only in `1998:1999` and `first_year = 2001, last_year = 2005` (or an `opal_config()` with `vary(..., by_blocks(2004))` and index observations only in `2001:2003`), then call `setting(cfg, "catchability_unit", "uncentred")`:
  1. `.opal_inform_catchability_unit()` says `"Not converted, because no observation uses it: 'cpue'."` and leaves `init = 1` and `prior_par1 = 1` unconverted, **but** lines 206-207 apply `default$upper` and `default$prior` to all rows, changing `upper` from `10` to `1000` and `prior_par2` from `1.5` to `5` (which alters the prior penalty on an empty block in the objective).
  2. When `nrow(of_version) == 0L` (all index rows outside calendar), the message prints a dangling empty colon: `setting(): catchability is now the index over the vulnerable stock ("uncentred"): . Bounds and...`.
- **Suggested fix:** Restrict `default$upper`, `default$prior`, and `default$other` to rows that were actually shifted (`!is.na(by)` in `.opal_shift_catchability()`), and omit `: %s` in `.opal_inform_catchability_unit()` when `nrow(of_version) == 0L`.

### 6. `init_from()` aborts with `opal_catchability_no_index` on a configured `0.2.0` fit whose index rows were outside the calendar
- **Where:** `R/init-from-names.R:76-85`
- **Status:** Verified (reproduced in R 4.6.2)
- **Failing input & what happens:**
  Create `cfg` with index rows in `1998:1999` and calendar `2001:2005`, fit (or attach) on `engine = "0.2.0"` (`cpue_data` has 0 rows, `log_cpue_q` is still in `fit$fit$parameters`), and pass `fit` to `init_from(target_uncentred, fit)`. Because `fit` has configuration names, `.opal_init_check_catchability()` passes, and `.opal_centres_by_name()` calls `opal_catchability(fit)` which aborts with `opal_catchability_no_index: opal_catchability(): the model has no index rows (cpue_data is empty)`. A `v7` fit in the identical case succeeds and keeps `target`'s `init` (`init_from_no_values`).
- **Suggested fix:** In `.opal_centres_by_name()`, return `data.frame(version = character(), rows = integer(), centre = numeric())` when `NROW(.opal_data_of(fit)$cpue_data) == 0L`.

### 7. `opal_compare()` reports `differs = NA` when comparing `"centred"` and `"uncentred"` fits whose priors on `catchability` have the same numbers
- **Where:** `R/objective-terms.R:91-97`, `R/init-from-names.R:153-157`
- **Status:** Verified (reproduced in R 4.6.2)
- **Failing input & what happens:**
  Fit `cfg_a` (`catchability_unit = "centred"`, `priors("catchability", prior = "lognormal", par1 = 1, par2 = 1.5)`) and `cfg_b` (`catchability_unit = "uncentred"`, `priors("catchability", prior = "lognormal", par1 = 1, par2 = 1.5)`). `opal_compare(a = fit_a, b = fit_b, what = c("fit", "objective"))` reports `delta = 6.162`, `prior = 1.324` vs `7.343`, `comparable = TRUE`, and `differs = NA` (with no `opal_compare_objective` note), because `.opal_prior_of()` keys priors by `.opal_element_key(e)`, which omits `e$unit`.
- **Suggested fix:** Append `e$unit` to the key returned by `.opal_prior_of()` (leaving `.opal_element_key()` unchanged so `init_from()` still matches across units).

### 8. `setup_catchability_start` prints duplicate version names and no-op advice that loops when one `q` serves indices (or tied blocks) differing by >10x
- **Where:** `R/config-catchability.R:366-403`
- **Status:** Verified (reproduced in R 4.6.2)
- **Failing input & what happens:**
  Mirror `"late"` (`0.01`) onto `"early"` (`100`) with `vary(cfg, "catchability", "late", by_mirror("early"))`, reset with `form()`, and convert with `setting(cfg, "catchability_unit", "uncentred")`. `opal_setup(cfg, engine = "event_walk")` emits `setup_catchability_start` naming `early` twice (`"early starts at 0.00314 ... the level is 0.125 to 0.131 and early starts at 0.00314 ... the level is 1.25e-05 to 1.58e-05"`) and recommends `cfg <- parameter_values(cfg, "catchability", version = "early", init = 0.00314, lower = 3.14e-06, upper = 3.14)` — the exact values already in `cfg`. Running the advised call and calling `opal_setup()` again emits the identical `setup_catchability_start` message.
- **Suggested fix:** Check `far` per shared catchability parameter against the observation-weighted mean level (or `[min(low), max(high)]` across the group) so a parameter already at the advised compromise start does not re-trigger `setup_catchability_start`.

### 9. `.opal_catchability_unit_text("centred")` describes centred `q` as *"the index over the mean of its predictions"*
- **Where:** `R/config-catchability.R:306-309`, `dev/CONFIG-SPEC.md:2862`, `dev/CONFIG-SPEC.md:2940`
- **Status:** Verified
- **Failing input & what happens:**
  Under `"centred"`, $\hat{I}_i = q_{\text{cen}} \cdot (V_i / \bar{V})$, so $\frac{1}{n}\sum_i \hat{I}_i = q_{\text{cen}}$. For an index around `500`, $q_{\text{cen}} \approx 500$ (the mean prediction, i.e., the index divided by the vulnerable stock *relative to its mean*), whereas *"the index over the mean of its predictions"* is $I_i / \bar{\hat{I}} \approx 1$. Converting to `"centred"` prints: `setting(): catchability is now the index over the mean of its predictions ("centred"): cpue 500 (was 1.786).`
- **Suggested fix:** Use `"the index over the vulnerable stock relative to its mean"` (or `"the mean prediction of the index"`), matching `?opal_catchability`.

### 10. `.opal_migrate_config()` throws an unclassed internal error on a malformed format-2 `settings` table before `opal_setup()`'s format check runs
- **Where:** `R/opal-setup.R:109`, `R/config-catchability.R:436-456`
- **Status:** Verified (reproduced in R 4.6.2)
- **Failing input & what happens:**
  On `bad <- s301_config(); bad$settings <- data.frame(setting = "config_format", value = I(list(2L)))` (missing `target`), `opal_setup(bad)` calls `.opal_migrate_config()` first in `phase("format")` and fails inside `.opal_set_settings()` with `simpleError: internal: a table of 2 rows has columns of other lengths`, instead of reaching `.opal_setup_check_format()` to report a classed `opal_setup_format` error (as `config_format = 3L` does).
- **Suggested fix:** Add `if (!.opal_setup_table_ok(cfg$settings, c("setting", "target", "value")) || !is.list(cfg$settings$value)) return(cfg)` at the top of `.opal_migrate_config()`.

### 11. `setup_catchability_centred` ignores catchability shared across indices via `parameters$share`
- **Where:** `R/opal-setup.R:2467-2476`
- **Status:** Verified (reproduced in R 4.6.2)
- **Failing input & what happens:**
  Two indices `"early"` and `"late"` with their own `catchability` versions and `parameters$share = "one"` under `catchability_unit = "centred"` produce **0** `setup_catchability_centred` messages in `opal_setup()`, because `.opal_setup_message_catchability()` checks only `tapply(vm$target, vm$version, ...)`, ignoring `q$share`.
- **Suggested fix:** Group `vm$target` by `ifelse(is.na(label), .opal_key("version", vm$version), .opal_key("share", label))`, as `.opal_mixed_catchability()` does.

### 12. `opal_config()` without `biology` (when preset is `"uncentred"`) emits a contradictory `config_default_derived` message with `origin = "data"`, and `catchability_start_unknown` prints a no-op `form()` call when a version has no observations
- **Where:** `R/config-defaults.R:235-244`, `R/config-catchability.R:326-351`
- **Status:** Verified (reproduced in R 4.6.2)
- **Failing input & what happens:**
  1. With `.opal_preset_catchability_unit = c(default = "uncentred", legacy = "centred")`, `opal_config(d)` (no `biology`, `indices$value = 500`) first sets `origin = "data"` in `.opal_config_catchability()`, then `.opal_uncentred_start()` fails to compute unfished stock, resets `init = 1`, and emits `catchability_start_unknown` — **without** resetting `origin` to `"default"`. `.opal_config_uncentred()` then sees `origin == "data"` and immediately emits `Defaults derived from the data: catchability cpue 1 (the level of the index over the unfished vulnerable stock at the starting values; bounds 0.001 to 1000 times it)`.
  2. When `reason` is `NULL` (`"and no observation uses it"`, e.g. an empty block `cpue_2004` in a complete model), `catchability_start_unknown` still appends `"When the model is complete, calculate it with cfg <- form(cfg, \"catchability\", \"cpue\", \"estimated\")"` — the exact call that just ran, which cannot compute a start without data and resets sibling blocks' priors/bounds.
- **Suggested fix:** Reset `origin` to `"default"` on `none` rows in `.opal_uncentred_start()` when `origin == "data"`, and include the `"When the model is complete, calculate it with ..."` sentence only when `!is.null(reason)`.

---

## Nit

### 13. 4-digit rounding in `setup_catchability_start` advice breaks default-bound detection (`1e-6` tolerance) on a later conversion back to `"centred"`
- **Where:** `R/config-catchability.R:158`, `R/config-catchability.R:226`, `R/config-catchability.R:398-401`
- **Status:** Verified (reproduced in R 4.6.2)
- **Failing input & what happens:**
  Take an `"uncentred"` config with `prior = "none"` (or a user prior), multiply `B0` by `20`, run `setup_catchability_start`'s advised `parameter_values()` call (which rounds `start`, `lower`, `upper` with `signif(..., 4)` — up to `5e-4` relative error), fit, call `init_from()`, and convert back with `setting(cfg, "catchability_unit", "centred")`. Because `.opal_start_by_rule()` checks `abs(value / rule - 1) < 1e-6`, `is_start` is `FALSE` and `upper / lower` stays `1e6` instead of `1e4`.
- **Suggested fix:** Use `signif(..., 7)` in `.opal_catchability_start_calls()`.

### 14. `?setting` misstates when `"centred"` -> `"uncentred"` converts at the fished starting values, with an ambiguous pronoun
- **Where:** `R/opal-verbs.R:1426-1431`, `man/setting.Rd:38-43`
- **Status:** Verified
- **Failing input & what happens:**
  `?setting` says: *"A start that opal calculated becomes that of the new unit, unless B0 or another start was changed since; it, and a value that you or a fit gave, is converted at the starting values of the model"*. Under `"centred"`, the default start depends only on the index values (`.opal_index_scale()`), so changing `B0` before `setting(cfg, "catchability_unit", "uncentred")` still converts via `unfished`, not the fished starting values; only `"uncentred"` -> `"centred"` notices a changed `B0`. Also `"it"` grammatically points to `"B0 or another start"`.
- **Suggested fix:** Clarify that an `"uncentred"` default start after `B0`/biology/selectivity changed (which no longer matches the unfished rule), like any user- or fit-supplied value, is converted at the starting values.

### 15. `test-catchability-unit.R` masks regressions by stripping default priors/bounds via `s301_config()`, and omits the bundled-model checks added to `ENGINE-SPEC` §12
- **Where:** `tests/testthat/test-catchability-unit.R:418-466`, `tests/testthat/test-catchability-unit.R:516-530`, `tests/testthat/test-catchability-unit.R:591-596`, `dev/ENGINE-SPEC.md:1998`
- **Status:** Verified
- **Failing input & what happens:**
  1. `s301_config()` sets `init = 1, lower = 1e-4, upper = 1e4, prior = "none"`. Consequently, line 529 (`expect_identical(cu_rows(out)$init[2], ...)`) passes even though `upper` and `prior_par2` are mutated on default `opal_config()` rows (Finding 5); line 592 muffles the false `config_default_derived` message (Finding 12); and lines 427 and 762 (`cu_run_advice`) pass only because `prior = "none"` and `B0` equals the fit's `B0` (Finding 2).
  2. `dev/ENGINE-SPEC.md:1998` ("Tests that define done" for `#302`) was edited in this diff to require *"default starts within a factor of 3 of the fitted q on the bundled models; the prior with SD 5 on real models with several indices: B0 with and without it (R38)"*, but no test in `tests/testthat/` exercises any bundled model under `catchability_unit = "uncentred"`.
- **Suggested fix:** Check the full parameter row on default-preset `opal_config()` fixtures in those tests, check `origin` and `config_default_derived` in the no-biology test, and add a `skip_on_cran()` test on the bundled models for R38.

### 16. Repeated `(version, share)` grouping and weighted-mean logic across three helpers in `R/config-catchability.R`
- **Where:** `R/config-catchability.R:120-130`, `R/config-catchability.R:231-237`, `R/config-catchability.R:389-396`
- **Status:** Verified (simplification)
- **What happens & suggested fix:** `.opal_version_centres()`, `.opal_mixed_catchability()`, and `.opal_catchability_start_calls()` each build `ifelse(is.na(label), .opal_key("version", ...), .opal_key("share", label))` and weighted `tapply` sums separately. Extracting a 3-line `.opal_catchability_group(version, q)` helper and including `"level"` in `.opal_version_centres()`'s `intersect(c("centre", "unfished", "level"), names(centres))` loop lets `.opal_catchability_start_calls()` read `of_version$level - of_version$unfished` directly without a second `tapply`, while resolving Findings 1, 4, and 11 in one place.

### 17. `paste(deparse(fixed), collapse = "")` leaves indentation spaces when `fixed` wraps past 60 characters
- **Where:** `R/config-catchability.R:272`, `R/opal-setup.R:2485`
- **Status:** Plausible (trivial base-R `deparse()` behavior for 4+ long version names)
- **Suggested fix:** Use `deparse1(fixed)` or `sprintf("c(%s)", paste(.opal_quote(fixed), collapse = ", "))`.

---

## Design Questions

1. **Setup diagnostic for `random = TRUE` with `catchability_unit = "centred"` (`DESIGN.md` §5.6, `ENGINE-SPEC` §6):**
   Because `"centred"` divides predictions by `mean(V(u))` on the AD tape, integrating random recruitment or initial-age deviations out by Laplace couples every step's state through the series mean and changes the marginal likelihood and `B0` relative to `"uncentred"` (Finding 3). Should `opal_setup()` emit an informational message (analogous to `setup_catchability_centred`) when `any(cfg$parameters$random)` and `catchability_unit == "centred"`?
2. **Forward compatibility with `group` offsets on `catchability` (`DESIGN.md` §7, `CONFIG-SPEC` §5.9 R7):**
   `R/config-catchability.R` matches `catchability` rows in `cfg$parameters` by `(parameter, version)` (`lines 137, 198, 220, 369`). `CONFIG-SPEC` §5.9 R7 reserves `group != "all"` rows within a version as additive offsets on the estimation scale; if `catchability` ever uses group offsets (rather than separate versions via `by_partitions()`), matching `(parameter, version)` alone or multiplying offset rows by `exp(shift)` would not hold. Filtering `p$group == .opal_default_group` keeps R7 open at negligible cost.
3. **`V0` at start of step 1 vs observation `fraction` within the step (`DESIGN.md` §5.2, `ENGINE-SPEC` R37 & R42):**
   `.opal_vulnerable_unfished()` computes `V0` from `R0 * unfished_per_recruit` at `fraction = 0` of step 1, matching R37 literally. For an index observed mid-step (e.g. `fraction = 0.5` in a seasonal model under R42, or stage 6 observation fractions), natural mortality `exp(-M * fraction)` reduces unfished numbers within the step, so at zero catch with `omega != 1` the walk's `V` at `fraction = 0.5` differs from `V0` by `exp(-0.5 * M)`. Confirming that `fraction = 0` of step 1 (rather than unfished numbers at the first record's `fraction`) is the intended reference for stages 6 and `#308`.

---

## Checked and Found Clean

- **Centred parity and presets (Intended #1):** `.opal_preset_catchability_unit` keeps `"centred"` for both `"default"` and `"legacy"`. Under `"centred"`, `.opal_engine()` skips `.opal_vulnerable_unfished()` and `.opal_index_expected()` executes the identical operations in the identical order as `4baf5353`; the `0.2.0` engine and `.opal_adapter()` are untouched. Format-2 configurations migrate to format 3 with `catchability_unit = "centred"`, yielding identical `config`, `inputs`, and `engine_inputs` on both presets and both engines. Stored format-2 `v7` fits with a pre-#302 engine signature pass `.opal_check_engine_inputs()`, `opal_catchability()`, `opal_estimates()`, and `opal_update(outputs = ...)`.
- **Engine gating (Intended #2):** `.opal_adapter_limits()` flags `catchability_unit = "uncentred"`, `opal_setup(cfg, engine = "0.2.0")` issues `setup_new_engine_only` with `inputs = NULL`, `opal_obj()` refuses it cleanly, and `.opal_index_expected()` stops on missing or unknown `catchability_unit`.
- **Engine signature scope (`R/engine-inputs.R:109`):** Renaming the local helper from `setting` to `set_to` in `.opal_engine_options()` keeps `opal::setting()` and the verb/message functions in `R/config-catchability.R` out of `.opal_engine_signature()` (verified via `.opal_reached_code(.opal_engine_code_roots())`).
- **Hyperstability `V0` and `omega = 1` bit-exactness (Intended #5):** `(1 - omega) * log(unfished)` adds an exact `0` at `omega = 1` (`fn` and `gr` verified bit-identical to `log_q + log(V)`). `.opal_vulnerable_unfished()` uses `R0 * unfished_per_recruit` (excluding `initial_f` and `initial_ages` deviations), sums over ages and partitions with `+ 1e-6`, and uses the `biology`, `selectivity`, and `in_weight` of each index's earliest used record (`index_records` is sorted by `(step, fraction, index, t, ...)`). Penalised fits with `omega != 1` (including time-varying selectivity blocks) match `"centred"` and mean-referenced hyperstability in objective, `B0`, `omega`, and predictions.
- **Mixed weight/numbers error (Intended #6):** `.opal_mixed_catchability()` catches shared catchability across mass (`"weight"`, `"t"`, `"kg"`, `"lb"`) and count (`"numbers"`, `"n"`, `"1000s"`) units via either `version_map` or `parameters$share`, in both `setting()` and `opal_setup()`.
- **Core conversion, priors, bounds, and outputs (Intended #3 & #4):** Verified clean for single-series and unconflicted multi-series conversions in both directions: creep (`creep_step`), `index_extra_sd`, `index_hyperstability`, single-observation series (`rows = 1`), `use = FALSE` indices in `setting()`, unbounded `c(0, Inf)` bounds, user bounds on default starts, default prior SD switching (`1.5 <-> 5`), user priors keeping their SD, `parameter_values(init = )` moving default priors at `q ~ 1e-12` (`.opal_same_number()`), fixed-`q` refusal in both directions, collapsed-stock (`< 1%`) refusal for non-default starts, `opal_catchability()` parity and index ordering across units and engines, `opal_data_weights()` index terms, and `opal_estimates()` / `opal_compare(parameters = TRUE)` unit handling (`"per t"`, `"per 1000s"` vs `NA`).
