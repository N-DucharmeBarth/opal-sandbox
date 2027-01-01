# Code Review: `tmp-301-parameter-names` (`f45de1b1..93e6e44e`)

**Environment:** R 4.6.2 (`2026-10-29 ucrt`), detached `HEAD` at `93e6e44e` (clean working tree, no changes made).  
**Test run:** `devtools::test(filter = "parameter-names|profile|names-v7|phases|spec-301")` with `NOT_CRAN = "true"` passed (**2,049 PASS / 0 FAIL / 1 SKIP**).

---

## Blocking

### 1. `print.opal_phases()` misaligns parameter names and phases after equal-length list edits
- **Location:** `R/opal-phases.R:549-563`
- **Status:** Verified (reproduced in R 4.6.2)
- **Failing input & what happens:**
  ```r
  fit <- s301_fit(profile_config()) # 2001 fixed; 2002-2005 estimated
  ph <- opal_phases(fit, B0 = 2, recruitment_deviation = 3)
  ph$log_B0 <- NULL
  ph$log_cpue_q <- 2L
  print(ph)
  ```
  `print.opal_phases()` checks only `if (length(words) != length(number))` before pairing `attr(x, "words")` and `attr(x, "labels")` positionally against `unlist(x)`. Removing one length-1 element (`log_B0`) and adding another (`log_cpue_q`) preserves total length (`6 == 6`), shifting every label by one slot. `print(ph)` outputs false phases — reporting fixed `recruitment_deviation[2001]` as free in phase 3, reporting `log_cpue_q` (phase 2) as `recruitment_deviation[2005]`, and omitting `catchability`:
  ```text
  Phases of the parameters named (the others are in phase 1):
    2: recruitment_deviation[2005]
    3: recruitment_deviation[2001], recruitment_deviation[2002], recruitment_deviation[2003] and recruitment_deviation[2004]
  As a list for opal_update(x, phases = ), with the names of the engine: rdev_est, log_cpue_q
  ```
- **Suggested fix:** Check that element names and per-element lengths still match the stored attributes (and that the list is still valid cumulative phases) before using `words`/`labels`:
  ```r
  plain <- .opal_phases_plain(x)
  w <- attr(x, "words")
  if (!identical(names(plain), names(w)) || !identical(lengths(plain), lengths(w)) ||
      tryCatch(.opal_phases_form(plain), error = function(e) "bad") != "cumulative") {
    return(invisible(print(plain)))
  }
  ```

### 2. `.opal_phase_calls_text()` emits `parameter_values()` snippets that error when copied or modify the wrong rows
- **Location:** `R/parameter-names.R:155-174`
- **Status:** Verified (all 6 cases reproduced in R 4.6.2)
- **Failing inputs & what happens:** When two arguments to `opal_phases()` overlap with different phase numbers (`opal_parameter_twice`), `.opal_phase_calls_text()` prints `cfg <- parameter_values(x$config, ...); cfg <- parameter_values(cfg, ...); x <- opal_obj(opal_setup(cfg, engine = "event_walk")).` Copying and running that code fails or alters the wrong parameters in six cases:
  1. **Quantity with multiple parameters (`stock_recruit`, `growth`, `growth_variability`, `index_observation`):**
     ```r
     x_sr <- s301_object(s301_free(profile_config(), "steepness"))
     opal_phases(x_sr, stock_recruit = 2, B0 = 3)
     ```
     Emits `parameter_values(x$config, "B0", quantity = "stock_recruit", phase = 2)` as the first call — ignoring `steepness` (because `parameter_values()` requires a single `parameter` name) and then overwriting `B0` to `phase = 3`, which fails `opal_setup()` with `Phase 2: no parameter starts in it, so phases 1 and 3 skip it`.
  2. **Single estimated element in the parameter/quantity:**
     ```r
     opal_phases(fit, catchability = 2, "cpue:catchability" = 3)
     ```
     `"cpue:catchability"` is the only catchability estimate; overwriting it from `2` to `3` empties phase 2 and fails `opal_setup()` with `Phase 2: no parameter starts in it`.
  3. **Other parameters also passed in `opal_phases()`:**
     ```r
     opal_phases(fit, B0 = 2, recruitment_deviation = 3, "recruitment_deviation[2003]" = 4)
     ```
     The snippet omits `B0 = 2`, leaving phase 2 empty (`1, 3, 4`) and failing `opal_setup()`.
  4. **Models with random effects:**
     ```r
     opal_phases(x_rand_sel, selectivity = 2, "a:a50" = 3) # recruitment_deviation is random
     ```
     The snippet leaves `recruitment_deviation` in phase 1 (`NA`), failing `opal_setup()` (`Random effects free before the last phase...`).
  5. **Partitioned rows (`group != "all"`):** `keys` on line 160 includes `quantity`, `version`, `target`, `slot`, but omits `group`. For `"recruitment_deviation[2001] (female)"`, the second `parameter_values()` call omits `group = "female"` and sets phase 3 on `"male"` as well.
  6. **Profile points (`!is.null(x$pinned)`) or explicit `cfg$phases` (`nrow(x$config$phases) > 0`):** On a profile point, rebuilding from `x$config` silently drops `x$pinned`; when `cfg$phases` has rows, `parameter_values(..., phase = )` warns and leaves `x$phases` unchanged because `cfg$phases` overrides `cfg$parameters$phase`.
