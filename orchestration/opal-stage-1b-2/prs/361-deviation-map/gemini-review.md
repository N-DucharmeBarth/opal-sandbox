# Code Review: `tmp-361-bias-adjustment` (`f45de1b1..f7174240`, issues `#361`, `#373`)

Reviewed against `DESIGN.md` (§5–§7), `ENGINE-SPEC.md` (R33–R36, R52), and `CONFIG-SPEC.md` (§5.3, §5.12), with all claims executed and reproduced on **R 4.6.2** (`2026-10-29 ucrt`). The branch remains untouched at `f7174240`.

---

## Blocking

### B1. `init_from()` silently places sub-annual 0.2.0 step deviations onto later model years when `cfg` has `deviations = "per_year"`
- **Where:** `opal-legacy.R`, `opal-legacy.R`
- **Status:** **Verified** (R 4.6.2).
- **Failing input and what happens:**
  ```r
  cfg_step <- deviation_config()             # dt = 0.25, years 2001:2005 (20 steps)
  cfg_yr   <- deviation_config(years = TRUE) # dt = 0.25, deviations = "per_year" (5 rows, index 1:5)
  vals <- opal_setup(cfg_step, engine = "0.2.0")$inputs$parameters
  vals$rdev_y <- seq(0.01, 0.20, by = 0.01)  # 2001 Q1..Q4 = 0.01..0.04, 2002 Q1 = 0.05, ...
  out <- init_from(cfg_yr, vals)
  out$parameters$init[cfg_yr$parameters$parameter == "recruitment_deviation"]
  #> [1] 0.01 0.02 0.03 0.04 0.05
  ```
  `.opal_adapter_context(cfg_yr)` succeeds because only `.opal_adapter_limits()` checks `cfg$recruitment$deviations == "per_year"`. `.opal_legacy_check_shapes()` expects `length(rdev_y) == nrow(cfg_yr$calendar)` (`20`), which passes, and `place("rdev_y", 20)` matches `lay$index = 1:20` (**step** indices) directly to `pt$index = 1:5` (**model-year** indices `2001:2005`). Quarters 2–4 of 2001 and Quarter 1 of 2002 silently overwrite **years 2002–2005** without warning, while `opal_init_from_no_rows` prints broken advice:
  > `To keep them, add rows to cfg$parameters for 'recruitment_deviation' (index 6-20), then call init_from() again.`

  Following that advice makes `opal_setup(cfg_yr, engine = "event_walk")` fail (`Parameter recruitment_deviation[6] is outside 1-5 (model years)`). The same path runs for an unconfigured 0.2.0 `opal_obj` (`named` is `NULL`).
- **Suggested fix:** When `.opal_deviations_by_year(cfg)` is `TRUE` on the positional 0.2.0 path (`is.null(named)`), collapse `rdev_y` (and `bias_adj_y`, if `fit_data` is present) by model year only where all steps of a year share the same value (matching `.opal_steps_as_years()`), and otherwise leave those `recruitment_deviation` rows untouched and report `rdev_y` as step-level values that have no place in a `"per_year"` configuration (without suggesting `index = 6:20`).

---

### B2. `opal_tune_sigma_r()` leaves `tuned$config` out of sync with `tuned$phases` (and invalid for `opal_setup()`) when `sigma_r` was phased
- **Where:** `tune-sigma-r.R`, `tune-sigma-r.R`
- **Status:** **Verified** (R 4.6.2).
- **Failing input and what happens:** Both phase representations violate the invariant that setting up `tuned$config` again reproduces `tuned`:
  1. *Cumulative phases (`cfg$parameters$phase` via `parameter_values(..., phase = )`):*
     ```r
     cfg <- s301_config(catch = catch, value = V / mean(V), sd = rep(0.05, 25), rec_lambda = 1,
                        estimate = c("catchability", "recruitment_deviation", "sigma_r", "B0"))
     cfg <- parameter_values(cfg, "catchability", init = 1 / mean(V), lower = 1e-6, phase = 1)
     cfg <- parameter_values(cfg, "recruitment_deviation", phase = 1)
     cfg <- parameter_values(cfg, "sigma_r", phase = 2)
     cfg <- parameter_values(cfg, "B0", phase = 3)
     fit <- opal_fit(opal_obj(opal_setup(cfg, engine = "event_walk")))
     tuned <- opal_tune_sigma_r(fit, method = "update")
     opal_setup(tuned$config, engine = "event_walk")
     #> Error: Phase 2: no parameter starts in it, so phases 1 and 3 skip it; number phases 1, 2, ... without gaps.
     ```
     `.opal_sigma_fix()` renumbers `tuned$phases` to `list(log_B0 = 2)`, **but `.opal_sigma_fix_v7()` only edits `cfg$phases` and ignores `cfg$parameters$phase`**, leaving `B0` at `phase = 3` with an empty phase 2 (and similarly fails with `"Phase 1: no parameter starts in it..."` when `sigma_r` was alone in phase 1 and others were in phase 2).
  2. *Explicit `cfg$phases` table:* With `sigma_r` held (`free = FALSE`) in phase 1 and `B0` held in phases 1–2 and freed in phase 3, `.opal_sigma_fix()` deduplicates `tuned$phases` to **2** phases, whereas `.opal_sigma_fix_v7()` only deletes `sigma_r` rows from `tuned$config$phases`, so `opal_obj(opal_setup(tuned$config, engine = "event_walk"))$phases` has **3** phases (phases 1 and 2 identical).
