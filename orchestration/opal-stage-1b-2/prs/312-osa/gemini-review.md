# Independent Code Review: `opal` `#312` / `#415` (`1c0b6fcf..494a7946`)

**Environment:** R 4.6.2 (`2026-10-29 ucrt`), `NOT_CRAN = "true"`.  
**Baseline test suite:** `devtools::test(filter = "osa|engine-predict|gate")` passed (`[ FAIL 0 | WARN 0 | SKIP 2 | PASS 3628 ]`).

---

## Blocking

### B1. `.opal_osa_check_priors()` runs after `inputs$random <- character()`, bypassing the prior/distribution check on the default `method = "draw"`
- **Location:** `opal-residuals-v7.R:30-37` (also `test-osa-v7.R:109-127`)
- **Failing input & what happens:**
  1. **Improper random effect informed by the data:** Take `s301_config(estimate = c("B0", "sigma_r"), rec_lambda = 0)` with `"uncentred"` catchability fixed at `1 / 740` and `B0` marked `random = TRUE` with `prior = "none"`. `opal_osa(x, method = "one_step")` aborts with `opal_osa_no_prior` as intended, but `opal_osa(x)` (default `method = "draw"`) clears `inputs$random <- character()` on line 34 *before* `.opal_osa_check_priors(inputs)` runs on line 37. `SparseNUTS` draws `log_B0` from an improper flat prior and `opal_osa(x)` silently returns residuals (`sdnr = 1.40`, `mean = -0.61`) as if valid, violating Intended #3 / R55 and `CONFIG-SPEC.md:2745`.
  2. **Random deviations with `lambda = 0`:** Take `s301_random(s301_config(estimate = c("B0", "recruitment_deviation"), rec_lambda = 0))` (with the terminal deviation fixed). Instead of stopping immediately with `opal_osa_no_prior`, `opal_osa(x)` runs both `150`- and `600`-step chains, aborts with `opal_osa_draw_unsettled`, and advises `opal_osa(x, method = "one_step")` — which then immediately aborts with `opal_osa_no_prior`.
- **Status:** Verified on R 4.6.2.
- **Suggested fix:** Call `.opal_osa_check_priors(inputs)` *before* `if (latent && method == "draw")` (line 30). `"log_cpue_q"` is already whitelisted in `density` inside `.opal_osa_check_priors()`, so uninformative averaged catchabilities still proceed to the draw. Test both `method = "draw"` and `method = "one_step"` in `"a random effect without a distribution or a prior stops the residuals"`.

### B2. The exact follow-up call printed by `.opal_inform_draw()` (and recommended in `?opal_osa`) errors with `opal_osa_argument` whenever any year in the 20-year window has no observations
- **Location:** `opal-residuals-v7.R:69-79`, `opal-residuals-v7.R:103-118`, and `opal-residuals.R:388`
- **Failing input & what happens:** Any assessment with a biennial/triennial survey or a single gap year in the last 20 years where neither indices nor compositions were collected, e.g.:
  ```r
  cfg <- s301_random(s301_config(value = c(1.3, 0.9, 1.0), sd = c(0.1, 0.2, 0.2),
                                 index_years = c(1L, 3L, 5L),
                                 estimate = c("B0", "recruitment_deviation"), rec_lambda = 1))
  x <- s301_attach(cfg)
  x <- opal_osa(x)
  ```
  `opal_osa(x)` emits `osa_draw`:
  > `Before an assessment is final, calculate the exact ones, those of the indices in the last 20 years first: opal_osa(x, name = "osa_exact", method = "one_step", types = "index", years = 2001:2005).`

  Running that exact recommended call fails with `opal_osa_argument`:
  > ``opal_osa(): `years` must be among those with indices or compositions: 2001, 2003 and 2005. Not '2002' or '2004'.``

  In addition, `.opal_inform_draw(cfg)` reads raw `cfg$data$indices$year` without checking whether those index rows are actually in the fitted model (`use = TRUE`, inside `cfg$calendar`, `lambda != 0`), so disabled indices or post-terminal data years produce a `years = ...` suggestion that either errors or calculates 0 residuals.