- **Suggested fix:** Pass `x` (or `held` and `nrow(x$config$phases)`) into `.opal_phase_calls_text()`, return `""` when `!is.null(x[["pinned"]])`, `nrow(x$config$phases) > 0L`, `length(values) > 2L`, `any(!is.na(e$position) & e$random)`, `!(whole == r$parameter || whole %in% c("selectivity_length", "selectivity_age"))`, or when setting `row` leaves no other estimated row in `whole`'s phase; and add `group = if (r$group != .opal_default_group) r$group` to `keys`.

### 3. `.opal_profile_shown(..., "internal")` overwrites `components$value` when internal values round to the same natural value
- **Location:** `R/opal-sensitivity.R:274-279`
- **Status:** Verified (reproduced in R 4.6.2)
- **Failing input & what happens:**
  ```r
  cfg <- form(engine_config(engine_biology(n_age = 12), dt = 0.5), "selectivity_length", "a", "double_normal")
  cfg <- parameter_values(cfg, "selectivity", version = "a", slot = "plateau_fraction", lower = 0, upper = 1)
  fit_dn <- names_attach(cfg)
  res <- opal_profile(fit_dn, "par_sel", c(15 - 1e-10, 15), element = 2, names = "internal")
  unique(opal_derived(res, "profile", names = "internal")$components$value)
  # [1] 14.9999999999   (15 is lost!)
  ```
  Both `15 - 1e-10` and `15` are distinct finite numbers inside `.opal_sel_range[["logit"]]` (`15`), but `plogis(15 - 1e-10) == plogis(15)` in double precision (`0.99999969409777301`). Because `opal_profile()` stores `readable` values in `result$components$value` and `.opal_profile_shown()` maps them back with `internal$values[match(result$components$value, readable)]`, `match()` maps both points' component rows to index `1`, corrupting `components$value` (and `names = "readable"` has duplicate `table$value` entries).
- **Suggested fix:** Map `components$value` by point position rather than `match()` on rounded floats — every non-errored point (`ok <- is.na(result$table$error)`) contributes the same number of objective-term rows (`nrow(result$components) / sum(ok)`):
  ```r
  if (!is.null(result$components)) {
    ok <- which(is.na(result$table$error))
    result$components$value <- rep(internal$values[ok], each = nrow(result$components) / length(ok))
  }
  ```

---

## Should-Fix

