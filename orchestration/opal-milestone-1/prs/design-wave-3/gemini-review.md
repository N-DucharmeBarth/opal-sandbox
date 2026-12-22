<!-- Gemini review of opal PR 367 (design-wave-3 52b9f1d4) with ENGINE-SPEC 7697b614, run by the user 2026-12-22; local paths shortened -->

# Design Consistency Review of `opal` — PR 367 (`fork/design-wave-3`)

## 1. Verdict

**No — not as currently specified, though the core event-walk architecture is sound and three targeted fixes unblock Stage 1b.**

The operator-walk engine, partition-axis state `N[age, p]`, linear-predictor version helper, and separation between configuration tables and `engine_inputs` fit together cleanly. However, three Stage 1b problems cannot be implemented consistently or violate the statistical-correctness rule as written:

1. **Default-preset composition floor vs. Dirichlet–multinomial integerisation, zero-sum predictions, and `#363` simulation (`B1`, `B2`).** Under the default preset (`distribution = "dirichlet_multinomial"`, $\theta$ estimated), `setup` adds `add_to_comp` to observed proportions and then integerises counts via `.opal_integerize_composition()`. Integerisation erases the floor from empty bins at small/moderate $n$ (re-introducing the exact one-sided floor bias `SD = 3.86` and biasing estimated $\hat{\theta}$ down by 35–65%, verified in R 4.6.2) and dumps phantom fish asymmetrically into bin 1 at larger $n$, making `#363`’s mandatory Stage 1b acceptance test (*"data simulated and refitted recover the parameters with a large constant"*) impossible to pass. Simultaneously, `R32`’s new formula `(y / sum(y) + a) / (1 + n_bin * a)` produces `0 / 0 = NaN` whenever `sum(y) == 0`, and `R54` requires a third runtime build (`"full"` with prediction floor `0`) that `R7`’s two-purpose builder (`"estimation"` | `"full"`) cannot represent.
2. **Mode-dependent recruitment bias adjustment across penalised fits, `opal_mcmc()`, and fixed/profiled deviations (`B3`).** [DESIGN.md](dev/DESIGN.md#L329-L330) writes the bias adjustment as `sigma_R^2 diag(M M')` where the engine multiplies by $0.5 \sigma_R^2$ (scaling by $\sigma_R^4$). Worse, [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L668-L669) (`R35`) switches `opal_mcmc(x)` to $b = 1$ on an `opal_obj` fitted as a penalised model ($b = \text{ramp}$), while `x` retains `random = character()` and `b = ramp` in `cfg$parameters` — causing every downstream posterior consumer (`opal_posterior()`, `opal_msy()`, `project_dynamics()`, `opal_check()`, and `get_*()` via `R25`) to evaluate MCMC draws under the penalised ramp instead of the $b = 1$ posterior they were sampled from.
3. **Automatic Contract v6 fit rebuild and `0.2.0` call form without `calendar`, `rdev_y -> rdev_est` translation, or `cfg$legacy` (`B4`).** Stage 1b removes `cfg$legacy` (`R1`) and routes `opal_obj(data, parameters, map)` and `opal_read()` of saved v6 fits through `opal_from_legacy()` (`R48`), but `opal_from_legacy()` requires an explicit `calendar` (`first_year`, `dt`) that neither 0.2.0 `data` lists nor saved v6 fits store (`wcpo_bet`, `opal_baseline`, and `io_yft` have `n_year = 268` or `256`, `n_season = 1`, `first_yr = 1`), `R33` renames `rdev_y` to `rdev_est` without migrating `x$fit` or `x$mcmc` parameter names, and dropping `cfg$legacy` alters half-integer DM counts and clamped `-999` selectivity priors under the legacy preset.

---

## 2. Ranked Findings

### Blocking

#### `B1` — Default-preset Dirichlet–multinomial integerisation negates the two-sided composition floor, biases $\hat{\sigma}_L$ and $\hat{\theta}$, and makes `#363`’s test fail

- **Side A (agreed decisions & Stage 1b test):**
  - [DESIGN.md](dev/DESIGN.md#L952-L953):
    > `| The default preset's composition likelihood is the Dirichlet-multinomial; the legacy preset keeps the multinomial (#246, 2026-12-15). ... |`
    > `| Under the default preset every composition dispersion parameter is estimated with the default prior ... |`
  - [DESIGN.md](dev/DESIGN.md#L978-L979):
    > `| Statistical correctness comes before computational gains, unless the project lead explicitly decides otherwise (2026-12-22) | Speed is no reason to accept a biased estimate (principle 2). First applied to the composition floor, next row |`
    > `| The composition floor stays on the observed compositions as well as the predicted ones, in the same form (#296, 2026-12-22) | With the same treatment on both sides a perfect prediction gives the best fit. On the predictions alone it biases the fit: in a test with 40 bins and a floor of 1e-3, an SD of 4.00 was estimated as about 3.9. ... The Dirichlet-multinomial rounds its data, which removes most of the floor from them (section 11) |`
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L910) (`#363` Done-when):
    > `| #363 opal_simulate() | Simulated data equal the values of the simulation build (R54) by record; data simulated and refitted recover the parameters with a large constant; a model with random deviations simulates and refits |`
- **Side B (Stage 1b specification & current integeriser):**
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L561):
    > `| "dirichlet_multinomial" | integer counts, concentration theta x p: the saturating form (SS3 CompError 2). Counts are made by largest remainders (.opal_integerize_composition()); a sample whose n rounds to 0 is skipped |`
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L582-L593) (`R54`):
    > `Under both presets setup adds the same constant to the observed proportions of each sample, by the default formula of R32 ... A prediction equal to the data then gives the best fit. ... Simulation for a refit draws from the prediction before the constant, y / sum(y), because setup adds it to the new data`
  - [prep-lf.R](R/prep-lf.R#L24-L25):
    > `order_index <- order(-(scaled - counts), seq_along(counts))`
    > `counts[order_index[seq_len(remainder)]] <- counts[order_index[seq_len(remainder)]] + 1L`
- **Why they conflict (concrete example & arithmetic):**
  Although [DESIGN.md](dev/DESIGN.md#L1117-L1121) lists unrounded DM as an open question, `ENGINE-SPEC.md` (`L561`, `R54`, `L910`) commits Stage 1b to integerised DM as the default preset while simultaneously asserting (*i*) `"A prediction equal to the data then gives the best fit"` (`R54`) and (*ii*) `"data simulated and refitted recover the parameters with a large constant"` (`L910`). Both assertions are mathematically false under integerised DM:
  1. On a 40-bin grid (`80:120` by `1 cm`, true $\mu = 100$, $\sigma = 4.00$, $\theta = 1000$, floor $a = 10^{-3}$), simulating 300 samples via `R54` (from unfloored $p_0$) and refitting after `R54` + `.opal_integerize_composition()` in R 4.6.2 gives:
     - At $N = 20, 50, 100$: every empty tail bin has $N \cdot a / (1 + 40a) \le 0.096$, which integerises back to `0`, leaving $a = 10^{-3}$ on predictions alone. Estimated $\hat{\sigma}$ is **`3.863`, `3.876`, `3.864`** (the exact one-sided bias `R54` claims to prevent), and jointly estimated $\hat{\theta}$ is **`353.9`, `400.8`, `495.1`** instead of `1000` (a 50–65% downward bias on effective sample weight).
     - At $N = 200$: all ~25 empty bins tie at remainder `0.1923`; `seq_along(counts)` breaks ties left-to-right, placing **`0.26` phantom fish per sample into bin 1 (`80–81 cm`) and `0.00` into bin 40 (`119–120 cm`)** (on a 5 cm `10:210` grid at $N = 100$, `1.00` phantom fish in `10–15 cm` and `0.985` in `15–20 cm` in every sample), while $\hat{\sigma} = 3.872$ and $\hat{\theta} = 652.8$.
     - Even for a single sample ($N = 100, \theta = 1000, a = 10^{-3}$), setting raw prediction $q$ equal to raw observed proportions gives $\text{NLL} = 17.14$, whereas a sharpened $q \propto \max(p_{\text{int}}(1 + B a) - a, 0)$ gives $\text{NLL} = 14.22$ (`2.92` NLL units better).
- **Status:** Verified (text, `R/prep-lf.R`, and R 4.6.2 simulation).
- **Smallest resolution:** Settle open question `#300` before implementing `#300`/`#363`: either evaluate `ddirmult` on continuous `n * p_obs_floored` via `lgamma` during estimation (using integer draws only in `simulate()`/`opal_osa()` with $a = 0$ on predictions during OSA), or set default `add_to_comp = 0` when `distribution = "dirichlet_multinomial"` (since $\theta p_b > 0$ is already finite wherever $p_b > 0$, or add a tiny guard `1e-15` inside `lgamma` only).
- **Decision needed:** Should the default Dirichlet–multinomial likelihood fit unrounded floored counts via the continuous gamma-function kernel (keeping integerisation for discrete OSA/simulation only), or keep integer counts and restrict `#363`’s large-floor recovery test to `"multinomial"` and `"dirichlet"`?

---

#### `B2` — `R32` divides `0 / 0` when predicted composition mass is zero, and `R54` requires a third runtime build absent from `R7`

- **Side A:**
  - [DESIGN.md](dev/DESIGN.md#L663) (Invariant 1):
    > `` `obj$fn(obj$par)` stays finite. ``
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L144-L154) (`R7`):
    > `The build purpose is an argument (new) of the runtime builder (.opal_obj_make_runtime() today): "estimation" or "full".`
    > `| | "estimation" | "full" |`
    > `| Used by | fits, profiles, MCMC, standard errors | opal_osa(), simulation (#363), any later residual method |`
    > `| Objective | the same, to 1e-10 relative | the reference |`
- **Side B:**
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L576-L580) (`R32`, matching [DESIGN.md](dev/DESIGN.md#L973)):
    > `With y the binned prediction and a the constant: default preset, added to proportions, so that its effect does not depend on count_units: p = (y / sum(y) + a) / (1 + n_bin * a)`
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L591-L597) (`R54`) and [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L902) (`#309`):
    > `Simulation for a refit draws from the prediction before the constant, y / sum(y), because setup adds it to the new data; a sample whose y is all 0 (legacy, R18) keeps the constant. simulate() on a tape draws from the probabilities of the density, constant included, so data for a refit come from a "full" build made with the constant on the predictions set to 0; its objective is not used.`
    > `| #309 removal | ... simulation from the build that keeps the constant (R54) |`
- **Why they conflict (concrete example):**
  1. **Zero-sum `NaN` in `R32`:** Under 0.2.0 (`(y + a) / sum(y + a)`), an all-zero binned prediction `y = 0` yields `1 / n_bin` whenever `a > 0`. Under `R32`’s `(y / sum(y) + a) / (1 + n_bin * a)`, `y / sum(y)` evaluates `0 / 0 = NaN` *before* adding `a`. Under the default preset, `sum(y) == 0` is reachable whenever `tails = "truncate"` ([CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L986)) and an extreme trial/MCMC selectivity or growth draw puts all predicted fish outside `[min_size, max_size]`, or when a `"fixed"` selectivity vector has zeros across the observed bins.
  2. **Contradictory runtime builder contract (`R7` vs. `R54`):** `R7` defines exactly two build purposes (`"estimation"` and `"full"`), stating `"full"` is used by both `opal_osa()` and simulation (`#363`) and has `"Objective: the reference"` (which includes `add_to_comp` on predictions). `R54` then requires simulation for a refit to build a *different* tape with prediction `add_to_comp = 0` (except on all-zero `y` samples, where `0 / sum(0)` in `R54`’s `y / sum(y)` would also be `NaN` without branching), while `#309` tests simulation from the `"full"` build that *keeps* the constant.
- **Status:** Verified (algebra and text of `R7`, `R32`, `R54`).
- **Smallest resolution:** Guard `R32` without AD branching as `s = sum(y); w = s / (s + 1e-30); p = (y / (s + 1e-30) + (1 - w) / n_bin + a) / (1 + n_bin * a)` (exact to `1e-30` when `s > 0`, uniform `1 / n_bin` when `s == 0`), and add `"simulation"` (or a `prediction_floor = TRUE/FALSE` argument) explicitly to `R7`’s runtime builder signature and cache key.

---

#### `B3` — Recruitment bias adjustment `b`: wrong $\sigma_R^2$ factor in `DESIGN.md`, and broken state/report consistency when `opal_mcmc()` runs on a penalised fit or when deviations are fixed

- **Side A:**
  - [DESIGN.md](dev/DESIGN.md#L329-L330) (`*(Proposed, #361)*`):
    > `The bias adjustment is then sigma_R^2 diag(M M'). Smooth bases would be further choices of M.`
  - [DESIGN.md](dev/DESIGN.md#L443-L448) (agreed):
    > `The lognormal bias adjustment b of recruitment depends on how the deviations are estimated. Deviations integrated out (Laplace) or sampled (MCMC) need the full adjustment, b = 1. ... A deviation fixed at 0 has b = 0.`
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L665-L669) (`R35`):
    > `*(proposed, #361)* In the first row b is diag(M M') over the estimated columns, under both presets. A deviation fixed at another value also has b = 0. Setup says when a ramp is set aside. opal_mcmc() samples the deviations, so its build uses the first row whatever mode the fit had.`
- **Side B:**
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L409):
    > `recruits(S, r, b) = alpha * S / (beta + S) * exp(r - b * 0.5 * sigma_r^2)`
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L164-L168) (`R9`) & [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L781-L782):
    > `Constants that setup or the builder derives from the parameter map (... the bias adjustment ...) are recomputed whenever the map, the random set or the estimation mode changes`
    > `All six functions are new (#311) and return a long data.frame from the numeric pass (R25), at the fit or per MCMC draw.`
  - [opal-validation.R](R/opal-validation.R#L289) (used by `opal_posterior()`, `opal_msy()`, `opal_check()`, and mirrored in `project_dynamics()`):
    > `object <- opal_rtmb(x, fresh = TRUE)`
- **Why they conflict (concrete example & algebra):**
  1. **Dimensional / smooth-basis contradiction:** With $z \sim \mathcal{N}(0, \sigma_R^2 I)$ and $\text{rdev} = M z$, $\text{Var}(\text{rdev}_i) = \sigma_R^2 \text{diag}(M M^\top)_i$, so the dimensionless multiplier $b_i$ in $\exp(\text{rdev}_i - 0.5 b_i \sigma_R^2)$ is $\text{diag}(M M^\top)_i$, **not** $\sigma_R^2 \text{diag}(M M^\top)_i$ (which multiplies by $\sigma_R^4$, e.g., $0.36^2 = 0.1296$ instead of $0.36$ at $\sigma_R = 0.6$). Furthermore, for smooth bases (`DESIGN.md` L330), $\text{diag}(M M^\top)_i \neq 1$, contradicting `b = 1` in `DESIGN.md` L445 and `ENGINE-SPEC.md` L661.
  2. **Penalised fit $\to$ `opal_mcmc()` mismatch (Part 2, Scenario 1):** Take IO yellowfin fitted as a penalised model (`random = character()`) with a Methot–Taylor bias ramp $b_t \in [0, 0.85]$ stored in `cfg$parameters`. Calling `opal_mcmc(x)` builds a sampler tape with $b = 1$ (`R35`), which shifts $B_0$ by 2–9% ([DESIGN.md](dev/DESIGN.md#L969)) — so (*a*) `init = "last.par.best"` starts chains at the optimum of a different objective while sharing `x$identity$target`, and (*b*) because `x` still has `random = character()` and `cfg$parameters` still holds `b = ramp`, every downstream call (`opal_posterior(x)`, `opal_msy(x, uncertainty = "mcmc")`, `project_dynamics(x, uncertainty = "mcmc")`, `opal_check(x)`, and `get_ssb(x)`/`get_recruitment(x)` on MCMC draws) rebuilds `x`’s default runtime (`b = ramp`) and computes trajectories and reference points inconsistent with the sampled posterior!
  3. **Non-zero fixed deviations & likelihood profiles:** `DESIGN.md` L324 & L447 set $b = 0$ only for a deviation `"fixed at 0"`, whereas `ENGINE-SPEC.md` L667 (`*(proposed, #361)*`) sets $b = 0$ for `"A deviation fixed at another value"` (in row 1 only, leaving row 2’s penalised table at L662 saying `"0 for a deviation fixed at 0"`). If a user fixes deviations at non-zero fitted values via `init_from()` + `estimate = FALSE`, or profiles a deviation via `opal_profile()` (which maps the profiled element to `NA`, triggering `R9`), flipping $b_i$ from $1$ to $0$ jumps recruitment by $\exp(+0.5\sigma_R^2) = +19.7\%$ (at $\sigma_R = 0.6$) at the exact same parameter vector.
- **Status:** Verified (algebra, `DESIGN.md`, `ENGINE-SPEC.md`, and `R/opal-validation.R`).
- **Smallest resolution:** Drop `sigma_R^2` in `DESIGN.md` L330 (write `b = diag(M M')`, noting `b = 1` holds when rows of $M$ are unit indicators); pass `mode = "mcmc"` into the runtime builder and `R25` numeric pass whenever evaluating `x$mcmc` draws (and keep `b` frozen during `opal_profile()`, as `.opal_runtime_data()` already freezes `prior_mapped_only` at [lambdas.R](R/lambdas.R#L134-L135)); and settle `b` for deviations fixed at non-zero values across both estimation modes.
- **Decision needed:** When a recruitment deviation is fixed at a **non-zero** value (e.g. via `init_from()`), should its bias adjustment `b` be `0` (treating the fixed value as log-median / deterministic offset) or keep the row's `recruitment_bias_adjustment` value (so fixing an estimated deviation at its MLE preserves predicted recruitment)?

---

#### `B4` — Stage 1b cannot rebuild saved v6 fits or run `opal_obj(data, parameters, map)` automatically through `opal_from_legacy()` as specified

- **Side A (agreed decisions & invariants):**
  - [DESIGN.md](dev/DESIGN.md#L964) (`#293`):
    > `| Stage 1b replaces the 0.2.0 engine and moves to contract v7; v6 fits and the 0.2.0 call form are rebuilt through opal_from_legacy() (#293, 2026-12-15) | One engine; users who need the old one stay on 0.2.x |`
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L47-L49) (`R1`) & [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L840-L843) (`R48`):
    > `R1. One engine. The new engine replaces opal_model(); the 0.2.0 engine, the adapter (.opal_adapter()) and the legacy record (cfg$legacy) are removed at the end of the stage (#309, section 11).`
    > `R48. The call form opal_obj(data, parameters, map) goes through opal_from_legacy() and the new engine, with a message. A saved v6 fit is detected on reading, rebuilt the same way from its stored inputs, evaluated at its stored estimates, and its differences reported *(proposed, #309)*.`
- **Side B (`CONFIG-SPEC.md`, `ENGINE-SPEC.md`, and `R/`):**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1822-L1823) & [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2045-L2047) (and [opal-legacy.R](R/opal-legacy.R#L218-L220)):
    > `opal_from_legacy(data, calendar, parameters = NULL, map = NULL, bounds = NULL, random = character(), phases = NULL)`
    > `The 0.2.0 model "year" y is a step: wcpo_bet, opal_baseline and io_yft are quarterly (n_year 268, 268, 256 with n_season = 1; M already per quarter), opakapaka annual.`
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L613-L616) (`R33`):
    > `z, named rdev_est (new) in the parameter list under both presets, replaces rdev_y as the estimated vector (0.2.0's random = "rdev_y" is translated on import)`
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1569-L1578) & [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2301):
    > `when the source's prior is centred elsewhere, as 0.2.0's normal(0, 2) is on every slot, only the value moves and the prior term changes once the tables are recomputed ... The adapter's legacy record restores the engine values for an unedited row`
    > `| io_yft | lf_obs_ints, lf_n_int, lf_n_int_fi | integer counts differ by 1 where the effective n is a half-integer (15 of 1114 io_yft samples; 15 of 43446 cells of its lf_obs_ints) |`
- **Why they conflict (concrete example, Part 2 Scenario 6):**
  1. **Missing `calendar` / `dt`:** Neither `opal_obj(data, parameters, map)` nor a saved v6 `opal_obj`/`opal_fit` carries `calendar` or `dt` (unless built via Stage 1a `opal_setup()`, which saved 0.2.0–0.2.3 fits were not). On a quarterly v6 fit (`wcpo_bet` or `io_yft`, `n_year = 268`, `n_season = 1`, `first_yr = 1`), `opal_from_legacy()` errors without `calendar`, and any fallback `list(first_year = max(1L, data$first_yr), dt = 1)` mislabels 268 quarters as years `1..268` and 40 quarterly age classes as `1..40` years in every `get_*()` table and plot (and fails outright if `first_yr <= 0`).
  2. **Unmigrated parameter names in `fit` and `mcmc`:** `R33` renames `rdev_y` to `rdev_est` under both presets, but `R48` says only `"evaluated at its stored estimates"`. Stored v6 `x$fit$opt$par`, `x$fit$parameters`, `x$fit$last_par_best`, and `x$mcmc$samples`/`par_names` hold `"rdev_y"`, which fails `validate_opal_obj()` ([opal-object.R](R/opal-object.R#L257-L260)) and `.opal_posterior_context()` ([opal-validation.R](R/opal-validation.R#L290-L291)).
  3. **Invariant 4 loss on removing `cfg$legacy` (`R1`):** Without `cfg$legacy`, a v6 Dirichlet–multinomial fit with half-integer effective $n$ changes 15 sample counts on round-trip (`CONFIG-SPEC.md` L2301), a v6 model with `-999` selectivity sentinels and default `normal(0, 2)` priors changes `lp_prior` by `((-700)^2 - (-999)^2) / 8 = -61,625.1` per clamped slot (`CONFIG-SPEC.md` L1569–1578), and a v6 `cpue_data` with duplicate `(index, ts, month)` rows fails `data_duplicate` in `opal_data()`.
- **Status:** Verified (text and `R/opal-legacy.R`, `R/opal-object.R`, `R/opal-io.R`).
- **Smallest resolution:** Specify in `R48` (*a*) the default `calendar` used when `opal_obj(data, ...)` or `opal_read(v6)` lacks one (`list(first_year = 1L, dt = 1)` with a message telling the user how to supply `calendar` for sub-annual 0.2.0 models, plus bundled-model recognition if stored in `x$configuration$model`), (*b*) renaming `rdev_y` $\to$ `rdev_est` inside `x$fit` and `x$mcmc` during v6 rebuild, and (*c*) adding DM half-integer rounding, `-999` sentinels, and duplicate `(index, ts)` rows to `R48`/`R49`’s documented rebuild differences/errors.

---

#### `B5` — Unbounded MCMC (`#365`) produces negative recruitment and `NaN` selectivity on `steepness` (`log_h`) and `sel_double_normal()`, refuting Decision `#365`’s premise

- **Side A (agreed decision):**
  - [DESIGN.md](dev/DESIGN.md#L498-L503) & [DESIGN.md](dev/DESIGN.md#L963):
    > `Bounds are a device of the optimiser, not part of the model. Today opal_mcmc() passes them to the sampler. It will sample without them (#365): every sampled parameter will need a proper prior, the share of draws outside the fit's bounds will be reported, and a bound will apply only where it is declared as part of a prior. This follows the harvest-rate cap, because unbounded draws can reach infeasible catch.`
    > `| MCMC will use no optimiser bounds and will need a proper prior on every sampled parameter (#365, 2026-12-18); this follows the harvest-rate cap (2026-12-20) | Bounds are a device of the optimiser; without the cap, unbounded draws can give NaN |`
- **Side B (`CONFIG-SPEC.md` & `R/`):**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L846-L850) & [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1088):
    > `steepness | proportion | log (log_h)`
    > `For a log-transformed parameter, a "lognormal" prior on the table value is a normal prior on the estimation scale ... Other prior types on log-transformed parameters are rejected (setup_prior).`
  - [dynamics.R](R/dynamics.R#L98-L99) & [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L409):
    > `alpha <- (4 * h * R0) / (5 * h - 1); beta <- (B0 * (1 - h)) / (5 * h - 1)`
    > `recruits(S, r, b) = alpha * S / (beta + S) * exp(r - b * 0.5 * sigma_r^2)`
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1353-L1368) (`sel_double_normal()`):
    > `the engine divides by 1 - exp(-d^2 / upselex), which is 0 at d = 0 and loses every digit below d / width of about 1e-8; spec-check.R: NaN at xmin and at xmin + 1e-9 s ... for an interior peak the engine is finite to p = 37 and NaN from 38`
- **Why they conflict (concrete example, Part 2 Scenario 1):**
  Decision `#365` assumes that once the harvest-rate cap is in place, removing optimiser bounds leaves the objective finite under proper priors, and that domain bounds can be declared on priors. Neither holds:
  1. **Steepness (`h`):** `steepness` is estimated on `"log"` (`log_h` $\in (-\infty, \infty) \implies h \in (0, \infty)$); `"logit"` on steepness is rejected (`setup_transform`), `"beta"` prior on `"log"` is rejected (`setup_prior`), and `cfg$parameters` has no columns to declare truncation bounds on a prior. Under any `"lognormal"` prior on `steepness`, unbounded NUTS draws with $h > 1$ make $\beta < 0$ (producing negative recruits or a pole when $S = -\beta$ during the walk, where `recruits()` has no floor), and draws with $h \le 0.2$ make $5h - 1 \le 0$ ($\alpha \le 0$).
  2. **Double-normal selectivity (`NaN` inside prior support):** The default location prior on `peak` is `normal(start, 2 * s)` (e.g. `132.5 +- 114.0 cm` on IO yellowfin’s `12.5–202.5 cm` grid), which places positive density across `xmin = 12.5 cm` (`~14.6%` below `xmin`), and `setup_selectivity_value` guards only `init`, not MCMC draws. Any NUTS proposal within `1.3e-8 * width` of `xmin` (or warmup proposal with log-width slot $p \ge 38$) evaluates `0 / 0 = NaN` in `sel_double_normal()` ([selectivity.R](R/selectivity.R#L223-L224)). (Richards growth with `A1 > min_age` also yields `NaN` for $L_1^b + (L_2^b - L_1^b)\text{frac} < 0$, [growth.R](R/growth.R#L100-L106).)
- **Status:** Verified (algebra, `CONFIG-SPEC.md`, `R/dynamics.R`, `R/selectivity.R`, `R/growth.R`).
- **Smallest resolution:** Before `#365`, (*a*) reparameterise estimated `steepness` onto `(0.2, 1)` via shifted logit (with `"logitnormal"`/`"beta"` prior) or add prior-support bound columns, and (*b*) make `sel_double_normal()` smooth through `d = 0` (e.g. replace `(exp(-t1^2 / u) - exp(-d^2 / u)) / (1 - exp(-d^2 / u))` using `expm1` with a smooth floor on `d^2 / u`).

---

#### `B6` — Switching `catch_method` alone (`Invariant 7`) breaks `timing.fraction_end`, composition forms, and `"pope"`’s unpenalised cap

- **Side A (agreed invariant & decisions):**
  - [DESIGN.md](dev/DESIGN.md#L367-L369) & [DESIGN.md](dev/DESIGN.md#L679-L681) (Invariant 7):
    > `7. The catch method is a setting. Changing it changes nothing else in the configuration, and catch is treated consistently with catch weight and compositions under every method.`
  - [DESIGN.md](dev/DESIGN.md#L382-L384) (`"pope"`):
    > `Its smooth harvest-rate cap keeps the objective finite but misses infeasible catch silently, so unmet catch is reported as a diagnostic;`
- **Side B (`CONFIG-SPEC.md` & `ENGINE-SPEC.md`):**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L570-L571) & [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1926):
    > `fraction_end | dbl | yes | NA | Interval end for continuous (> fraction, <= 1); NA for pulses and records`
    > `setting() | setting(cfg, name, value, target = NA) | settings row of (name, target), replaced or added`
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L228-L233) (`R12`):
    > `A removal is instantaneous (fraction_end NA) or owns the interval to fraction_end. ... timing.fraction_end already carries the difference, so no configuration table changes.`
- **Why they conflict (concrete example, Part 2 Scenario 5 & Part 3):**
  1. **Structural conflict on `cfg$timing`:** Build a model with `catch_method = "harvest_rate"` (`cfg$timing` has `fraction = 0, fraction_end = NA`). Call `setting(cfg, "catch_method", "pope")`: `cfg$timing` is untouched, so `"pope"` stays at `fraction = 0` rather than Pope’s catch-weighted month midpoint ([CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1778-L1785)). Next call `setting(cfg, "catch_method", "continuous")`: `cfg$timing` still has `fraction_end = NA` (or `fraction = 0.375, fraction_end = NA` if started from `"pope"`), which `R12` classifies as an *instantaneous* removal, while starting from `"continuous"` (`fraction = 0, fraction_end = 1`) and switching to `"pope"` leaves `fraction_end = 1`, which `CONFIG-SPEC.md` L571/L2544 forbids for pulses!
  2. **Statistical error on `"pope"` without an infeasible-catch penalty (`DESIGN.md` L382–384):** Unlike `"harvest_rate"` (`R29`) and `"continuous"` (`DESIGN.md` L373), `"pope"` *"misses infeasible catch silently"* with **no penalty** in the objective. In optimisation or unbounded MCMC (`#365`) with uncentred free $q$, $B_0 \to 0$ caps harvest rates below 1, silently drops >99% of the known catch at zero objective cost, and fits relative indices/compositions on a collapsed stock.
- **Status:** Verified (text of `DESIGN.md`, `CONFIG-SPEC.md`, `ENGINE-SPEC.md`).
- **Smallest resolution:** Let `setup` derive default pulse/interval timing from `catch_method` for `timing` rows whose `origin` is `"default"` (rather than baking method-specific `fraction`/`fraction_end` into `cfg$timing` at `opal_config()`), and apply the same infeasible-catch penalty (`R29`) to `"pope"` pulses as to `"harvest_rate"`.

---

### Should-Fix

#### `S1` — Event order at `f < 1` (`settlement` before `spawning`) contradicts `recruitment()`’s default `delay = 0, fraction = spawning_fraction`

- **Quotes:**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L301-L304) & [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L219-L222) (`R10`):
    > `At a fraction below 1: settlement, spawning, index and snapshot records, removal. ... At fraction 1: (movement, stage 11b), ageing, spawning, settlement.`
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L717-L718) & [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1910):
    > `delay | int | yes | no | 0 | Steps from the spawning event to settlement`
    > `fraction | dbl | yes | no | spawning fraction | Settlement fraction in the settlement step`
    > `recruitment(cfg, pool = "stock", delay = 0L, fraction = NULL, ...): ... fraction = NULL is the pool's spawning fraction`
- **Why they conflict:** At `f = 1`, `spawning` runs before `settlement`, so `delay = 0` reads that instant’s `SB[k]`. At any `f < 1` (including `f = 0`, the candidate new-engine default in [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2605-L2607), or `spawning(cfg, fraction = 0.5)` followed by `recruitment(cfg)`), `settlement` runs *before* `spawning`, so step $s$’s spawning output has not been recorded yet (`SB[k]` is step $s - 1$’s!). Moreover, neither `recruitment()` ([opal-verbs.R](R/opal-verbs.R#L487-L494)) nor `opal_setup()` rejects acausal `delay == 0 && fraction < spawning_fraction`.
- **Status:** Verified (`CONFIG-SPEC.md`, `ENGINE-SPEC.md`, `R/opal-verbs.R`).
- **Smallest resolution:** Order `spawning` before `settlement` at `f < 1` as well as at `f = 1` (if `spawning_potential[1] == 0`, simultaneous settlement does not affect `SB`; if `spawning_potential[1] > 0`, new recruits should not spawn at age 0 on the day they settle), and reject `delay == 0 && fraction < spawning_fraction` in `opal_setup()`.

---

#### `S2` — `settlement` operator overwrites `N[1] = ...` instead of adding fish (`+=`)

- **Quotes:**
  - [DESIGN.md](dev/DESIGN.md#L277):
    > `| Inflow | adds fish | settlement of recruits, distributed across the partitions they enter |`
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L402-L403):
    > `settlement: N[1] = share * recruits(SB[k], rdev[i], b[i])`
    > `N0[1] = share * recruits(SB0[k], rdev[i], b[i])`
- **Why they conflict:** Overwriting `N[1]` works only when there is a single settlement event per step into an empty `N[1]` right after `ageing`. Under protracted spawning ([DESIGN.md](dev/DESIGN.md#L318): multiple settlement fractions within one step) or two spawning pools settling into overlapping partitions, `N[1] = ...` wipes out survivors of earlier settlement events in the same step; and in Step 1 when settlement occurs at $f \in (0, 1)$, it destroys `Ninit[1]`.
- **Status:** Verified (text of `DESIGN.md` and `ENGINE-SPEC.md`).
- **Smallest resolution:** Change `ENGINE-SPEC.md` L402–403 to `N[1, g] = N[1, g] + share * recruits(...)` (and `N0[1, g] = N0[1, g] + ...`), since `ageing` already zeros `N[1]` at `f = 1`.

---

#### `S3` — `CONFIG-SPEC.md` forbids `parameters.share` across versions from Stage 1b, contradicting Decision `#296` and `ENGINE-SPEC.md` `R16`

- **Quotes:**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L965-L967):
    > `share exists for 0.2.0 map levels (imports keep them). From stage 1b, share is only for elements within one version; mirrors between targets go through version_map (by_mirror()).`
  - [DESIGN.md](dev/DESIGN.md#L981) & [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L301-L303) (`R16`):
    > `| One estimated value can be shared by several selectivity versions (share; #296, 2026-12-22) | IO yellowfin uses it; merging the versions would drop prior terms |`
    > `R16. share across versions stays. parameters.share remains valid between rows of different versions after stage 1b`
- **Why they conflict:** Two implementers reading `CONFIG-SPEC.md` 5.9 vs. `ENGINE-SPEC.md` `R16` will build opposite `opal_setup()` checks, because `ENGINE-SPEC.md`’s Precedence table ([ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L83-L94)) lists every superseded sentence of `CONFIG-SPEC.md` *except* section 5.9 (and also omits `CONFIG-SPEC.md` L1813/L2453 where `min_age` has no `opal_config()` argument and `verb_setting_read_only` says `"min_age follows dt"`, superseded by `R43`). Note also the statistical side-effect (open in [DESIGN.md](dev/DESIGN.md#L1114-L1116)): until shared priors are deduplicated under the default preset, `share` across $m$ fleets multiplies the log-prior by $m$ (shrinking SD by $1/\sqrt{m}$), making `share` and `by_mirror()` give different posteriors for the same fishery mirror.
- **Status:** Verified (`CONFIG-SPEC.md`, `DESIGN.md`, `ENGINE-SPEC.md`).
- **Smallest resolution:** Add `CONFIG-SPEC` sections 5.9 (`share` across versions) and 6.1/9.3 (`opal_config(min_age = )`) to `ENGINE-SPEC.md`’s Precedence table (L83–94) and update `CONFIG-SPEC.md` L966–967.

---

#### `S4` — Stage 1a table-reservation decision (`#285`) fails for selectivity deviations, survival deviations, and multi-pool `outputs`

- **Quotes:**
  - [DESIGN.md](dev/DESIGN.md#L946) (`#285`):
    > `| Configuration table formats of planned features are reserved in stage 1a, and setup rejects them, naming the stage that adds them where one is set (#285, #243, 2026-12-14) | Later stages need no change to the configuration's format for them, for example spline knots, movement and initial catch. ... |`
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L760-L765), [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L789-L793), [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1914), & [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1060-L1064):
    > `parameters` key: `(quantity, parameter, version, target, group, index)`; `"a row of a versioned quantity is keyed by version, never by target ... a target of the wrong kind is setup_reference"`; `by_devs()` writes `<quantity>_deviation (one per step ... index = step)`.
    > `outputs`: `target | NA = the population; a fleet or index for a per-fleet quantity`; `by_partition | Per partition`.
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L977):
    > `survival_deviation rows have one index per step, but DESIGN.md section 5.6 has process error on numbers at age, one value per age and step. Proposed: index stays the step and a new key column holds the age, with a config_format step`
- **Why they conflict (Part 2 Scenarios 1, 4, 8):**
  1. **Selectivity deviations (Stage 5, Scenario 1):** `.opal_write_deviations()` ([opal-verbs.R](R/opal-verbs.R#L1694-L1695)) writes one `selectivity_length_deviation` row per `(version, step)` with `index = step` and `target = NA`. Because selectivity has multiple slots (`l50` and `l95_minus_l50`, 6 double-normal slots, or $K$ spline knots) and `index` is already `step`, `cfg$parameters` cannot identify which slot varies or hold deviations on two slots without colliding on the primary key (`setup_duplicate`), requiring a new column or parameter-naming change (`config_format` bump; [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L2634-L2636) notes this is unresolved, but `DESIGN.md` Section 11 omits it).
  2. **Survival deviations (Scenario 8):** As `ENGINE-SPEC.md` L977 admits, `survival_deviation` lacks an `age` key column, also requiring a `config_format` bump.
  3. **Multi-pool `outputs` (Stage 7 / Scenario 4):** `get_ssb()` reports by `pool` ([ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L791)), because `SSB`, `SB0`, and depletion belong to spawning pools (e.g. female biomass in `"north"` vs. `"south"`), not individual partitions (`female_north` vs. `male_north`). Yet `cfg$outputs` allows `target` only for a fleet or index (`setup_reference` rejects a pool name, [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1061)), so per-pool `ADREPORT` series cannot be requested without changing `outputs`’s `target` rule.
- **Status:** Verified (`DESIGN.md`, `CONFIG-SPEC.md`, `ENGINE-SPEC.md`, `R/opal-verbs.R`).
- **Smallest resolution:** Qualify Decision `#285` in `DESIGN.md` L946 for selectivity-slot and survival-age deviations (or encode slot in `parameter` as `selectivity_<slot>_deviation`), and widen `outputs.target` in `CONFIG-SPEC.md` L1061 to accept a `pool` name for spawning/recruitment quantities.

---

#### `S5` — `vulnerable_biomass` for a `fleet` is enabled in Stage 1b (`#303`), but the walk has neither an event nor a time definition for it

- **Quotes:**
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L71) & [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L815-L818) (`R45`):
    > `| stage_outputs | all but fishing_mortality_* | fishing_mortality_* (stage 3) | #303 |`
    > `R45. ... vulnerable_biomass (fleet or index) is evaluated at the observation time.`
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L207-L216) (Events) & [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L393-L405) (Pseudocode):
    > Events are `settlement`, `spawning`, `index`, `snapshot`, `removal`, `survival`, `ageing`, `terminal`; only `index` computes `V[row] = sum(N * sel * w) + 1e-6`.
- **Why they conflict:** When `outputs` has `quantity = "vulnerable_biomass", target = "<fishery_fleet>", adreport = TRUE` (allowed by `#303` in Stage 1b), a fishery has no unique "observation time": it may have no compositions in most steps, both length and weight compositions (at different fractions from Stage 6), or catch only. Furthermore, no operator in Section 4.2 records vulnerable biomass per fleet and step on the tape (and `index` adds `+ 1e-6`, whereas it is unstated whether reported `vulnerable_biomass` includes `+ 1e-6`).
- **Status:** Verified (`ENGINE-SPEC.md` Sections 1, 3.1, 4.2, 10.2).
- **Smallest resolution:** Define `vulnerable_biomass` in `R45` and Section 3.1/4.2: for `target = <index>`, report `V[row] - 1e-6` at each `index_records` row; for `target = <fleet>`, add a record event (or specify whether it is evaluated at catch removal events, composition events, or start of step).

---

#### `S6` — Two incompatible state-space formulations in `DESIGN.md` (`N` as random states vs. `survival_deviation` innovations), and `N0` is undefined when recruits are random states

- **Quotes:**
  - [DESIGN.md](dev/DESIGN.md#L244-L247) (`*(Proposed, #296)*`) & [DESIGN.md](dev/DESIGN.md#L330-L331) (`*(Proposed, #361)*`):
    > `In a state-space model the history of numbers at age is the random effect: it lives in the parameter vector, and each state operator reads one step of it, so both modes use the same operators.`
    > `In a state-space model the recruits are random states and the map is not used.`
  - [DESIGN.md](dev/DESIGN.md#L482-L485) (agreed) & [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L376-L381) (`R21`, `R22`):
    > `Process error enters through recruitment deviations, deviations on any versioned quantity, and survival process error on numbers at age. Each can be a random effect integrated out by the Laplace approximation, or a penalised fixed effect, on the same model.`
    > `R21. The unfished numbers are walked beside the fished ones and stay on the tape: dynamic depletion is a default output with a standard error.`
- **Why they conflict (Part 2 Scenario 8):**
  1. If the parameter vector holds **process-error innovations** (`survival_deviation` and `recruitment_deviation`, L482–485), then $N_t$ is a recursive function of all prior innovations and catches, so the Laplace Hessian is **dense** (contradicting [DESIGN.md](dev/DESIGN.md#L1032-L1033): `"its Hessian stays sparse"`), and the recruitment map *is* used.
  2. Conversely, if the parameter vector holds the **state $\log N_{t,a,p}$** (L244–247, L330–331, giving a sparse Markovian Hessian), (*a*) the forward operators cannot run unchanged (`R22`) without an added transition-density / state-reset step comparing predicted post-transition $\hat{N}_{t+1}(N_t)$ against parameter $N_{t+1}$, (*b*) the dynamic unfished trajectory `N0` (`R21`, [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L403) `N0[1] = share * recruits(SB0[k], rdev[i], b[i])`) has **no `rdev` or survival innovations** to apply when recruits and numbers are random states rather than deviations, and (*c*) where the harvest-rate cap binds during inner Newton iterations on $N$, `hmax = max(H)` has a discontinuous first/second derivative at age ties (confirmed in R 4.6.2: gradient jumps from `0.418` to `-0.001` across a `1e-7` tie perturbation, breaking Laplace’s outer gradient of $\frac{1}{2}\log\det H_{\text{inner}}$) and `posfun` adds an unnormalised penalty to the latent-state density.
- **Status:** Verified (text and R 4.6.2 RTMB tape check).
- **Smallest resolution:** Clarify in `DESIGN.md` 5.1/5.6 whether the planned state-space mode parameterises latent states $\log N_{t,a,p}$ (with a transition-density operator and implied innovations driving `N0`) or innovations $\varepsilon_{t,a,p}$, and note that a state-space mode requires a smooth `logsumexp` cap rather than `max(H)`.

---

#### `S7` — Section 2’s April 2027 freeze scope contradicts Section 8.3’s schedule, and April Blue Shark lacks Stage 9 (`Initial state over one cycle`), breaking Invariant 11

- **Quotes:**
  - [DESIGN.md](dev/DESIGN.md#L81-L88) (Section 2):
    > `| 2. Fishing mortality formulations | Pope's approximation and continuous F via the Baranov catch equation ... |`
    > `| 3b. Regional partition | Regions with movement, and region-specific fishing and recruitment ... |`
    > `Tasks 1 to 3 must be completed, tested and frozen in a versioned release before the ISC SHARKWG assessment meeting in the last week of April 2027.`
  - [DESIGN.md](dev/DESIGN.md#L864-L865) & [DESIGN.md](dev/DESIGN.md#L878-L883) (Section 8.3):
    > `The work plan itself allows the regional partition to finish after April, because the blue shark model does not need it.`
    > `| May to July | Projections (stage 2, in time for the ISC plenary); areas and movement (stage 11b) ... |`
    > `| September to November | ... continuous F in full (stage 10); stage 9; cubic-spline selectivity |`
  - [DESIGN.md](dev/DESIGN.md#L690-L692) (Invariant 11) & [DESIGN.md](dev/DESIGN.md#L176):
    > `11. One survivorship calculation serves the initial state, the unfished state, reference points and projections, so equilibria match the dynamics.`
    > `NPO blue shark (ISC) | ... Two sexes ... spawning and settlement in different months ... SS3 hybrid F. ... MSY reference points. | 2027 Task 4: frozen release before late April`
- **Why they conflict (Part 1b & Part 2 Scenario 3):**
  1. **Direct contradiction between Section 2 and Section 8.3:** Section 2 L87–88 requires all of Tasks 1–3 (including Task 3b Regional partition and full Task 2 validated continuous F) frozen before late April 2027, whereas Section 8.3 moves Regional partition (Stage 11b) to May–July and full continuous F (Stage 10) to September–November.
  2. **Stage dependency inversion for April Blue Shark:** Section 8.3 builds Stages 6, 7, 8, 11a, and a continuous-F prototype in March–April, while deferring **Stage 9 (`Initial state over one cycle`)** to September–November (and leaving `opal_msy()` unscheduled until `"Later"`, L842). Without Stage 9, the April release still uses Stage 1b’s `R23` (`get_initial_numbers()`: 1-partition, start-of-step pulse `initial_f`, full-year $e^{-M_1}$ on age class 1, spawning at `f = 1`) and 0.2.0’s `opal_msy()` ([opal-reference-points.R](R/opal-reference-points.R#L59), single-sex pulse harvest). On Blue Shark (2 sexes, mid-year spawning, settlement at $f_{\text{settle}} \in (0, 1)$ in the next year, continuous F), `Ninit0` will not be in equilibrium with the event walk (`SB0` drifts from `B0` at $r = 0$, breaking Invariant 11) and `opal_msy()` cannot run on two sexes or continuous F. Likewise, Section 8.2 lists analytic catchability at `"With stage 1a or 4"` ([DESIGN.md](dev/DESIGN.md#L823)) and 11 lines later at `"Stage 8"` ([DESIGN.md](dev/DESIGN.md#L834)), and lists cubic-spline selectivity (`#305`) as `"Needed by: Blue shark"` yet `"After April"` ([DESIGN.md](dev/DESIGN.md#L833)).
- **Status:** Verified (`DESIGN.md` Sections 2, 3, 6, 8.2, 8.3; `R/opal-reference-points.R`).
- **Smallest resolution:** Amend `DESIGN.md` L87–88 to say `"Tasks 1, 2 (prototype) and 3a"`, fix L823 to `"Stage 8 (extra SD already in 0.2.0)"`, clarify whether Blue Shark needs `#305` splines in April, and bring one-cycle unfished/initial-F survivorship (the core of Stage 9 + 2-sex/continuous-F `opal_msy()`) into the March–April Stage 7/11a scope so Invariant 11 holds at the April freeze.

---

#### `S8` — `DESIGN.md` calls `var_adjust` a "sample-size multiplier", whereas `CONFIG-SPEC.md` and `R/` implement it as a divisor

- **Quotes:**
  - [DESIGN.md](dev/DESIGN.md#L556-L557) & [DESIGN.md](dev/DESIGN.md#L576) (also L177, L757, L822):
    > `- weights(), for likelihood weights and sample-size multipliers (the likelihood table)`
    > `| likelihood | data component × target (lambdas, sample-size multipliers) |`
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L982) (and [prep-lf.R](R/prep-lf.R#L69-L70)):
    > `| var_adjust | dbl | | yes | 1 | Compositions: effective n = min(n, n_cap) / var_adjust |`
- **Why they conflict:** In SS3, `Var_Adj` multiplies input $N$ (`n_eff = n * mult`), whereas in `opal` (`CONFIG-SPEC.md` L982, `R/prep-lf.R` L69) `var_adjust = 2` *halves* effective $n$ (`n / 2`). Calling it a "sample-size multiplier" in `DESIGN.md` will cause SS3 converter authors (Stage 4) or users to invert weights by $1 / \text{var\_adjust}^2$. (`DESIGN.md` L576 also omits `× partition group` from `likelihood`’s key.)
- **Status:** Verified (`DESIGN.md`, `CONFIG-SPEC.md`, `R/prep-lf.R`).
- **Smallest resolution:** Replace `"sample-size multipliers"` in `DESIGN.md` L556, L576 (or distinguish SS3 multipliers converted to `1 / multiplier` in `var_adjust`), and update L576’s key to `data component × target × partition group`.

---

#### `S9` — Format-2 migration (`R41`) changes default-preset model numerics without a setting to preserve Stage 1a behaviour

- **Quotes:**
  - [DESIGN.md](dev/DESIGN.md#L945):
    > `| The configuration's tables record their format in config_format, separate from the model contract (#285, 2026-12-14) | A change of the tables' meaning need not make stored fits stale |`
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L728-L729) & [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L742-L745) (`R41`):
    > `R41. *(proposed, #302)* opal_setup() migrates a format 2 configuration, with a message. Migration does not change the model silently:`
    > `The changes of R49 that have no setting also apply to a migrated configuration: ... the two sides of add_to_comp, compositions in a step without catch, the cap, and what the penalty reads.`
- **Why they conflict:** For `length_grid_tails`, `R41` preserves the format-2 model by setting `"renormalise"` (`"the rule it was written under"`, L736). By contrast, because `R32` (`add_to_comp` in proportions vs. numbers), `R18` (no-catch snapshot vs. uniform), and `R29` (`hmax` vs. `sum(F)`) dispatch directly on `preset == "default"` vs. `"legacy"` with no setting of their own — and `preset` is read-only in `setting()` ([CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1926)) — a user with a saved format-2 default-preset configuration has no way to keep its Stage 1a specification after migration. (This is acceptable under a `v7` contract bump if intentional, but `R41` L729’s `"Migration does not change the model silently"` should state explicitly that `v7` contract changes apply and cannot be reverted on a `"default"` preset.)
- **Status:** Verified (`DESIGN.md` L945, `ENGINE-SPEC.md` R32, R41, R49, `CONFIG-SPEC.md` L1926).
- **Smallest resolution:** Reword `ENGINE-SPEC.md` R41 L729 to distinguish format-only preservation (`catchability_unit`, `length_grid_tails`) from irreversible contract `v7` model changes under `preset = "default"`.

---

### Nit

#### `N1` — `CONFIG-SPEC.md` hard-codes `3` Newton steps for Stage 10 continuous $F$, whereas `DESIGN.md` shows `3` fails convergence tolerances on every bundled model

- **Quotes:**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L396) & [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1778):
    > `| catch_newton_steps | int | 3 | >= 1 (Newton steps of the continuous-F catch solver, stage 10) |`
    > `"continuous" (3 Newton steps; f_cap, catch_penalty_cv)`
  - [DESIGN.md](dev/DESIGN.md#L1090-L1092):
    > `How many Newton steps does continuous F need? A catch residual below 1e-8 took 4 on Opakapaka, 6 on IO yellowfin and about 8 on WCPO bigeye (the last estimated), against the planned 3.`
- **Status:** Verified.
- **Smallest resolution:** Note in `CONFIG-SPEC.md` L396/L1778 (or `ENGINE-SPEC.md`’s Precedence table) that the default of `catch_newton_steps` is open until Stage 10 (`DESIGN.md` Section 11).

---

#### `N2` — `CONFIG-SPEC.md` L1640 still attributes `config_format` migration to Stage 4, missed by `ENGINE-SPEC.md`’s Precedence table

- **Quotes:**
  - [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1639-L1640):
    > `and section 5.2 assigns migration functions to stage 4.`
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L85):
    > `| 5.2 | config_format is 2; stage 4 migrates | R40, R41 *(proposed, #302)* |`
- **Status:** Verified (`ENGINE-SPEC.md` L85 supersedes 5.2’s L440, but misses 5.12a’s L1640).
- **Smallest resolution:** Add `5.12a` to the `5.2` row of `ENGINE-SPEC.md` L85.

---

#### `N3` — `removal()` pseudocode names the apical exploitation fraction `F[r]`, colliding with instantaneous fishing mortality `F` in R51 / `get_f()`

- **Quotes:**
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L116-L118) (`R51`, matching [DESIGN.md](dev/DESIGN.md#L131-L134)):
    > `The engine reads like the model. One function per process; names and symbols are those of the documented equations`
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L454-L455) vs. [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L801-L805):
    > `F[r] = catch[r] / (sum(N * sel[r] * w[r]) + 1e-6); H = sum_r(F[r] * sel[r])`
    > `get_f() returns "harvest_rate", the fraction removed by each removal, and "fishing_mortality": for each removal, -log(1 - H) ... divided by dt`
- **Status:** Verified (`F[r]` in Section 5 is dimensionless apical harvest fraction $U_r$, whereas `F` in `initial_f`, `f_cap`, `"continuous"`, and `get_f()` is instantaneous rate $-\log(1 - H)/dt$).
- **Smallest resolution:** Rename `F[r]` to `u[r]` (or `h_apical[r]`) in `ENGINE-SPEC.md` Section 5 (`L454–462`, `L504`).

---

## 3. Gaps: Scenarios from Part 2 Where the Design Is Silent

Tracing each of the eight scenarios from `opal_data()` $\to$ `opal_config()` $\to$ `opal_setup()` $\to$ engine $\to$ estimation $\to$ reporting $\to$ simulation $\to$ OSA residuals exposed the following silent gaps (excluding items already flagged as open in `DESIGN.md` Section 11 or `ENGINE-SPEC.md` Section 13.2):

1. **Scenario 1 (Quarterly tuna, $\ge 15$ fleets, time-varying selectivity, infeasible catch, penalised fit $\to$ unbounded NUTS):**
   - **Missing default priors on estimated non-selectivity parameters:** Under `#365`, every sampled parameter requires a proper prior ([DESIGN.md](dev/DESIGN.md#L500-L501)), but `.opal_default_prior_rules` ([config-defaults.R](R/config-defaults.R#L32-L52); [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L939-L950)) defines **no default prior** for `steepness`, `sigma_r`, `<quantity>_deviation_sd`, `initial_f`, `index_creep`, `index_extra_sd`, or `index_hyperstability` when a user estimates them.
   - **Posterior draw validation on out-of-bounds draws:** `.opal_check_draws()` ([opal-validation.R](R/opal-validation.R#L302)) currently marks any draw outside `x$bounds` as a validation failure (`reason = "bounds"`), causing `opal_attach_mcmc()` ([opal-mcmc.R](R/opal-mcmc.R#L38-L41)) to reject an unbounded `#365` run if an earlier bounded posterior passed.
   - **Annual `get_ssb()` aggregation on quarterly models:** [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L791) says `get_ssb()` "By year" returns `"value at the spawning events, not summed"`, without specifying which single annual value (start-of-year, mean over the 4 quarterly spawning events, or all 4 rows) satisfies Stage 3’s key test ([DESIGN.md](dev/DESIGN.md#L786): *"Annual outputs from a quarterly model match an equivalent annual model"*).

2. **Scenario 2 (Same model, Laplace recruitment deviations, end-of-series deviations fixed or tied, bias adjustment):**
   - **`opal_data_weights()` refuses Laplace fits:** [DESIGN.md](dev/DESIGN.md#L954) makes `opal_data_weights()` the primary diagnostic for the default Dirichlet–multinomial likelihood, yet [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1032-L1033) & L2430 error (`weights_fit`) on any fit with random effects, with no Stage 1b/later design for marginal/conditional data-weight reporting under Laplace.
   - **`project_rec_devs()` with `rdev_est` (`z`) and tied/fixed end window (`#362`):** [projections.R](R/projections.R#L330-L361) reads `$rdev_y` directly and assumes `ncol(rdevs1)` trailing years `last_yr - n_rdev + 1 .. last_yr` (assuming only *early* years are mapped off). When `#362` fixes or ties *terminal* years (or `#361` maps `rdev = r0 + M z` with `"per_year"`), `ENGINE-SPEC.md` `R46` does not say whether ARIMA fits to reconstructed per-step `rdev`, estimated `z`, or excludes the `#362` end window.

3. **Scenario 3 (Annual shark, two sexes, `min_age = 0`, spawning in one month, settlement months later in next model year, catch in several months):**
   - **Settlement in Step 1 when `delay >= 1` (`s - delay <= 0`):** Spawning in May ($f = 0.375$) of year $y$ settling in April ($f = 0.2917$) of year $y + 1$ has `delay = 1`. At Step 1 ($f = 0.2917$), no historical spawning event has occurred yet, and its spawning step is $1 - 1 = 0$, which has no `recruitment_deviation` row (`index = 1..n_step`, [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L867)). Conversely, Step `n_step`’s deviation (`index = n_step`) spawns recruits for Step `n_step + 1` (after the calendar ends) and never enters historical observations. The design does not state what `SB` or `rdev` Step $1..\text{delay}$ settlements read (equilibrium `SB[step = 0]`? `init_rdev_a[1]`?).
   - **True cohort age vs. `(a - 1 + f) * dt` when $f_{\text{settle}} \in (0, 1)$:** A cohort settling in April ($f = 0.2917$) with `min_age = 0` is biologically age `0` at $f = 0.2917$, shifts to `N[2]` at `f = 1` when `0.708` yr old, and is `0.75` yr old in mid-January ($f = 0.042$). Neither `DESIGN.md` nor `CONFIG-SPEC.md` 4.5 specifies whether biology at fraction $f$ subtracts $f_{\text{settle}}$ (`min_age + (a - 1 + f - f_settle) * dt`) or evaluates `(a - 1 + f) * dt` (which makes newborn sharks enter at length $L(0.2917)$ instead of $L(0)$). Also, `get_numbers()` "By year" ([ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L792): `"value at the start of the year"`) will report `0` age-0 sharks in every year because `N[1]` is empty from `f = 0` until April settlement.

4. **Scenario 4 (Two-area model with movement, one spawning pool per area, unfished trajectory for each):**
   - **Verb gap on replacing default `"stock"` pool and creating `stock_recruit` parameter rows:** `opal_config()` creates pool `"stock"` on group `"all"`. Calling `spawning(cfg, pool = "north", group = "north")` ([opal-verbs.R](R/opal-verbs.R#L577-L622)) neither removes `"stock"` (leaving `"north"` double-counted in both `"stock"` and `"north"`, failing `setup_pool_share`) nor writes `B0`/`steepness`/`sigma_r` rows for the new `stock_recruit` version (failing `setup_parameter_value`), forcing manual edits to `cfg$spawning`, `cfg$recruitment`, `cfg$versions`, `cfg$version_map`, `cfg$timing`, and `cfg$parameters`.
   - **Event order for `movement` at `f < 1`:** `move()` and `CONFIG-SPEC.md` L570/L2447 allow `movement` at any $f \in [0, 1]$, but `CONFIG-SPEC.md` 4.4 and `ENGINE-SPEC.md` `R10` place `movement` in the ordering only at `f = 1`, leaving its order relative to `settlement`, `records`, and `removal` at $f \in [0, 1)$ undefined.
   - **Movement parameterisation ensuring valid row-stochastic matrices:** [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1118) & L1921 store `movement` per `(from, to)` pair as an `"annual rate"` with `transform = "none"` (`0.1`), without specifying how off-diagonal annual rates map to non-negative transition probabilities summing to $\le 1$ across $\ge 2$ destination areas (matrix exponential $\exp(Q \, \Delta t)$ vs. multinomial logit), or how coupled multi-area $(B_{0,1}, B_{0,2}) = S (R_{0,1}, R_{0,2})$ handles parameter draws where $S^{-1} B_0$ has negative entries (`DESIGN.md` L1014–1015 notes the B0/depletion definition is open).

5. **Scenario 5 (`"harvest_rate"` $\to$ `"pope"` $\to$ `"continuous"`):**
   - Beyond `B6`, when an observation (index or snapshot composition) falls at $f \in (0, 1)$ inside a `"continuous"` `[0, 1)` catch interval, `ENGINE-SPEC.md` L980 defers interval splitting to Stage 10 without stating whether one constant $F_r$ is solved across `[0, 1)` (requiring catch-weighted accumulators before $f$ vs. after $f$) or separate Baranov equations are solved per sub-interval (which would require sub-step catch data that annual/step catch rows do not have).

---

## 4. Coverage: What Was Checked and Found Consistent

### Part 1a — Statement Index by Topic (Verified Consistent Except Where Cited Above)

| Topic | [DESIGN.md](dev/DESIGN.md) lines | [CONTRIBUTING.md](.github/CONTRIBUTING.md) / [copilot-instructions.md](.github/copilot-instructions.md) | [CONFIG-SPEC.md](dev/CONFIG-SPEC.md) lines | [ENGINE-SPEC.md](dev/ENGINE-SPEC.md) lines | Consistency check |
|---|---|---|---|---|---|
| Catch methods, harvest-rate cap & penalty | 81, 194–195, 290–300, 367–411, 502–506, 679–681, 728–731, 784, 789, 793, 825–826, 891–898, 912, 919, 963, 966–968, 1079–1110 | COP 69, 73, 164 | 294–297, 395–398, 570–572, 1776–1785, 2410, 2413, 2418, 2542–2544, 2679–2680 | 63, 201, 213, 227–236, 268–285, 445–515, 718–719, 870–871, 906, 930, 935, 960, 972–973, 980, 985 | Cap math (`hcap`, `1e-12` guard, positive $N$ to `hmax = 1e17`), 5% tape budget (waived on Opakapaka +14.1%), `posfun` overflow only above `hmax ~ 1e153`, and `hmax` vs. legacy `sum(F)` agree across `DESIGN` and `ENGINE-SPEC`. Conflicts: `B6`, `N1`, `N3`. |
| Recruitment deviations & bias adjustment | 321–331, 443–454, 483, 698–699, 724, 784, 790, 841, 888, 908, 937, 969–970, 974, 980, 1028–1030, 1040 | CONTRIB 117; COP 74, 153 | 717–726, 795–799, 867–868, 1090–1094, 1910, 1965, 2528–2530, 2549, 2570–2571 | 69, 86, 88, 164–168, 190, 390, 402–403, 409, 605–682, 806–809, 827–829, 862–864, 872, 908–909, 931, 940, 962, 975, 979, 981–982 | Spawning-step indexing, excluding fixed deviations / counting tied ones once under default preset, keeping all in legacy `rdev` penalty (`R36`), and holding phase-fixed deviations in `M` (`R9`, `R33`) are consistent. Conflicts: `B3`, `B4`. |
| Composition floor, zero cells, rounding & effective $n$ | 556, 576, 645–650, 695–699, 784, 831, 927, 952–954, 962, 973, 976, 978–979, 1065–1070, 1117–1121 | CONTRIB 114–117; COP 76–77, 136, 167, 209 | 158–185, 489–504, 875–878, 970–1052, 1923, 2206–2223, 2301, 2428, 2430, 2490–2493, 2506–2507 | 73–76, 87, 91, 133–154, 335–358, 519–603, 713, 865–869, 895, 902, 907, 910, 912, 929, 936–938, 971, 976, 983 | `R31` zero-cell skipping in `"estimation"` builds is exact to machine precision for DM when $\sum_b p_b = 1$ ($\ln\Gamma(0+\alpha_b)-\ln\Gamma(\alpha_b)=0$) and leaves `"full"` builds untouched; no-catch snapshot (`R18`) vs. legacy uniform matches `R/model.R` L265 (`sum(catch_obs_ysf[,,f]) <= 0`). Conflicts: `B1`, `B2`, `S8`. |
| Selectivity versions, sharing, mirrors & priors | 196–197, 290, 335–344, 359–363, 496–497, 546–548, 639–644, 735–740, 784, 788, 819, 833, 835, 911, 935, 947–951, 972, 977, 981, 1018–1027, 1052–1054, 1114–1116 | CONTRIB 113; COP 69–70, 150, 210 | 634–640, 678–693, 770, 800–828, 908–926, 944, 965–967, 1101–1103, 1232–1768, 1911–1917, 2474–2481, 2488, 2550–2552, 2608–2611, 2634–2645 | 67–68, 93, 289–308, 845–848, 875–876, 892, 922, 934, 939, 942, 970 | Natural-unit conversions (`5.12a`), double-normal half-width at half height, `l95_minus_l50`, and deferring double-normal joiners to Stage 5 (`ENGINE-SPEC` L93 supersedes `CONFIG-SPEC` 10 item 9) are consistent. Conflicts: `B5`, `S3`, `S4`. |
| Priors & bounds under penalised, Laplace & MCMC | 484–507, 677–678, 840–841, 930, 938, 950–951, 956–957, 963, 975, 1018–1027, 1111–1116 | COP 78–81, 155 | 514, 767–775, 817–857, 939–959, 1388–1458, 1924–1925, 2111–2112, 2118–2136, 2202, 2379, 2489, 2597 | 164–168, 191, 698–700, 970, 974 | Estimation-scale prior evaluation without Jacobians, `prior_mapped_only` resolution, phased random effects (`#281`: penalised early, Laplace in final phase, hyperparameter held while fixed), and converged-at-bound warnings (`#288`) are consistent across all four docs. Conflicts: `B5`. |
| Event order & fractions | 251–271, 297–302, 415–421, 582, 906, 915–918 | — | 50–53, 219–335, 559–618, 1779–1781, 1909, 2447, 2484–2486, 2543–2549 | 60, 63–66, 198–266, 386–419, 750–762 | Exact fractions, `year_start_month` naming by ending calendar year (`R14`), coarser catch split by month share vs. unsplit midpoint assignment for indices/compositions, and `f = 1` reserved for movement/ageing/spawning/settlement match everywhere. Conflicts: `S1`, `S2`, Gap 4. |
| Unfished trajectory | 291, 300, 671–672, 690–692, 968, 1014–1015 | CONTRIB 133 | 889–905, 1060, 1141–1148 | 205, 210, 231, 371–377, 391, 394, 399–404, 425–435, 824 | Walking `N0` on the tape beside `N` (`fished = FALSE` survival over continuous-F owned intervals so `N0` still takes $M$), initial deviations multiplying both `Ninit` and `Ninit0` (`R23`, matching `R/dynamics.R` L147–148), and `SB0` feeding `recruits(SB0[k], rdev[i], b[i])` are consistent for single-pool deterministic models. Conflicts: `S6`, `S7`. |
| Reported quantities & builds | 126–127, 588–608, 645–655, 670–673, 695–699, 763, 784, 786, 920, 958, 962, 965, 982–983 | CONTRIB 115, 117, 133; COP 115, 134, 200 | 1054–1073, 1654–1681, 2559, 2681 | 71, 94, 123–127, 133–159, 301–302, 439–443, 519–537, 779–836, 882–888, 898, 902–905, 927–928, 941 | Separate `outputs` hash (`R5`) enabling post-fit `sdreport` at the stored optimum (`#303`), `sdreport` cost (`10–17 s + 2 ms/value` superseding `CONFIG-SPEC` Appendix A via `ENGINE-SPEC` L94), and `get_f()` annual F formula (`sum(-log(1 - H)) / dt` averaged over $1/dt$ steps $\equiv \sum - \log(1 - H)$ over a full year) are consistent. Conflicts: `B2`, `S4`, `S5`. |
| Contract & `config_format` versions | 3–4, 202, 611–615, 674–676, 749–750, 784, 787, 824, 829–830, 874, 914, 941, 945–946, 949, 964 | CONTRIB 487–505; COP 123–124, 185–193 | 12–13, 389, 434–441, 1133–1136, 1627–1650, 1746–1749, 1926, 2453, 2470, 2481 | 47–54, 85, 723–747, 838–876, 902, 923 | Separation of `config_format` (`1 -> 2` in `#337`, `2 -> 3` in `#302`) from scientific contract (`v6 -> v7` once in Stage 1b, reserving partitions only, with new data tables bumping `v8+` later) is consistent across `DESIGN`, `CONTRIBUTING`, and `ENGINE-SPEC`. Conflicts: `B4`, `S4`, `S9`, `N2`. |

### Part 1b & 1c — Stages/Dependencies and Terminology Summary

- **Stages & issues checked and found consistent:** Moving `#309` (contract `v7` & rebuild), `#310–#312` (`0.2.0`-scope projections, `get_*()`, plots/downstream), and `#361` (recruitment deviation map) into Stage 1b is carried through consistently across `DESIGN.md` 5.4, 5.7, 8.1, 9 and `ENGINE-SPEC.md` 1, 7, 10, 11; `#356` (random-effect simulation) lands in 0.2.4 ahead of `#363`; `#305` (cubic splines) and `#365` (unbounded MCMC) are consistently placed after Stage 1b in `DESIGN.md` 8.2, 9 and `ENGINE-SPEC.md` 13.1. Conflicts reported: `S7`, `N2`.
- **Terminology checked (`Part 1c`):**
  - *Consistent distinctions:* `step` (`dt`-length model interval) vs. `event` (instantaneous or owned-interval operator within a step) vs. `season` (calendar month run in `opal_data()`, or `0.2.0` sub-annual index imported as pulses within `dt = 1`); `version` (parameterised curve/value set) vs. `form` (functional equation in registry) vs. `by_mirror()` (shared version in `version_map`, 1 prior) vs. `share` (shared `map` level in `parameters`, per-row priors unless deduplicated); `legacy` vs. `default` preset.
  - *Ambiguities reported:* `F[r]` used for dimensionless harvest fraction in `ENGINE-SPEC.md` Section 5 vs. instantaneous fishing mortality everywhere else (`N3`); `"sample-size multipliers"` in `DESIGN.md` vs. divisor `var_adjust` in `CONFIG-SPEC.md` (`S8`); `"bias adjustment"` used for $\sigma_R^2 \text{diag}(M M^\top)$ at `DESIGN.md` L330 vs. dimensionless $b = \text{diag}(M M^\top)$ everywhere else (`B3`).

### Part 2 — Scenarios & Invariants Checked and Found Consistent

- **AD safety & fixed tape structure (Invariants 1 & 2 vs. caps, clamps, floors, solvers):** Checked `posfun()`, `constrain_initial()` ([dynamics.R](R/dynamics.R#L80-L86)), `log1pexp()`, `get_sd_at_age()` endpoint clamping (arithmetic indicator weights `lo`/`hi`, [growth.R](R/growth.R#L502-L505)), `hcap` via `logspace_add()` (`ENGINE-SPEC.md` L459), `max(H)` on `RTMB` `advector` (verified in R 4.6.2: records fixed-structure CppAD conditional expressions without R-level branching), and fixed-iteration Baranov Newton steps — none branch in R on parameter values; selectivity sentinel clamps (`[-700, 30]`, `[-700, 15]`) run in `setup`/`init_from()` before taping. (Exceptions noted: `B2` zero-sum `R32`, `B5` `sel_double_normal` / `steepness`, `S6` `max(H)` Hessian kink under state-space Laplace.)
- **Mappings as data & wrappers only writing tables (Invariants 3, 8, 9, 10 vs. verbs & helpers):** Verified in `R/opal-verbs*.R`, `CONFIG-SPEC.md` 6.2, and `ENGINE-SPEC.md` 3 that every verb (`timing()`, `recruitment()`, `vary()`, `form()`, `parameter_values()`, `priors()`, `weights()`, `setting()`, `partition()`, `move()`, `spawning()`, `initial_state()`, `process_error()`) mutates only `cfg` tables and holds no hidden state; `cfg$legacy` is explicitly marked internal/temporary for Stage 1a and removed in Stage 1b (`R1`).
- **Objective = sum of weighted terms (Invariant 6):** Verified in [model.R](R/model.R#L386-L391) (`nll` sums the 7 `*_w` reported components) and preserved in `ENGINE-SPEC.md` L407 & L599–603.
- **Latent OSA mechanics (`Invariant 13` / `R52`):** Verified in R 4.6.2 that `.opal_ddirmult()` ([osa-distributions.R](R/osa-distributions.R#L6-L29)) produces finite marginal OSA residuals under `RTMB::oneStepPredict(..., method = "oneStepGeneric", discrete = TRUE)` when `exhausted` and final bins are excluded, and confirmed `ENGINE-SPEC.md` L976’s open question that `simulate()` on fractional-`n` multinomial (`n = 0.35`) returns all-zero counts in RTMB.