- **Suggested fix:** In `.opal_sigma_fix_v7()`, clear `p$phase[k] <- NA_integer_` on `sigma_r` and renumber `p$phase` on estimated rows (`est <- p$estimate & !is.na(p$phase)`) against `sort(unique(c(if (any(p$estimate & is.na(p$phase))) 1L, p$phase[est])))`. For non-empty `cfg$phases`, drop phases whose effective free-parameter mask is empty or duplicates the preceding phase before renumbering `phases$phase`, and clear phase columns if `.opal_phase_sets()` fails (matching line 385).

---

### B3. `simulate()` crashes when `lambda > 0` and random deviations also have a normal prior (and when a fixed deviation has a non-normal prior with `prior_mapped_only = FALSE`)
- **Where:** `engine-deviations.R`, `engine-objective.R`
- **Status:** **Verified** (R 4.6.2).
- **Failing input and what happens:**
  1. *Combined normal densities ($\lambda > 0$ + normal prior, tested for $b$ in `test-bias-adjustment-v7.R`):*
     ```r
     cfg <- deviation_config(function(cfg) {
       cfg <- weights(cfg, "recruitment", lambda = 1)
       cfg <- priors(cfg, "recruitment_deviation", prior = "normal", par1 = 0.1, par2 = 0.3)
       cfg$parameters$random[deviation_rows(cfg)] <- TRUE
       cfg
     })
     s <- opal_setup(cfg, engine = "event_walk") # succeeds, b = 0.2
     opal_rtmb(opal_obj(s))$simulate()
     #> Error: simulate() cannot draw 'rdev_est', random effects that have a prior: two densities do not say which one to draw from.
     ```
     Fails identically under `"default"` and `"legacy"`, violating `ENGINE-SPEC.md` R52. `.opal_deviation_variance()` combines `lambda * count` and normal prior precision for any $\lambda \ge 0$, but `.opal_deviation_term()` (`if (lambda == 0) .opal_prior_as_density(...)`) and `.opal_priors_not_drawn()` (`.opal_deviation_lambda(inputs, name) == 0`) still gate on `lambda == 0`.
  2. *Fixed deviation with a non-normal prior when `lambda == 0` and `prior_mapped_only = FALSE`:* Fix step 1 (`estimate = FALSE`) with `prior = "student"` while steps 2–20 are random with `prior = "normal"`. `opal_setup()` accepts the model (`.opal_deviations_without_density()` checks only estimated elements), but `.opal_prior_as_density()` checks `!all(p$distribution == "normal")` across **all** `p$use` rows (including fixed step 1), returns `NULL`, warns falsely about `lambda = 0`, and crashes in `.opal_prior_term()`.
- **Suggested fix:** Restrict `p` in `.opal_prior_as_density()` (and `.opal_priors_not_drawn()`) to estimated positions (`is.null(map) | !is.na(map[p$position])`). Whenever estimated elements of `name` have only normal priors (or none), combine the deviation penalty precision $p_{\text{dev}} = \lambda \cdot \text{count} / \sigma_r^2$ and normal prior precision $p_{\text{prior}}$ into a single normal draw with precision $P = p_{\text{dev}} + p_{\text{prior}}$, SD $1 / \sqrt{P}$, and mean $(p_{\text{prior}} m_{\text{prior}}) / P$ for **any** $\lambda \ge 0$, removing the `lambda == 0` gate in both `.opal_deviation_term()` and `.opal_priors_not_drawn()`.