### 4. Fixed elements of a random-effect vector (`status == "fixed"`) are misdiagnosed as random effects
- **Location:** `R/parameter-names.R:131-135`, `R/parameter-names.R:214-215`, `R/opal-sensitivity.R:240`
- **Status:** Verified (reproduced in R 4.6.2)
- **Failing input & what happens:** In `.opal_fit_elements()` (`R/opal-names.R:342`), `e$random` is `name %in% random` for every element of the block, even elements fixed by `map` (`is.na(e$position)`). On `rand_fit <- s301_fit(profile_config(random = TRUE), newton_steps = 0L)`, `opal_parameter_names(rand_fit)` reports `recruitment_deviation[2001]` as `status = "fixed"`, yet:
  - `opal_phases(rand_fit, "recruitment_deviation[2001]" = 2)` errors with: `"opal_phases(): 'recruitment_deviation[2001]' is a random effect, which is not one of the starting values."` (doubly false: `2001` is fixed, and `opal_phases()` accepts random effects and does not set starting values).
  - `opal_jitter(rand_fit, 1, parameters = "recruitment_deviation[2001]")` says it is `"a random effect, which is not one of the starting values"` instead of `"not estimated in this model"`.
  - `opal_profile(rand_fit, "recruitment_deviation[2001]", 0)` and `opal_profile(rand_fit, "rdev_est[1]", 0)` report it as a random effect rather than `"not estimated in this fit"`.
- **Suggested fix:** Check `!is.na(e$position) & e$random` (an active random effect) instead of `e$random` in `.opal_estimates_named()`, `.opal_no_readable_text()`, and `.opal_profile_estimate()`.

### 5. `opal_jitter()` wrong-name hints include random effects and suggest calls that fail
- **Location:** `R/parameter-names.R:124-129`, `R/parameter-names.R:199-250`
- **Status:** Verified (reproduced in R 4.6.2)
- **Failing input & what happens:** `.opal_estimates_named()` does not pass `random` (`FALSE` for `opal_jitter()`) to `.opal_no_readable_text()`, which computes `estimated <- !is.na(e$position) & !(profile & e$random)`. On `rand_fit`:
  - `opal_jitter(rand_fit, 1, parameters = "rdev_est")` says ``readable names are asked for: `rdev_est` is 'recruitment_deviation'. For internal names use names = "internal".`` — both `'recruitment_deviation'` and `names = "internal"` then error because `rdev_est` is random.
  - `opal_jitter(rand_fit, 1, parameters = "foo")` lists `'recruitment_deviation'` among valid choices (`"There are 'B0', 'recruitment_deviation' and 'catchability'."`), and `parameters = "recruitment_dev"` suggests `'recruitment_deviation[2002]'`, etc.
- **Suggested fix:** Add `random = !profile` to `.opal_no_readable_text()`, pass `random = random` from `.opal_estimates_named()`, define `estimated <- !is.na(e$position) & (random | !e$random)`, and when `any(!is.na(e$position[not]) & e$random[not])` use `", random effects, which have no profile"` (`profile = TRUE`) or `", random effects, which are not starting values"` (`profile = FALSE`).

### 6. `opal_phases(..., names = "internal")` on `event_walk` drops `opal_parameter_name` class and misstates profile-held parameters
- **Location:** `R/opal-phases.R:494-514`
- **Status:** Verified (reproduced in R 4.6.2)
- **Failing input & what happens:**
  ```r
  fit <- s301_fit(profile_config())
  pt <- opal_derived(opal_profile(fit, "B0", 800), "profile")$fits[[1]]
  opal_phases(fit, log_h = 2, names = "internal")
  opal_phases(pt, log_B0 = 2, names = "internal")
  ```
  `dev/CONFIG-SPEC.md:2715` specifies classed `opal_parameter_name` errors (`"'{name}' is not estimated in this model."` and `"'{name}' is held by this point of a profile."`) for both readable and internal names on the new engine, which `opal_jitter(..., names = "internal")` implements. `opal_phases(..., names = "internal")` instead falls through to 0.2.0's loop, throwing unclassed `simpleError`: `` `log_B0` is fixed by the map; it has no phase. ``