- **Status:** Verified on R 4.6.2.
- **Suggested fix:**
  1. In `.opal_osa_chosen()`, allow `years` to be a year-range filter (e.g., accept years within `cfg$calendar$year` or `range(of_data("year"))` as long as `length(intersect(years, of_data("year"))) > 0L`, only aborting when `years` is empty, non-numeric/`NA`, or matches no observations at all).
  2. Compute `last` and `first` in `.opal_inform_draw()` from active index records (`d$year[inputs$index_records$row[inputs$index_records$lambda != 0]]`), falling back to `method = "one_step")` without `types = "index", years = ...` when there are no active index rows.

### B3. `opal_osa(x, seed = NULL)` overwrites `.Random.seed` in `.GlobalEnv` with a 20-bit seed (`1:1e6`) via `SparseNUTS::sample_snuts()` instead of advancing the caller's RNG stream
- **Location:** `opal-osa-draw.R:28-32`, `opal-osa-draw.R:89-93`, and `opal-residuals-v7.R:31-48`
- **Failing input & what happens:** `?opal_osa` (`opal-residuals.R:178-179`) documents: *"`seed`: Random seed for discrete residuals; restored on exit. `NULL` uses and advances the current random-number stream."*
  - When `seed = NULL`, `.opal_with_seed()` does not save/restore `.Random.seed`. `.opal_draw_random_effects()` draws `seed <- sample.int(1e6L, 1L)` and passes it to `SparseNUTS::sample_snuts(..., seed = seed)`, which executes `set.seed(seed)` in `.GlobalEnv`.
  - This collapses R's $2^{19937}-1$ RNG state space into $10^6$ states: for example, `set.seed(68); opal_osa(x_re, seed = NULL)` and `set.seed(895); opal_osa(x_re, seed = NULL)` leave `.Random.seed` **identical** afterwards (in a simulation study calling `opal_osa(..., seed = NULL)`, birthday collisions occur within ~1,000 replicates, synchronizing subsequent simulations).
  - Two related seed issues in the same path:
    1. In `for (n in lengths)` (`opal-osa-draw.R:30-33`), reusing the same `seed` on retry `n = 600L` causes `sample_snuts()` to call `set.seed(seed)` again and draw the *exact same* starting points `yinits` that failed to settle at `n = 150L`.
    2. When `seed` is non-`NULL` (e.g. default `seed = 123L`), `.opal_with_seed(seed, ...)` is called *twice* with the same `seed` (`opal-residuals-v7.R:31` and `opal-residuals-v7.R:42`), so the first `runif()` draw used to randomize the first discrete composition residual is the exact same uniform variate that determined `sample.int(1e6L, 1L)`.
- **Status:** Verified on R 4.6.2 (`set.seed(68)` and `set.seed(895)` produce identical `runif(5)` vectors after `opal_osa(x_re, seed = NULL)`).
- **Suggested fix:** Wrap both the random-effect draw and `parts` inside a single `.opal_with_seed(seed, { ... })` in `.opal_osa_v7()` (which changes nothing for `method = "one_step"`, where the draw branch does not run). Inside `.opal_draw_chains()`, draw `chain_seed <- sample.int(.Machine$integer.max, 1L)` from the caller's stream *before* saving `.Random.seed`, restore `.Random.seed` via `on.exit()` around `SparseNUTS::sample_snuts(..., seed = chain_seed)`, and draw a fresh `chain_seed` on each `lengths` iteration.

---

## Should-Fix

### SF1. `SparseNUTS::sample_snuts()` silently ignores `Q = target$precision`, runs a dense finite-difference `sdreport()` Hessian on every call, and selects `metric = "dense"` instead of sparse Cholesky
- **Location:** `opal-osa-draw.R:59-68` and `opal-osa-draw.R:89-93`
- **Failing input & what happens:** Any random-effects model with `method = "draw"` (e.g. `s301_random(s301_config(estimate = c("B0", "recruitment_deviation"), rec_lambda = 1))`).
  - `.opal_draw_target()` computes `precision <- as.matrix(env$spHess(best, random = TRUE))` and then builds `target$object` with `random = NULL`.
  - Inside `SparseNUTS::sample_snuts()`, `.get_inputs()` checks `hasRE <- !is.null(obj$env$random)`. Because `random` is `NULL`, `hasRE` is `FALSE`, so `SparseNUTS` enters `.get_Qinv_stats(obj, Qinv = NULL)` and **never reads `Q = target$precision`**.
  - Instead, on every `.opal_draw_chains()` call (`n = 150` and again on `n = 600`), `SparseNUTS` calls `RTMB::sdreport(target$object, skip.delta.method = TRUE)$cov.fixed` (running $2p$ dense finite-difference gradients + dense matrix inversion) and selects `metric = "dense"` (`"dense metric selected b/c no Q"`, $O(p^2)$ per leapfrog step), defeating both `target$precision` and `.opal_inform_draw_time()`'s runtime estimate.
  - Note a trap if fixing this: if `hasRE` is made `TRUE` and `metric = "auto"` is kept, `SparseNUTS::.precondition()` runs `microbenchmark(..., times = 500)` on both dense and sparse gradients (**1,000 extra gradient evaluations**) whenever `nrow(Q) <= 500` and `microbenchmark` is installed.