---

### B4. Estimated `sigma_r` with a normal prior on random/sampled deviations uses a stale, off-tape `b` in Laplace fits and `opal_mcmc()`
- **Where:** `engine-deviations.R`, `engine-walk.R`, `engine-walk.R`, `opal-mcmc.R`
- **Status:** **Verified** (R 4.6.2).
- **Failing input and what happens:**
  ```r
  cfg <- s301_config(catch = catch, value = V / mean(V), sd = rep(0.05, 25), rec_lambda = 1,
                     estimate = c("catchability", "recruitment_deviation", "sigma_r"))
  cfg <- parameter_values(cfg, "sigma_r", init = 0.6, estimate = TRUE)
  cfg <- priors(cfg, "recruitment_deviation", prior = "normal", par1 = 0, par2 = 0.3)
  cfg$parameters$random[deviation_rows(cfg)] <- TRUE
  fit <- opal_fit(opal_obj(opal_setup(cfg, engine = "event_walk")), newton_steps = 0L)
  # init sigma_r = 0.6 -> static b = 0.2; fitted sigma_r = 0.4548 (true b = 0.3032)
  # fit used b * sigma_r^2 = 0.0414 vs true density variance 0.0627
  m <- opal_mcmc(fit, laplace = FALSE, sampler = mock_opal_sampler, seed = 1, check = FALSE)
  m$mcmc$bias_adjustment$recruitment[1]
  #> [1] 0.2   # still computed from pre-fit cfg$parameters$init = 0.6, and frozen across draws
  ```
  `.opal_setup_check_deviation_weight()` and `.opal_mcmc_check_weight()` only refuse estimated `sigma_r` when `weight == 0` under `"default"` (and never under `"legacy"`). When `lambda > 0` and deviations also carry a normal prior of SD $s$, `.opal_deviation_variance()` evaluates

  $$b = \frac{1}{\lambda \cdot \text{count} + (\sigma_r / s)^2}$$

  **once** at `cfg$parameters$init` (`0.6`), and the walk multiplies recruits on the tape by $\exp(z - \frac{1}{2} b \sigma_r^2)$. Because $b$ itself depends on $\sigma_r$ whenever $s < \infty$, $b_{\text{init}} \sigma_r^2$ is wrong as soon as the optimizer or sampler moves $\sigma_r$ away from `init` (missing $\partial b / \partial \log\sigma_r$ on the tape during `opal_fit()`, and freezing `b` at pre-fit `init` across all draws in `opal_mcmc()`). Under `"legacy"` with `lambda = 0` and estimated `sigma_r`, `b * sigma_r^2` even makes an unpenalised `sigma_r` enter the objective solely through the bias-adjustment term.
- **Suggested fix:** Either refuse estimated `sigma_r` in `opal_setup()` and `opal_mcmc()` whenever random/sampled deviations also have an active normal prior (`prior > 0`, extending the existing `weight == 0` check), or pass the prior precision into `settlement` / `initial_ages` so the variance $1 / (\lambda \cdot \text{count} / \sigma_r^2 + 1 / s^2)$ is evaluated on the tape from `parameters$log_sigma_r`.

---

## Should-fix