- **Suggested fix (also simplifies code):** On `.opal_is_v7(x)`, route both `"readable"` and `"internal"` through `.opal_phases_readable(x, phases, names)` (running `.opal_phases_check_random()` and attaching `class = "opal_phases"` only when `names == "readable"`, and returning `out[names(phases)]` when `names == "internal"`). This deletes the special-case `unknown` check at `R/opal-phases.R:495-497` while leaving 0.2.0's engine untouched.

### 7. Inaccurate selectivity meanings and `selectivity_at_age` engine entry in `opal_parameter_names()` / `?opal_parameter_names`
- **Location:** `R/parameter-names.R:59-72`, `R/parameter-names.R:406-447`, `man/opal_parameter_names.Rd:81-100`
- **Status:** Verified (inspected against `R/selectivity.R`, `R/engine-checks.R`, and `dev/CONFIG-SPEC.md` section 5.12a)
- **Failing input & what happens:** Calling `opal_parameter_names()` (or reading `?opal_parameter_names`) shows four issues for assessment scientists:
  1. **`ascending_width` and `descending_width`:** Described as `"width of the ascending side, from half to full selection"` and `"width of the descending side, from full to half selection"`. As `dev/CONFIG-SPEC.md:1378-1385` and `1577-1579` explicitly note (*"A width is shown as a width, never as '50% at'"*), these are the half-widths at half height of the underlying Gaussian limbs (`exp(-d^2 / upselex) = 0.5`). Whenever `end >= 0.5` (common dome-shaped selectivity) the curve never reaches 0.5 at all, and when the grid starts before the Gaussian tail vanishes (e.g. IO yellowfin `fishing_ll_1`), selectivity at `peak - ascending_width` is `0.369`, not `0.5`.
  2. **Slots shared between length and age (`peak`, `start`, `end`, `descending_offset`):** `.opal_slot_names()` applies `gsub("length", "age", meaning)` only where `slots$age != slots$slot`. Slots with the same name in both quantities (`peak`, `start`, `end`, `descending_offset`) display `"length"`-only meanings (`"length at the peak..."`, `"selectivity at the first length"`, `"selectivity at the last length"`, `"to the descending 50% length"`) right beside `unit = "cm or yr"`.
  3. **Double Richards `ascending_l95_minus_l50` / `descending_l05_minus_l50`:** Says `"to about 95% selected"` / `"to about 5% selected"`. In `sel_double_richards()`, `w = log(19) / b` is the 50%-to-95% (or 5%) distance of that limb *at shape 1* (at `shape = 5`, the limb at `l50 + w` is `0.82`, not ~95%).
  4. **`selectivity_at_age`:** Lists `internal = "sel_fa_external"` under `"Internal, new engine"`, even though `event_walk` has no `sel_fa_external` constant/parameter and rejects `selectivity_at_age` (`form = "fixed"` is stage 5, `R/engine-checks.R:34`), whereas `selectivity_at_length` (also stage 5) is omitted only because 0.2.0 had no `engine` name for it.
- **Suggested fix:** Describe `ascending_width` / `descending_width` as the half-width at half height of the ascending/descending Gaussian; write `"length or age"` in the meanings of `peak`, `start`, `end`, and `descending_offset`; say `"from 50% to 95% of the ascending limb at shape 1"` (and `"5% of the descending limb at shape 1"`); and set `internal = NA` for `selectivity_at_age` until stage 5 implements `form = "fixed"` on `event_walk` (then re-run `devtools::document()`).

---

## Nits