- **Status:** Verified on R 4.6.2 (`sample_snuts` emits `"Getting Qinv and stats for fixed effects..."`, `"dense metric selected b/c no Q"`, `time.Q = 0`).
- **Suggested fix:** Map `held` fixed effects to `NA` on the Laplace `MakeADFun` object itself (keeping `random = inputs$random` so `hasRE` is `TRUE` and `Q = target$precision` is used via `.get_Q_stats()`), pass `metric = if (nrow(target$precision) > 1L) "sparse" else "diag"` to skip the 1,000-gradient `microbenchmark`, and run `sample_snuts()` inside `.opal_with_tape_settings()` (since `sample_snuts` rebuilds `obj2` internally with `random = NULL`). Verified on R 4.6.2 (`metric = "sparse"`, `time.Qinv = 0`).

### SF2. `.opal_drawn_effects()` computes `standard` with the wrong SD (off by $\sqrt{m}$) and repeats rows when random deviations are shared
- **Location:** `opal-residuals-v7.R:83-95`
- **Failing input & what happens:** Take `s301_random(s301_config(sd = rep(100, 5), estimate = c("B0", "recruitment_deviation"), rec_lambda = 1))` with `cfg$parameters$share[rdev_rows[2:5]] <- "tied4"` ($m = 4$ steps sharing one deviation, `sigma_r = 0.6`).
  - `.opal_deviation_term()` (`engine-objective.R:163-185`) sums `-dnorm(rdev, 0, sigma_r, log = TRUE)` over all elements of `rdev_est`, counting a value shared by $m$ elements $m$ times; its prior SD in the model is therefore $\sigma_R / \sqrt{m \lambda} = 0.3$.
  - `.opal_drawn_effects()` emits 4 duplicate rows for that single drawn random effect and divides each by `exp(parameters$log_sigma_r) / sqrt(weight)` ($0.6$), so `standard` has SD $1/\sqrt{m} = 0.5$ instead of $1$ across 4 identical copies, contradicting `opal-residuals.R:393-394` (*"which should look like a draw from a standard normal distribution too"*).
- **Status:** Verified on R 4.6.2 (empirical SD of drawn `rdev_est[2]` is `0.283` $\approx 0.3$; empirical SD of reported `standard` is `0.472` $\approx 0.5$).
- **Suggested fix:** Deduplicate to one row per active map level (or record level multiplicity `m <- tabulate(level)[level]`) and divide by `exp(parameters$log_sigma_r) / sqrt(weight * m)` until `#361` moves the density onto unique estimated levels `z`.

### SF3. `.opal_osa_means()` anchors `mean_late` to `max(z$year[z$include])` rather than the end of the index, reporting early years as "its last 20 years" when recent years were not calculated or blanked
- **Location:** `opal-residuals-v7.R:305-312`
- **Failing input & what happens:** On an index spanning `1991:2020`, run `opal_osa(x, years = 1991:2000)` (so `2001:2020` have `include = FALSE, reason = "not calculated"`), or have `2016:2020` blanked as `"extreme outlier: ..."`.
  - `max(z$year[z$include], -Inf)` evaluates to `2000` (or `2015`) instead of `2020`.
  - `.opal_osa_summary()` then reports `mean_late = -0.8` and `mean_late_limit = 0.62` computed over `1991:2000`, even though **zero** residuals were calculated in the index's actual last 20 years (`2001:2020`).