### S1. `init_from()` misplaces whole-year recruitment deviations across `dt` / `"per_step"` combinations and emits false `init_from_no_rows` messages
- **Where:** `init-from-names.R`, `opal-names-v7.R`
- **Status:** **Verified** (R 4.6.2).
- **Failing inputs and what happens:** `CONFIG-SPEC.md` specifies that a whole-year deviation (or annual model's deviation) goes to every step of the year where `cfg` has one per step, and equal-step years go to the year. Three cases fail:
  1. *Annual fit (`dt = 1`, with `"per_step"` **or** `"per_year"`) $\to$ quarterly `"per_step"` `cfg` (`dt = 0.25`):* `.opal_deviations_by_year()` requires `max(step_in_year) > 1L`, so the annual fit has `step_in_year = 1L` and `also = NA`. In `.opal_years_for()`, `any(of_year)` is `FALSE`: **only Quarter 1 gets each year's deviation (`0.3, -0.2, ...`), while Quarters 2–4 remain `0`**, with `opal_init_from_no_values` emitted for steps 2–4.
  2. *Half-yearly `"per_year"` fit (`dt = 0.5`) $\to$ quarterly `"per_step"` `cfg` (`dt = 0.25`):* `from$also` was generated from `fit`'s `per_year = 2`, so **Quarters 1–2 get the year's deviation while Quarters 3–4 remain `0`**.
  3. *Quarterly `"per_year"` fit (`dt = 0.25`) $\to$ half-yearly `"per_step"` `cfg` (`dt = 0.5`), or quarterly shared-by-year `"per_step"` fit $\to$ annual `"per_step"` `cfg` (`dt = 1`):* All steps of `cfg` get the right values, **but** extra step labels from `fit`'s finer calendar (`step 3`, `step 4`, or `step 2..4` when `cfg` has `dt = 1` where `.opal_steps_as_years()` was bypassed) emit a **false `opal_init_from_no_rows` message** claiming fit values were lost.
- **Suggested fix:** In `.opal_years_for(cfg, from, dt)`: first drop `!is.na(from$also)` step aliases on `recruitment_deviation`; convert annual (`dt == 1`) or equal-step years (`.opal_steps_as_years(from, k, 1 / dt)`) to `step_in_year = NA`; then if `.opal_deviations_by_year(cfg)` is `TRUE`, return `from`, and otherwise expand each `is.na(from$step_in_year)` row across `cfg$calendar$step_in_year` for that year in `cfg`.

---

### S2. `.opal_bias_engine_inputs()` drops shared non-first elements to `NA`, causing a false `opal_setup_bias_adjustment` message when shared steps carry a ramp
- **Where:** `bias-adjustment.R`, `bias-adjustment.R`
- **Status:** **Verified** (R 4.6.2).
- **Failing input and what happens:**
  ```r
  cfg <- deviation_config(function(cfg) {
    cfg <- deviation_share(cfg, 1:2)
    parameter_values(cfg, "recruitment_bias_adjustment", init = c(1, 0.3, rep(1, 18)))
  })
  opal_setup(cfg, engine = "event_walk")
  #> Message (opal_setup_bias_adjustment): The recruitment deviations are penalised fixed effects with a bias adjustment of 1...
  ```
  `settlement$bias_adjustment[1:2]` is `c(1, 0.3)`. Because step 2 shares column 1 in `deviation_map$entries` (`entries$column` is `c(1, 1, 3, ..., 20)`), `match(2, entries$column)` is `NA`, `bias_adj_y[2]` becomes `NA`, and `all(abs(b[free] - 1) <= 1e-8, na.rm = TRUE)` ignores step 2's `0.3` and falsely tells the user every estimated recruitment deviation has $b = 1$.
- **Suggested fix:** In `.opal_setup_text_bias_adjustment()`, test all settlement rows mapped to estimated `rdev_est` columns (`entries <- engine$deviation_map$entries; rows <- entries$row[entries$column %in% which(free)]; engine$settlement$bias_adjustment[match(rows, engine$settlement$deviation)]`) rather than only the first settlement row of each column.

---

### S3. Two shared-deviation assertions in `test-deviation-map.R` pass even with sharing reverted
- **Where:** `test-deviation-map.R`, `test-deviation-map.R`
- **Status:** **Verified** (R 4.6.2).
- **Failing input and what happens:**
  1. Lines 58–68 set `z <- c(..., rep(0.25, 3))` (`z[18:20]` already equal) and compare `walk(e)` (`tied_end`, sharing 18–20) against `walk(free)` at the same `z`. Replacing `e$deviation_map$entries$column` with `1:20` (reverting sharing in `.opal_engine_deviation_map()`) still gives `identical(walk(e), walk(free)) == TRUE`.
  2. Lines 83–91 set `z <- c(-0.3, 0.1, 0.2, 0.3, 0.4, 0.5, 0.5, 0.5)` (`z[6:8]` already equal) and under `preset = "legacy"` compare `deviation_terms(e, init_rdev_a = z)` to `deviation_density(z, 0.6)` (and never run `.opal_engine()` for shared `initial_ages`). Reverting `e$deviation_terms` for `init_rdev_a` to `position = 1:8, count = 1L` still passes.
- **Suggested fix:** Pass distinct values in the non-first shared positions of `e` (e.g., `replace(z, 19:20, c(-9, 9))` in `walk(e)` and `deviation_terms(e, ...)` while `free` / `deviation_density()` receives `z`, and `replace(z, 7:8, c(-9, 9))` for `init_rdev_a` in both `deviation_terms()` and `.opal_engine()`).

---

## Nit

### N1. `setup_deviation_weight` suggests changing shared `sigma_r` when only one of two estimated deviation blocks is weighted
- **Where:** `bias-adjustment-v7.R`
- **Status:** **Verified** (R 4.6.2).
- **Failing input and what happens:** With estimated `recruitment_deviation` (`lambda = 1`), estimated `initial_deviation` (`lambda = 0.25`), and `sigma_r = 0.6`, `opal_setup(cfg, engine = "event_walk")` advises: `To set the standard deviation itself, use parameter_values(cfg, "sigma_r", init = 1.2) with a weight of 1.` Running that call with `lambda = 1` doubles the SD of `recruitment_deviation` from `0.6` to `1.2` as well.
- **Suggested fix:** Append the `parameter_values(cfg, "sigma_r", ...)` sentence only when every estimated deviation block has the same weight (`length(unique(weight[estimated])) == 1L`).

---

### N2. `.opal_sigma_fix()` writes a 0.2.0-only `origins` field onto v7 `x$configuration`
- **Where:** `tune-sigma-r.R`
- **Status:** **Verified** (R 4.6.2).
- **Failing input and what happens:** On a v7 fit, `tuned <- opal_tune_sigma_r(fit)` sets `tuned$configuration$origins <- c(parameters = "supplied", map = "supplied")`, whereas `opal_obj(opal_setup(tuned$config, engine = "event_walk"))$configuration` only carries `setup` and `outputs_id`. `identity$target` is unaffected.
- **Suggested fix:** Guard `x$configuration$origins[c("parameters", "map")] <- "supplied"` with `if (!.opal_is_v7(x))`.

---

### N3. Duplicate `.opal_engine_parameter_rows()` and `.opal_deviation_bias_values()` pass in `opal_setup()`
- **Where:** `bias-adjustment-v7.R`, `opal-setup.R`
- **Status:** **Verified** (code inspection + R 4.6.2).
- **Failing input and what happens:** During `opal_setup()`, `.opal_engine_inputs(cfg)` already computes `rows` and `.opal_deviation_bias_values(cfg, ..., inputs$map, inputs$random)` to populate `inputs$settlement$bias_adjustment` and `inputs$initial_ages$bias_adjustment`, and `.opal_setup_message_bias_unused(cfg, inputs)` immediately recomputes both from scratch with the same arguments.
- **Suggested fix:** Read the effective bias adjustments from `inputs` (or pass `rows` / `takes`), avoiding the duplicate sort and prior-precision pass during `opal_setup()`.

---

## Design Questions (Non-blocking)

1. **Propagating integrated/sampled $b$ through general `deviation_map` weights (Stage 7+ forward compatibility):**
   In `engine-deviations.R`, `.opal_with_bias()` maps `b$rdev_est` onto `inputs$settlement$bias_adjustment` by matching `settlement$step` to `recruitment_deviation$index` rather than through $M$ ($\text{Var}((Mz)_s) = \sum_j M_{sj}^2 \text{Var}(z_j)$ for independent columns of $z$). With today's indicator matrices (at most one entry of weight `1` per row of $M$), both agree even with multiple settlements per step. When Stage 7/10 introduces `per_event` or multi-column weighted entries in $M$ (`ENGINE-SPEC.md` R33), should integrated/sampled `settlement$bias_adjustment` be computed via $\sum_j M_{sj}^2 b_j$ (and `.opal_fit_bias()` in `init-from-names.R` key by settlement event rather than `(year, step_in_year)` so multiple settlements in one step have distinct names)?
2. **Non-zero normal prior centre ($m \ne 0$) on random/sampled deviations:**
   When a normal prior $\mathcal{N}(m, s^2)$ on random/sampled deviations has $m \ne 0$ (as in `test-deviation-map.R`, `par1 = 0.1`), $b = (s / \sigma_r)^2$ (for $\lambda = 0$) yields $\mathbb{E}[\exp(z - \frac{1}{2} b \sigma_r^2)] = \exp(m)$. That is natural for an informative cohort prior in specific years, whereas a uniform `par1 != 0` across all years acts as a constant $\exp(m)$ multiplier on $R_0$. Should `opal_setup()` mention a non-zero prior mean on deviations, or leave it silent as an intentional cohort offset?

---

## What Was Checked and Found Clean

- **Branch test suite on R 4.6.2:** `Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "deviation|bias-adjustment|init-from|tune-sigma|compare-v7")` passed all **1,691** expectations (`FAIL 0 | WARN 0 | SKIP 0`).
- **Bit-for-bit equality against `f45de1b1` (Intended #6):** Verified in isolated R 4.6.2 subprocesses across `opal_baseline` (`legacy` and `default`), `opakapaka` (`legacy` and `default`), and `io_yft` (`legacy`): `fn`, `gr`, `recruits`, and `settlement$bias_adjustment` are **bit-for-bit `identical()`** (`0.000e+00` difference). On `io_yft` (`default`), `gr`, `recruits`, and `settlement$bias_adjustment` are bit-for-bit `identical()`, and `fn` differs by `-11.43` — solely the `-dnorm(0, 0, sigma_r, log = TRUE)` constant of `io_yft`'s fixed deviations.
- **Penalty counting, fixed/shared deviations, and presets (Intended #1, R33–R36):** Fixed deviations are omitted from `deviation_terms` under `default` (with $b = 0$ at `init = 0` and configuration $b$ at `init != 0`) and counted under `legacy`. Shared deviations across steps, years (`"per_year"`), or initial age classes are counted once under `default` and $m$ times under `legacy`. Cross-quantity share collisions and mismatched `init` values on shared rows are caught in `opal_setup()`, and the printed `parameter_values(..., index = ...)` call evaluates cleanly on both `"per_step"` and `"per_year"` configurations.
- **Sampled density vs post-hoc draw evaluation, including save/read (Intended #2 & #3):** With fixed `sigma_r` (or no normal prior on deviations), `opal_mcmc()` samples with the exact integrated/sampled $b = 1 / (\lambda \cdot \text{count} + (\sigma_r / s)^2)$ for both `laplace = FALSE` and `laplace = TRUE`, records `x$mcmc$bias_adjustment` without mutating `x$engine_inputs`, and after `opal_save()` $\to$ `opal_read(rebuild = TRUE)` reproduces `opal_posterior()$derived` and `opal_check()$metrics` to `< 1e-14`.
- **Methot–Taylor formula, bounded-deviation SEs, `opal_bias_adjust()` round-trip, and profile points (Intended #4):** `.opal_bias_formula()` matches exact linear-model estimator variance across maps, weights, and both presets; `.opal_bias_se_of_deviations()` includes bounded deviations in the Hessian block on v7 while keeping other bounded parameters out; `opal_setup(adjusted$config, engine = "event_walk")` produces `identical()` `engine_inputs` and `identity$target`; and `.opal_pin()` preserves the fit's `deviation_terms` and $b$ even when pinning a deviation to `0`.
- **`simulate()` on single-density and $\lambda = 0$ normal-prior models:** Shared random deviations are drawn once with SD $\sigma_r / \sqrt{\lambda \cdot \text{count}}$ (or prior SD when $\lambda = 0$ with normal priors on estimated elements, including when fixed elements have `prior = "none"`), copied identically across shared positions, preserve fixed values via `x$getOrig(fixed)`, and yield unbiased mean recruitment on the stock–recruit curve.
- **Row-order invariance, spread initial ages, and multiple settlements in a step:** Reversing `cfg$parameters` row order yields `identical()` `settlement`, `initial_ages`, `deviation_map`, and `deviation_terms`. Subset ("spread") initial ages (`index = c(2, 5, 8)` of `n_age = 8`) propagate cleanly through `.opal_engine_inputs()`, `opal_fit()`, `methot_taylor_ramp()`, `opal_bias_adjust()`, and `init_from()`. Multiple settlements in the same step receive matching deviations and bias adjustments in `.opal_engine_deviation_map()`, `.opal_with_bias()`, and `.opal_recruitment_multiplier()`.
- **`init_from(fixed = "keep" / "replace")` and bias-adjustment retention (Intended #5) & bound messages:** `init_from()` keeps fixed configuration values by default on both engines with copyable `fixed = "replace"` / `"keep"` calls, takes $b$ only from penalised v7 fits into penalised configurations, keeps the entire block's configuration $b$ whenever any element of the block is outside `{0, 1}`, and `estimates_at_bound` prints `years = ...` (without step suffixes, naming shared years) on `"per_year"` fits.