### 8. Out-of-range bracketed names suggest fixed or random elements as valid range endpoints
- **Location:** `R/parameter-names.R:237-240`
- **Status:** Verified (reproduced in R 4.6.2)
- **Failing input & what happens:** `own <- e$label[e$parameter %in% sub("\\[.*$", "", name)]` ignores `estimated`. Calling `opal_profile(rand_fit, "recruitment_deviation[1990]", 0)` or `opal_jitter(rand_fit, 1, parameters = "recruitment_deviation[1990]")` prints `"Its names go from 'recruitment_deviation[2001]' to 'recruitment_deviation[2005]'."` when *none* of them can be profiled or jittered (and on `fit`, `2001` is fixed and errors if used). It also misses version-prefixed bracketed names such as `"base_female:growth_k_multiplier[age 99]"`.
- **Suggested fix:** Filter `own <- e$label[estimated & sub("\\[.*$", "", e$label) %in% sub("\\[.*$", "", name)]` (falling back to the general message when `length(own) == 0L`).

### 9. Partially fixed + partially profile-held parameter reports `"not estimated"` instead of `"held"`
- **Location:** `R/parameter-names.R:133`, `R/parameter-names.R:216`
- **Status:** Verified (reproduced in R 4.6.2)
- **Failing input & what happens:** When logistic selectivity has `a:a50` estimated and `a:a95_minus_a50` + unused slots fixed, and `pt_sel1` is a profile point holding `a:a50`, `opal_jitter(pt_sel1, 1, parameters = "selectivity")` and `opal_phases(pt_sel1, selectivity = 2)` say `'selectivity' is not estimated in this model.` because `all(e$label[k] %in% held$label)` is `FALSE` on the fixed slots.
- **Suggested fix:** Since `free` is already empty at line 131, replace `all(e$label[k] %in% held$label)` with `any(e$label[k] %in% held$label)` (and similarly `any(e$label[not] %in% held$label)` when `!any(estimated[k])` in `.opal_no_readable_text()`).

### 10. Weak column-parity test in `test-parameter-names.R` passes even if key columns are broken
- **Location:** `tests/testthat/test-parameter-names.R:103-107`, `tests/testthat/test-parameter-names.R:65-73`
- **Status:** Plausible (verified by inspection of `names_fit()`)
- **Failing input & what happens:** Lines 103–107 compare `opal_parameter_names(fit)` against `opal_estimates(fit)` on `names_fit()`, where `target`, `slot`, and `age` are `NA` in every row, `group` is `"all"` in every row, and `"step_in_year"` is omitted from `same`. Swapping `slot` and `age` or dropping `step_in_year`/`target` in `opal_parameter_names()` would still pass. Similarly, lines 65–73 test `.opal_slot_scales` directly rather than `all$scale[!is.na(all$slot)]` from `opal_parameter_names()`.
- **Suggested fix:** Include `"step_in_year"` in `same` and run the `opal_parameter_names(x)` vs `opal_estimates(x)` comparison on a fixture with selectivity slots (`slot`), fleet-targeted parameters (`target`), `initial_deviation` (`age`), and `dt < 1` (`step_in_year`), plus check `all$scale` for every slot row in `opal_parameter_names()`.

### 11. Minor capitalization & documentation nits
- **Location:** `R/parameter-names.R:259-260`, `R/parameter-names.R:311-323`
- **Status:** Verified
- **Details:**
  - `.opal_no_internal_text()` capitalizes `"On the new engine..."` and `"Give the whole vector..."` immediately after `"opal_jitter(): "`, whereas the other branches start lowercase (`"opal_jitter(): internal names are asked for..."`, `"opal_jitter(): there is no vector..."`).
  - `?opal_parameter_names` states `label` is *"the readable name, as in `opal_estimates()`"* and *"An element that cannot be named, in a model made from a data list, has its internal name as `label`"*. On a 0.2.0 data-list model with fixed/shared elements, `opal_parameter_names()` numbers `label` by element position (`.opal_place_names()`, e.g. `rdev_y[2]`) while `opal_estimates()` numbers `label` by active estimate (`engine_name`, e.g. `rdev_y[1]`). Adding *"numbered by `place`"* avoids confusion.

---

## Design Questions (Non-Blocking)