- **Status:** Verified on R 4.6.2.
- **Suggested fix:** Compute the series endpoint from fitted index observations regardless of whether their residual succeeded or was selected (e.g., `in_fit <- !is.na(z$step) & !z$reason %in% c("not used in the fit (use = FALSE)", "lambda = 0")`; `last <- max(z$year[in_fit], -Inf)`), and filter `z$include & z$type == "index" & z$year > last - .opal_osa_late_years`.

### SF4. `.opal_trial("index_obs", ...)` omits `given` (`r$obs[first]`) and uses raw `sd_log` (ignoring `extra_sd` and `lambda`), breaking runtime estimation and `max_hours` when a later index has an uninformative random catchability
- **Location:** `opal-residuals-v7.R:394-443`
- **Failing input & what happens:**
  1. **Second averaged catchability without prior starting in the second half of the series:** Take an 8-year random-effects model where observations `1..6` use catchability 1 and observations `7..8` use catchability 2, both random with `prior = "none"` (`first = c(1, 7)`). `.opal_time_residuals()` selects `three = c(2, 4, 6)` — all before observation 7 — and `.opal_trial()` calls `.opal_predict(..., conditional = seq_len(cells[1L] - 1L))` *without* `union(given, ...)` (unlike `.opal_predict_index()` at `engine-predict.R:454`). Because `log_cpue_q[2]` has neither prior nor conditioning observation at `2, 4, 6`, both `ask(three[2])` and `ask(three)` fail immediately at step 0 (`NaN`, `"could not be calculated: the model has no finite value at a possible observation"`), `seconds$index_obs` falls back to `quick` (a single evaluation), and expected runtime is underestimated by ~20–60× (bypassing `max_hours`).
  2. **`extra_sd` and `lambda` ignored in trial step size:** Line 418 uses `inputs$index_records$sd_log` instead of `expected$sd / sqrt(r$lambda)` (`sqrt(sd_log^2 + tau^2) / sqrt(lambda)`), so an index with small `sd_log` and large `extra_sd` (or `lambda < 1`) trials a step size `h` much smaller than `.opal_predict_index()` uses.
  3. **Mixed count and Dirichlet compositions in `comp_obs` trials:** In `opal-residuals-v7.R:432-442`, if `three` spans both count (`counts = TRUE`) and Dirichlet (`counts = FALSE`) bins, `ask(three[2L])` runs one `oneStepPredict()` call (1 tape) whereas `ask(three)` splits into two calls (2 tapes), folding a full extra model-taping cost into `all - one`.
- **Status:** Verified on R 4.6.2 (both `ask(three[2])` and `ask(three)` returned `NaN` with `reason = .opal_reason$failed`).
- **Suggested fix:** Pass `weak` and `walk` into `.opal_time_residuals()` / `.opal_trial()`, condition index trials on `sort(union(given, seq_len(cells[1L] - 1L)))`, use `(expected$sd / sqrt(r$lambda))` for `h`, and time count `comp_obs` and Dirichlet `comp_obs` separately.

### SF5. `?opal_osa` falsely states that `predicted` in random-effect models is always the value at the fit's most likely random effects, whereas `method = "draw"` writes predictions at the draw
- **Location:** `opal-residuals-v7.R:31-51` vs `opal-residuals.R:328-331` and `opal_osa.Rd:189-192`
- **Failing input & what happens:** Run `opal_osa(x_re, seed = 1)` vs `opal_osa(x_re, seed = 2)` vs `opal_osa(x_re, method = "one_step")`.
  - The help says: *"In a model with random effects `predicted` is the value at the fit, with the random effects that all data together make most likely. An exact residual compares `observed` with another value, the prediction from the observations before it, so it cannot be worked out from these columns."*
  - In `.opal_osa_v7()`, `parameters` is replaced on line 31 by `.opal_draw_random_effects()` before `walk` and the tables are built, so under the default `method = "draw"`, `predicted` is the prediction **at the single MCMC draw** (`1.1809, 0.9919, ...` for `seed = 1` vs `1.3802, 0.9170, ...` for `seed = 2`, vs `1.3149, 1.1218, ...` at the fit mode).