1. **Source of rows in `opal_parameter_names()` after `#309` (`R/parameter-names.R:407-409`, `dev/ENGINE-SPEC.md` R48):** `.opal_all_parameter_names()` currently selects "each parameter that opal can run" via `!is.na(.opal_parameter_spec$engine)` (the 0.2.0 engine name). When `#309` removes 0.2.0 and later stages activate parameters with `engine = NA` in `.opal_parameter_spec` (`initial_depletion`, `selectivity_at_length`, `movement`, spline parameters, or user-registered forms under `#384`), should `.opal_all_parameter_names()` instead select parameters from `.opal_parameter_spec` + `.opal_forms` that are non-reserved on the current engine?
2. **Readable vs internal names in `opal_fit(verbose = 1)` and `opal_phase_records()` (`R/opal-phases.R:314-318`, `R/opal-compare.R:418`, `dev/DESIGN.md` section 2 principle 3):** `opal_phases()` and `summary(x)` now print readable names for phases on `event_walk`, while `opal_fit(x, verbose = 1)` and `opal_phase_records(fit)$free` still report internal vector names (`log_B0, rdev_est`). Is keeping internal names in `opal_phase_records()` / `verbose = 1` deliberate (since `par` and `active` there are keyed by `opt$par`), or should a follow-up align or document that distinction?

---

## Checked and Found Clean

- **Engine & numerical invariance (Intended #8):** No engine files (`R/engine-*.R`, `R/model.R`) were modified; objective values, gradients, phase trajectories, profile conditional fits, and jitter RNG draws (for identical `opt$par` order) are bit-for-bit unchanged.
- **Scale & element mapping across `dt < 1`, shared estimates, versions, partitions, and `par_sel` (Intended #1, #3, #5):**
  - Rates (`x * dt`), ages (`x / dt`), log transforms, and all five selectivity slot kinds (`loc`, `width`, `dnwidth`, `shape`, `prob`) convert accurately between natural units and engine scales in `opal_profile()` and `opal_parameter_names()`.
  - Printed 5-significant-digit bounds snap cleanly to exact bounds on both natural and internal scales without false out-of-bounds errors, and duplicate snapped bounds are caught.
  - Shared estimates (`share` / map levels) hold, phase, and jitter the exact active `opt$par` element regardless of which shared label is given, including when earlier elements in `rdev_est` are fixed so `place` and `engine_name` indices diverge (`"rdev_est[3]"` with `names = "internal"` errors with both meanings explained).
  - `selectivity_length` and `selectivity_age` sharing `par_sel` can be phased or jittered separately by quantity (`selectivity_length`, `selectivity_age`), together by parameter (`selectivity`), or individually by slot label (`a:l50`, `b:a50`).
- **Stored profiles & `opal_save()` / `opal_read()` (Intended #2):** Profiles store both readable and internal metadata without duplicating `config` or `engine_inputs`; `opal_derived(x, name, names = )` and `plot_opal_profile(x, name, names = )` switch between readable (with units) and internal (without units) without refitting, and older v7 profiles lacking `$internal` reconstruct it from `fits[[i]]$pinned$at` (or error with `opal_profile_no_internal` if any point failed).
- **Plain stored phases & list behavior (Intended #4):** `opal_update(x, phases = )` strips `opal_phases` attributes via `.opal_phases_plain()`, keeping `x$phases` a plain list and preserving target identity; subsetting (```), `lapply()`, and `c()` return plain lists.
- **Random-effect phase renumbering (`.opal_phases_check_random()`):** Moving random effects to the last phase renumbers phases contiguously when an earlier phase is left empty, and quotes non-syntactic labels (`"cpue:catchability"`) so the suggested `opal_phases()` call parses and runs.
- **0.2.0 engine isolation (Intended #6):** All three functions, `opal_derived()`, and `plot_opal_profile()` preserve 0.2.0 behavior and reject `names = "readable"` with `opal_names_argument`.
- **Help page table sync (Intended #7):** [man/opal_parameter_names.Rd` is generated from `.opal_parameter_names_rd()` / `.opal_all_parameter_names()` and verified against the parsed Rd file in `test-parameter-names.R`.