- **Status:** Verified on R 4.6.2.
- **Suggested fix:** Update the bullet in `R/opal-residuals.R` / `man/opal_osa.Rd` to distinguish the two methods: with `method = "draw"`, `predicted` is the prediction at that draw of the random effects (which the fast residual compares `observed` against); with `method = "one_step"`, `predicted` is the prediction at the fit's most likely random effects given all data.

### SF6. `.opal_osa_index_table()` does not append the catchability version when an index is split across catchability blocks, contradicting `@details` and `opal_data_weights()`
- **Location:** `opal-residuals-v7.R:216` vs `opal-residuals.R:206-209, 319` and `opal-data-weights.R:156-167`
- **Failing input & what happens:** A configured model on `engine = "event_walk"` where one index series `"cpue"` has two catchability versions across time blocks (`q_early`, `q_late`). `@details` (inherited by `@section Models set up with engine = "event_walk"`) states *"an index split into catchability versions adds the version"*, as `0.2.0` `opal_osa()` and v7 `opal_data_weights()` (`.opal_index_label()`) do. `.opal_osa_index_table()` sets `dataset = paste("CPUE", d$index[k])`, pooling all catchability blocks of the series into one `"CPUE cpue"` dataset in `summary` (`sdnr`, `mean`, `mean_late`) and in plots.
- **Status:** Verified on R 4.6.2.
- **Suggested fix:** Use `.opal_index_label()` (from `R/opal-data-weights.R:156`) for `dataset` when an index maps to multiple catchability versions (using `.opal_engine_version_at()` for unused rows as well), or explicitly document under `@section Models set up with engine = "event_walk"` if keeping one dataset per index name is intentional.

### SF7. `plot_osa_residuals()` crashes with `Faceting variables must have at least one value` when all rows have `include == FALSE`
- **Location:** `opal-residuals.R:857-888`
- **Failing input & what happens:** Fit/attach a model with a single index observation and random catchability without a prior, run `x <- opal_osa(x, method = "one_step")` (the single observation gets `include = FALSE, reason = "informs catchability: ..."`), and render `plot_osa_residuals(x)` (either `type = "time"` or `type = "qq"`). `ggplot2::ggplot_build()` crashes with `Error: Faceting variables must have at least one value.` (The same happens whenever `types`/`fleets`/`years` selects observations that all have `n < 1` or `lambda = 0`.)
- **Status:** Verified on R 4.6.2.
- **Suggested fix:** After `df <- df[is.finite(df$residual), ]`, check `if (!nrow(df))` and abort with a clear classed error naming `opal_derived(x, name)$residuals$reason`.

### SF8. `method = "draw"` tests in `test-osa-v7.R` never distinguish `x$fit$parameters` from starting `x$parameters`, and capture `TMB::config()` after `.opal_draw_chains()` has already run
- **Location:** `test-osa-v7.R:469-516` and `helper-spec-301.R:98-104`
- **Failing input & what happens:**
  1. Every `method = "draw"` test uses `s301_attach(cfg)` with default `shift = 0`, where `x$fit$parameters` equals `x$parameters`. Replacing `parameters <- .opal_fit_or(x$fit$parameters, x$parameters)` (`opal-residuals-v7.R:26`) with `parameters <- x$parameters` (ignoring the fitted fixed-effect MLE!) leaves every `method = "draw"` test passing.
  2. At `test-osa-v7.R:475-484`, `.opal_draw_chains()` runs on line 475 *before* `before <- TMB::config(DLL = "RTMB")` is recorded on line 482, so any idempotent config mutation by a real `SparseNUTS` run is already present in `before`.
- **Status:** Verified by inspection.
- **Suggested fix:** Pass a non-zero `shift` to `s301_attach(..., shift = 0.4)` (or use `s301_fit()`) in `"the draw has the distribution given all data, and the residuals are those at it"`, and record `before <- TMB::config(DLL = "RTMB")` before line 474.

---

## Nit

### N1. `inputs$outputs` is not cleared in `.opal_osa_v7()`, taping `ADREPORT()` quantities onto every OSA and draw runtime
- **Location:** `opal-residuals-v7.R:19` and `engine-objective.R:234-237`
- **What happens:** `.opal_object_inputs(x)` populates `inputs$outputs` from `x$config$outputs`. Unlike `.opal_make_tape_v7()` and `opal_mcmc()` (which suppress `inputs$outputs` via `.opal_objective_for_reports()`, see `engine-outputs.R:8-10`), `.opal_osa_v7()` leaves `inputs$outputs` populated across `.opal_draw_target()`, `.opal_index_residuals()`, `.opal_engine_composition_residuals()`, `.opal_given_before()`, and `.opal_trial()`, unnecessarily taping output series (such as numbers-at-age) onto every residual/MCMC tape.
- **Status:** Verified by inspection and R 4.6.2 check.
- **Suggested fix:** Add `inputs$outputs <- NULL` immediately after `inputs <- .opal_object_inputs(x)` in `.opal_osa_v7()`.

### N2. `max(q$monitor$rhat)` and `min(q$monitor$ess_bulk)` print `"NA"` in `osa_draw_unsettled` when one variable is `NA` alongside a large R-hat
- **Location:** `opal-osa-draw.R:36-41` and `opal-osa-draw.R:94-98`
- **What happens:** If one variable in `q$monitor` has `rhat = NA` (e.g. zero variance) while another has `rhat = 1.6`, `settled` correctly evaluates to `FALSE`, but `max(q$monitor$rhat)` without `na.rm = TRUE` yields `NA`, formatting the error as `"largest R-hat is NA ... smallest effective number of draws NA"` instead of reporting `1.6`.
- **Status:** Verified by inspection.
- **Suggested fix:** Require `!anyNA(q$monitor$rhat) && !anyNA(q$monitor$ess_bulk)` in `settled`, while computing `rhat` and `ess` for the message with `na.rm = TRUE` (guarded when all values are `NA`).

### N3. `bin_lower` / `bin_upper` under `tails = "accumulate"` and bin ordering of unused samples in `.opal_osa_composition_table()`
- **Location:** `opal-residuals-v7.R:251-285` vs `opal-residuals.R:221-223`
- **What happens:** `@details` states *"end bins that pool native tails (`minbin`/`maxbin`) extend to the ends of the native grid"*, whereas on v7 `inputs$schemes[[s]]$edges` holds `kept` (`min_size` to `max_size` upper edge) without extending end boundaries. Also, `out$left` (lines 267–285) assigns `bin = seq_along` in raw `cfg$data$compositions` row order rather than sorting unused samples by `d$bin_lower` as `.opal_engine_composition_records()` does.
- **Status:** Verified by inspection.
- **Suggested fix:** Note in `@section Models set up with engine = "event_walk"` that `bin_lower`/`bin_upper` report the kept bin edges (or extend end edges when `tails == "accumulate"`), and order `left <- left[order(id[left], d$bin_lower[left])]` before building `out$left`.

### N4. `.opal_counts_walked()` hardcodes `ytol = 25` for Dirichlet-multinomial evaluation counts
- **Location:** `opal-residuals-v7.R:470-472, 483-488` vs `engine-predict.R:342-350`
- **What happens:** When a Dirichlet-multinomial has tiny bin shapes `theta * p` (e.g. empty tail bins with `add_to_comp = 1e-8`), `.opal_count_walk()` increases `ytol` up to `650` across the whole count batch, whereas `.opal_counts_walked()` (and `.opal_trial()` at line 436) always uses `ytol = 25`, undercounting evaluations for bimodal beta-binomial bins.
- **Status:** Verified by inspection.
- **Suggested fix:** Use `.opal_count_walk()`'s `ytol` in `.opal_counts_walked()` and `.opal_trial()`.

---

## Design Questions (Non-Blocking)

1. **Single-observation uninformative random catchability under `method = "draw"`:** When an averaged catchability has no informative prior and only $n = 1$ index observation, $\log q \mid y_1 \sim N(y_1 - \eta_1, \sigma_1^2)$, so its fast residual $(y_1 - \eta_1 - \log q_{\text{draw}}) / \sigma_1 = -Z_0 \sim N(0, 1)$ is pure standard normal MCMC noise regardless of $y_1$ (whereas for $n \ge 2$, the $n - 1$ data degrees of freedom and $1$ drawn noise degree of freedom mix orthogonally so $r \sim N(0, I_n)$ still reflects relative misfit). Should an $n = 1$ uninformative catchability also be marked `"informs catchability"` under `method = "draw"`, or kept as $N(0, 1)$?
2. **Non-unit `lambda` on Dirichlet / Dirichlet-multinomial with random effects:** `.opal_warn_unweighted()` warns that Dirichlet and Dirichlet-multinomial residuals are computed without `lambda`. Under `method = "draw"`, however, `.opal_draw_random_effects()` draws the random effects from the *tempered* posterior (where Dirichlet/DM terms are weighted by `lambda`), and then evaluates PIT residuals under the *untempered* (`lambda = 1`) distribution (shrinking SDNRs when `lambda > 1` and inflating them when `lambda < 1`). Similarly, under `method = "one_step"`, `.opal_index_residuals()` conditions on `lambda`-weighted Dirichlet/DM terms while `.opal_engine_composition_residuals()` conditions on `lambda = 1` terms. Worth mentioning in the **Weights** bullet of `?opal_osa`.
3. **Merging partial `method = "one_step"` runs:** `?opal_osa` notes that chosen parts (`types`, `fleets`, `years`) can be calculated in parallel R sessions with identical numbers, and an interrupted multi-hour run loses in-progress work. Providing a small helper (or documented recipe) to combine disjoint partial `osa` results and recompute `.opal_osa_summary()` would make multi-session exact runs usable out of the box.

---

## Checked and Found Clean

- **Likelihoods, rounding, and PIT math (R7, R54, R56):**
  - Lognormal index residuals with `lambda` (`sd / sqrt(lambda)`), `extra_sd`, time-ordered `creep_step`, and `hyperstability` (`omega` under both `"centred"` and `"uncentred"` `V0`).
  - Sequential conditional binomial (multinomial), beta (Dirichlet), and saturating beta-binomial (Dirichlet-multinomial) PIT residuals; tail-accurate `qnorm` via `.opal_tail_residual()`; `add_to_comp` alignment between fit and residuals; `"accumulate"` vs `"truncate"` tails; sex-specific and length/weight compositions; largest-remainder rounding `.opal_integerize_composition()` to `floor(n + 0.5)` (after `n_cap`, `var_adjust`, and multinomial `lambda`); exclusion of count samples with `n < 1 - 1e-9` (`"sample size below 1"`) and Dirichlet bins with expected concentration `< 1e-4` (`"concentration below 1e-4"`).
  - Exact invariance of calculated residual numbers across `types`, `fleets`, and `years` subsets (both conditioning order and per-bin `runif` consumption `table$drawn & counts` stay aligned).
- **Averaged catchability and exact marginal OSA (`#415`, `#444`, R55):**
  - `.opal_informs_catchability()` and `.opal_default_prior_catchability()` accurately identify the first `lambda != 0` observation of each free map level of `log_cpue_q` without a user prior (treating opal's default wide uncentred prior `SD = 5` as uninformative while respecting user priors, shared catchabilities, fixed elements, and zero-weight priors), blank it with `"informs catchability: ..."`, and pass `given = r$obs[first]` into `.opal_predict_index()` so even earlier observations of other indices have a proper integral.
  - Walk failure detection via `.opal_read_walks()` / `.opal_walks_readable()`, step-halving and `ytol` extension up to `650` for outliers, dual logit-scale (`1` vs `0.6`) verification for Dirichlet integrals with `|z| > 1`, and `.opal_given_before()` pre-bin mode optimization prevent silent wrong residuals.
- **Draw mechanics, persistence, plots, and gates:**
  - Fixed elements in `map` (`NA`) keep their values in `.opal_draw_target()`; all-fixed `random` blocks drop cleanly to `"exact conditional CDF"` without sampling; estimated `sigma_r` and model bias-adjustment vectors are preserved; `TMB::config(DLL = "RTMB")` is restored via `on.exit()`; R-hat (`<= 1.1`) and bulk ESS (`>= 40`) cover all random effects plus `lp__`.
  - `.opal_sdnr()` and `.opal_osa_means()` handle `n = 0` and `n = 1` cleanly; `source` labels in `residuals`, `summary`, `plot_osa_residuals()`, and `plot_osa_sdnr()` survive `opal_save()` / `opal_read()` and `opal_update(x, outputs = ...)` without confusing draw residuals for exact OSA residuals; `0.2.0` engine parity and argument guards (`opal-gate.R`, `test-opal-gate.R`, `test-spec-301-gate.R`) are intact.
