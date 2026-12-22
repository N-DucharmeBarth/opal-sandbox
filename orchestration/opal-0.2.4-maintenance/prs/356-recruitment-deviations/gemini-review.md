<!-- Gemini review of opal branch 356-recruitment-deviations (bc545787), run by the user 2026-12-22; local paths shortened -->

# Code Review: `356-recruitment-deviations` (`bc545787` vs `dev` `b69f483b`)

Environment: Windows, R 4.6.2 (`2026-10-29 ucrt`). Note that no open or closed pull request for `N-DucharmeBarth:356-recruitment-deviations` exists on GitHub yet (checked after recording all findings; issues `#356` and `#358` and `#358`'s 2026-12-22 decision comment were read afterwards and match the prompt's design decisions).

---

## Blocking

None.

---

## Should-fix

### S1. `opal_fit_object(fit)$simulate()` redraws map-fixed random deviations on an in-memory legacy `opal_fit`
- **Location**: [R/opal-fit.R:792](R/opal-fit.R#L792), [R/opal-fit.R:1014-1027](R/opal-fit.R#L1014-L1027), [R/opal-fit.R:1111-1117](R/opal-fit.R#L1111-L1117)
- **Reproduction status**: **Verified** (R 4.6.2)
- **Failing input and what happens**:
  `rebuild_opal_object()` attaches `data$fixed_deviations`, and [test-simulate-random-effects.R:127](tests/testthat/test-simulate-random-effects.R#L127) tests `rebuild_opal_object(fit, silent = TRUE, cache = FALSE)`. However, the legacy constructor `opal_fit(data, raw, opt)` caches the caller's `raw` `MakeADFun` object directly in `.opal_fit_runtime_cache` (`R/opal-fit.R:792`), and `opal_fit_object(fit)` (the standard runtime accessor for `opal_fit`, analogous to `opal_rtmb()` for `opal_obj`) returns that cached `raw` when `fresh = FALSE`:
  ```r
  x <- small_opal_object(TRUE)
  x$parameters$rdev_y[1L] <- 0.3
  map <- x$map; map$rdev_y <- factor(c(NA, 1L))
  raw <- RTMB::MakeADFun(cmb(opal_model, x$data), x$parameters, map = map,
                         random = "rdev_y", silent = TRUE)
  opt <- nlminb(raw$par, raw$fn, raw$gr)
  fit <- opal_fit(x$data, raw, opt)

  set.seed(1); as.numeric(opal_fit_object(fit)$simulate()$rdev_y)[1L]
  #> [1] -0.3758723   # redrawn from cached `raw`
  set.seed(1); as.numeric(opal_fit_object(fit, fresh = TRUE)$simulate()$rdev_y)[1L]
  #> [1] 0.3          # kept via rebuild_opal_object()
  ```
  `opal_fit_object(fit)$simulate()` therefore changes behaviour depending on whether `fit` is still in the session cache from `opal_fit()` or was rebuilt (`fresh = TRUE`, cache miss, or after `save_opal_fit()` / `read_opal_fit()`). (`opal_from_fit(fit)` is unaffected because it calls `opal_fit_object(x, fresh = TRUE)`.)
- **Suggested fix**: In `opal_fit()` ([R/opal-fit.R:792](R/opal-fit.R#L792)), skip `.opal_cache_runtime_object(out, obj)` when `length(.opal_fixed_deviations(map, parameters, random)) > 0L` so the first `opal_fit_object(fit)` call builds via `rebuild_opal_object()` with `fixed_deviations`; or document this difference explicitly in `?opal_fit_object` and `?opal_build`.

### S2. Exported `get_recruitment_prior(rdev, sigma_r, fixed)` silently pairs the wrong `sigma_r` elements when `sigma_r` is a vector
- **Location**: [R/recruitment.R:26](R/recruitment.R#L26)
- **Reproduction status**: **Verified** (R 4.6.2)
- **Failing input and what happens**:
  `get_recruitment_prior()` is `@export`ed. During objective/gradient evaluation ([R/recruitment.R:28](R/recruitment.R#L28)), `dnorm(x = rdev, mean = 0, sd = sigma_r, log = TRUE)` pairs a length-`length(rdev)` vector `sigma_r` elementwise with `rdev`. During `simulate()` with non-empty `fixed` ([R/recruitment.R:26](R/recruitment.R#L26)), `drawn` (`rdev[free]`) has length `length(free) < length(rdev)`, while `sigma_r` is not subsetted to `free`:
  ```r
  f <- function(p) {
    r <- p$r
    lp <- get_recruitment_prior(r, c(0.1, 0.5, 2.0),
                                fixed = list(index = 1L, value = 0.25))
    RTMB::REPORT(r)
    lp
  }
  obj <- RTMB::MakeADFun(f, list(r = c(0.25, 0, 0)),
                         map = list(r = factor(c(NA, 1L, 2L))),
                         random = "r", silent = TRUE)
  set.seed(1); obj$simulate()$r
  #> [1]  0.25000000 -0.06264538  0.09182165
  ```
  At `set.seed(1)`, `rnorm(2)` is `c(-0.6264538, 0.1836433)`, so `r[2]` and `r[3]` were silently drawn with `sd = c(0.1, 0.5)` (`sigma_r[1:2]`) instead of `sd = c(0.5, 2.0)` (`sigma_r[free]`), while `obj$fn()` evaluates their prior with `sd = c(0.5, 2.0)`. (`opal_model()` itself always passes scalar `sigma_r <- exp(log_sigma_r)`, so only direct callers of `get_recruitment_prior()` are affected today.)
- **Suggested fix**: Subset non-scalar `sigma_r` to `free` on [R/recruitment.R:26](R/recruitment.R#L26):
  ```r
  sd_free <- if (length(sigma_r) > 1L) sigma_r[free] else sigma_r
  return(-sum(dnorm(x = drawn, mean = 0, sd = sd_free, log = TRUE)))
  ```

### S3. `.opal_inform_init_bias_adj()` names `initial_bias_adjustment in a configuration`, which configuration verbs cannot set when the message fires
- **Location**: [R/lambdas.R:139-145](R/lambdas.R#L139-L145) (interacting with [R/opal-verbs.R:1396-1400](R/opal-verbs.R#L1396-L1400))
- **Reproduction status**: **Verified** (R 4.6.2)
- **Failing input and what happens**:
  The message advises: *"Supply init_bias_adj_a (initial_bias_adjustment in a configuration), one value per age class, to set it."* In the `opal_config()` workflow, an object reaches `opal_check()` with estimated `init_rdev_a` and `is.null(x$data$init_bias_adj_a)` only when `cfg$parameters` has `initial_deviation` rows and **no** `initial_bias_adjustment` rows (e.g. `opal_from_legacy()` on a 0.2.0 model without `data$init_bias_adj_a`, or direct table edits). On such a configuration:
  1. `parameter_values()` fails because no `initial_bias_adjustment` rows exist:
     ```r
     cfg <- opal_from_legacy(d, list(first_year = 2001, dt = 1), p, m) # init_rdev_a free, no init_bias_adj_a
     fit <- opal_fit(opal_obj(opal_setup(cfg))) # emits opal_init_bias_adj_default
     parameter_values(cfg, "initial_bias_adjustment", init = rep(1, d$n_age))
     #> Error: parameter_values(): no parameter 'initial_bias_adjustment' in the parameters table.
     ```
  2. `initial_state(cfg, deviations = TRUE)` creates `initial_bias_adjustment` rows fixed at `1`, but has no argument for custom values (such as `0` or an age ramp) and overwrites all `initial_deviation` rows back to `init = 0, estimate = FALSE, random = FALSE, share = NA`.
- **Suggested fix**: Point configuration users to a working sequence—e.g. calling `initial_state(deviations = TRUE)` (which adds `initial_bias_adjustment` at `1`) before `parameter_values()`, or adding `initial_bias_adjustment` rows in `cfg$parameters`—until `#361` adds mode-aware handling.

---

## Nit

### N1. `obj$simulate()` returns a duplicate `"init_rdev_a"` element name when `"init_rdev_a"` is in `random`
- **Location**: [R/model.R:431-432](R/model.R#L431-L432)
- **Reproduction status**: **Verified** (R 4.6.2)
- **Failing input and what happens**:
  RTMB's `obj$simulate()` returns `c(SIM_ENV$result(), REPORT_ENV$result())`. When `"init_rdev_a" %in% random`, `SIM_ENV$result()` already holds `"init_rdev_a"` (from `obj$env$.random`, even when every element is mapped to `NA`), and `opal_model()` also calls `REPORT(init_rdev_a)` at line 432 (`rdev_y` is not `REPORT()`ed):
  ```r
  inp <- opaka_quickstart_inputs()
  obj <- opal_rtmb(opal_build(opal_obj(inp$data, inp$parameters, inp$map,
    random = "init_rdev_a")), fresh = TRUE)
  sim <- obj$simulate()
  names(sim)[duplicated(names(sim))]
  #> [1] "init_rdev_a"
  ```
  Both entries hold the same drawn vector, and `sim$init_rdev_a` / `sim["init_rdev_a"]` return the first, but `anyDuplicated(names(sim))` is non-zero (which `.opal_validate_named_list()` rejects if `sim` is ever passed to a helper checking unique list names).
- **Suggested fix**: Guard line 432 with `if (!inherits(init_rdev_a, "simref")) REPORT(init_rdev_a)`. During `obj$report()` and AD taping `init_rdev_a` is not a `simref`, so `obj$report()` is unchanged; during `obj$simulate()` with `"init_rdev_a" %in% random`, `SIM_ENV` supplies the single `"init_rdev_a"` entry (verified for both free and all-`NA`-mapped random `init_rdev_a`).

### N2. `.opal_fixed_deviations()` appends an empty `fixed_deviations = named list()` to runtime `data` on models without fixed random deviations
- **Location**: [R/recruitment.R:33-40](R/recruitment.R#L33-L40), [R/opal-object.R:481](R/opal-object.R#L481), [R/opal-fit.R:1016](R/opal-fit.R#L1016)
- **Reproduction status**: **Verified** (R 4.6.2)
- **Failing input and what happens**:
  `.opal_fixed_deviations(list(), list(), character())` returns `structure(list(), names = character(0))` rather than `NULL`. Consequently `data$fixed_deviations <- .opal_fixed_deviations(...)` copies and extends `data` with a `fixed_deviations` entry on every fixed-effect and unmapped random-effect `MakeADFun` build, and `getAll(data, parameters)` unpacks `fixed_deviations` into both `opal_model()` and `do_dynamics()`.
- **Suggested fix**: End `.opal_fixed_deviations()` with:
  ```r
  keep <- vapply(fixed, function(x) length(x$index) > 0L, logical(1))
  if (any(keep)) fixed[keep] else NULL
  ```
  Assigning `NULL` leaves `data` unchanged when `fixed_deviations` was absent while still clearing any stale entry.

### N3. Missing `@importFrom RTMB ADoverload` on `get_recruitment_prior()`
- **Location**: [R/recruitment.R:12-16](R/recruitment.R#L12-L16)
- **Reproduction status**: **Verified** (code/roxygen inspection)
- **Failing input and what happens**:
  `get_recruitment_prior()` calls `ADoverload("[<-")` on line 16, while its roxygen header only declares `@importFrom RTMB dnorm` (line 12). `NAMESPACE` still imports `ADoverload` via [R/model.R:93](R/model.R#L93) and [R/dynamics.R:12](R/dynamics.R#L12), so unattached `opal::opal_rtmb(x)$simulate()` works today, but other functions in `R/` declare `@importFrom RTMB ADoverload` locally.
- **Suggested fix**: Change line 12 to `#' @importFrom RTMB ADoverload dnorm` and run `devtools::document()`.

### N4. New and expanded test files are not recorded in `tests/testthat/_test-times.csv`
- **Location**: [tests/testthat/_test-times.csv](tests/testthat/_test-times.csv), [.github/CONTRIBUTING.md:82](.github/CONTRIBUTING.md#L82)
- **Reproduction status**: **Verified** (R 4.6.2)
- **Failing input and what happens**:
  [.github/CONTRIBUTING.md:82](.github/CONTRIBUTING.md#L82) states that *"a PR that adds or removes test files updates its own rows from its `test-times` artifact (its release-leg run)"* (as PR `#346` did). The three added files (`test-simulate-random-effects.R` ~7.7 s, `test-spec-356-simulate-random-effects.R` ~17.4 s, `test-spec-358-init-bias-adj.R` ~8.7 s) are absent from `_test-times.csv`, and `test-initial-devs.R` grew from 0.03 s (6 expectations) to ~4.4 s (17 expectations). All are well under the 60 s per-file warning threshold, so `dev/test-times-report.R` will not warn on the PR itself, though push runs without a PR diff will count the three files as newly added until refreshed.
- **Suggested fix**: Update the four rows in `tests/testthat/_test-times.csv` from the PR's release-leg `test-times` artifact.

### N5. No `NEWS.md` entry yet for `#356` or `#358`
- **Location**: [NEWS.md](NEWS.md), [.github/CONTRIBUTING.md:47](.github/CONTRIBUTING.md#L47)
- **Reproduction status**: **Verified** (inspection)
- **Failing input and what happens**:
  [.github/CONTRIBUTING.md:47](.github/CONTRIBUTING.md#L47) asks PRs to *"add a `NEWS.md` entry for user-visible or numerical changes"*, and issue `#358`'s acceptance list includes *"NEWS entry"*. Both random-effect `simulate()` (`#356`) and `opal_check()`'s `opal_init_bias_adj_default` message (`#358`) are user-visible. (Recent `dev` PRs appear to batch `NEWS.md` updates at release commits; skip if `0.2.4` NEWS is being written in a release PR.)
- **Suggested fix**: Add a `NEWS.md` entry under the upcoming version header, or track it for the release PR.

---

## Design Questions (Non-blocking)

1. **Direct-to-MCMC workflows miss `opal_init_bias_adj_default`, while `opal_multistart()` repeats it per start** ([R/opal-lifecycle.R:823](R/opal-lifecycle.R#L823), [dev/DESIGN.md:122-128](dev/DESIGN.md#L122-L128)):
   Running `.opal_inform_init_bias_adj()` only when `scope == "fit"` avoids repeating the message on `opal_fit() |> opal_mcmc()`, matching `.opal_warn_lambda_identifiability()`. However:
   - `opal_mcmc()` explicitly supports sampling directly from an unfitted `opal_obj` ([R/opal-mcmc.R:54-57](R/opal-mcmc.R#L54-L57)); in `opal_obj(...) |> opal_mcmc(...)`, `scope == "fit"` never runs, so an MCMC user without `init_bias_adj_a` never sees *"random-effect and MCMC fits need 1"* (unless `#359` covers that path).
   - Conversely, `opal_multistart(x, starts)` runs `opal_fit(..., check = TRUE)` on each start (plus any refit), emitting `opal_init_bias_adj_default` `K` times across `K` starts (verified).
   When `#361` implements the estimation-mode rule, should this check live at setup/build time (`opal_setup()` / `opal_build()`, once per model, per `DESIGN.md` §2 principle 3) rather than inside `opal_check()`?

2. **Catalogue home for `opal_check()` condition IDs** ([R/conditions.R:3-6](R/conditions.R#L3-L6), [dev/DESIGN.md:742](dev/DESIGN.md#L742), [dev/CONFIG-SPEC.md:2311](dev/CONFIG-SPEC.md#L2311)):
   `.opal_inform("init_bias_adj_default", ...)` emits an `opal_condition` (`opal_init_bias_adj_default`), whose infrastructure in `R/conditions.R` states that IDs come from `dev/CONFIG-SPEC.md` §9. Currently `CONFIG-SPEC.md` §9 catalogues data, configuration, verb, setup, legacy-import, and a few `opal_obj()`/`opal_data_weights()` IDs, while lifecycle check conditions (`opal_converged_at_bounds`, `opal_posterior_at_bounds`, `opal_init_bias_adj_default`) live only in roxygen docs. Should lifecycle condition IDs gain a table in `CONFIG-SPEC.md` §9 (or a companion lifecycle table)?

3. **Forward-compatibility of `rdev[free]` subsetting with correlated / joint deviation priors** ([R/recruitment.R:21-26](R/recruitment.R#L21-L26), [dev/DESIGN.md:277-282](dev/DESIGN.md#L277-L282), [dev/DESIGN.md:579-583](dev/DESIGN.md#L579-L583)):
   Dropping `fixed$index` and calling `dnorm(x = rdev[free], mean = 0, sd = sigma_r)` is exact on the 0.2.0 engine because recruitment deviations are independent $\mathcal{N}(0, \sigma_R^2)$. For stage 5+ correlated deviation densities (`"ar1"`, `"random_walk"`, or a joint DSEM plug-in in `DESIGN.md` §5.5 and §7), conditioning on map-fixed elements changes the conditional mean and covariance of the free elements, $p(\varepsilon_{\text{free}} \mid \varepsilon_{\text{fixed}}) \neq p(\varepsilon_{\text{free}})$, so stage 5's pluggable deviation helper will need conditional draws rather than index dropping.

4. **Mentioning bias adjustment in `?opal_build`'s Simulation section** ([R/opal-object.R:959-978](R/opal-object.R#L959-L978)):
   `simulate()` evaluates `get_recruitment()` and `get_initial_numbers()` with the model's `bias_adj_y` and `init_bias_adj_a` vectors, which is exact simulation from the taped joint density. However, if a user converts a penalised SS3 model (with a Methot-Taylor ramp `bias_adj_y < 1` or absent `init_bias_adj_a` = 0) to random effects without resetting those vectors to `1`, simulated mean recruitment is $\frac{\alpha S}{\beta + S}\exp((1 - b)\tfrac{1}{2}\sigma_R^2)$ rather than $\frac{\alpha S}{\beta + S}$. Worth confirming whether `#359` / `#361` alone should carry that note or whether one sentence in `?opal_build` would help simulation-study users.

---

## Checked and Found Clean

- **Simulated observation distributions and bias adjustment**: Verified in R 4.6.2 across `cpue_log_obs` (including trajectory-specific index log-centring and `cpue_sigma`), `lf_obs_*` and `wf_obs_*` for all three composition families (`multinomial`, `Dirichlet`, `Dirichlet-multinomial`, plus survey-style zero-catch fleets in `comp_pred_fya`), and `opal_config()`'s default Dirichlet-multinomial preset on `io_yft_obs`. Given the drawn `rdev_y` and `init_rdev_a`, `number_ysa`, `number0_ysa`, `spawning_biomass_y`, and all simulated observations follow the exact conditional distribution of `opal_model()`, including `bias_adj_y` and `init_bias_adj_a` (with absent `init_bias_adj_a` = 0). No unstated approximations exist beyond the four documented limits in `?opal_build`.
- **Objective, gradient, Hessian, report, and fixed-effect RNG stream invariance**:
  - Compared `origin/dev` (`b69f483b`) and `HEAD` (`bc545787`) directly in R 4.6.2 on Opakapaka and synthetic models, including with `log_sigma_r` freed (where `sigma_r` now enters `lp_rec` / `lp_init_rec` earlier on the CppAD tape): `fn()` and `report()` are bit-identical (`0` difference), fixed-effect `simulate()` with the same seed is bit-identical (`identical()` is `TRUE`), joint random-effect `env$f` and `env$f(..., order = 1)` are bit-identical, and reverse-mode `gr()`/`he()` with `log_sigma_r` estimated agrees to machine precision (`1.4e-13` absolute / `~1e-15` relative on Opakapaka; `8.9e-16` on Laplace `gr()`).
  - `test-golden-opaka.R` passes completely (104 assertions).
- **Documented limits in `?opal_build`**:
  - Verified the $\sigma_R / \sqrt{\lambda}$ formula and the $\lambda = 0.25 \implies \text{half the implied SD}$ example.
  - Verified that a prior in `data$priors` on a random deviation block fails in `simulate()` with `"A simulation can only be assigned to once!"` (even when `lambda = 0`).
  - Verified that shared map levels on a random deviation block draw separately while map-fixed (`NA`) elements in the same block still keep their fixed values, and dynamics match the resulting vector to `0` difference.
- **Runtime lifecycle, caching, namespace isolation, and shapes**:
  - Verified `opal::opal_rtmb(x)$simulate()` in a clean `Rscript --no-init-file` subprocess after `R CMD INSTALL` with **neither** `opal` nor `RTMB` attached on `search()`: `[<-.simref` via `do.call()` and `RTMB::dnorm` resolve and preserve map-fixed values in both `rdev_y` and `init_rdev_a`.
  - Verified `simulate()` (with default `par`, `par = env$last.par.best`, `par = custom_par`, and after `rt$gr()`) does **not** mutate `env$last.par`, `env$last.par.best`, or `rt$par` on cached runtimes.
  - Verified unfitted random-effect runtimes built via the `check = FALSE` fast path (`opal_rtmb(built, fresh = TRUE)` after `opal_build()`) produce `identical()` simulations to `check = TRUE` runtimes.
  - Verified edge shapes: all deviations fixed by map (`factor(rep(NA, n))`), single free deviation, both `rdev_y` and `init_rdev_a` random, no `init_rdev_a`, `1D` `array` and `n x 1` `matrix` deviation parameters, `opal_update()`, `opal_from_fit()`, and `opal_save()`/`opal_read()`.
  - Verified `opal_globals()` coverage via `codetools::findGlobals()` (`test-model-weight-integration.R` passes; `.opal_fixed_deviations()` runs pre-tape in R, not inside `opal_model()`).
- **`opal_osa()`, `opal_mcmc()`, and `opal_multistart()` on the same models**:
  - Verified `opal_osa()` on fitted random-effect models (all free, partly map-fixed, wholly map-fixed): `inherits(rdev, "simref")` is `FALSE` during `RTMB::oneStepPredict()`, so the marginal OSA path is unaffected (`test-osa-residuals.R`: 101 PASS).
  - Verified `opal_mcmc()` on fitted random-effect models (free and partly map-fixed).
  - Verified `opal_multistart()` passes and aggregates checks cleanly on random `init_rdev_a` models without `init_bias_adj_a`.
- **`opal_check()` condition behaviour (`#358`)**:
  - Verified `opal_init_bias_adj_default` is emitted for `scope = "fit"` when `init_rdev_a` has at least one non-`NA` map entry (or `map$init_rdev_a` is `NULL`, including random `init_rdev_a` and converted legacy `opal_fit` objects) and `is.null(x$data$init_bias_adj_a)`.
  - Verified it is silent when `init_rdev_a` is absent, when `map$init_rdev_a` is all `NA`, when `data$init_bias_adj_a` is supplied (including all zeros), and when `scope = "mcmc"`.
  - Verified `validation$fit$passes` and `validation$fit$metrics` are unchanged.
- **Tests and R package documentation checks**:
  - Ran `devtools::test(filter = "simulate|spec-35|initial-devs|opal-fit")` (131 PASS, 0 FAIL, 0 SKIP) plus `golden-opaka`, `lambdas`, `model-weight`, `opal-setup-catalogue`, `osa-residuals`, `random-effect-validation`, `assessment-tools`, `hessian-pd`, `newton-polish`, `opal-catchability`, `selectivity-units`, `multistart`, and `opal-object`.
  - None of the four changed/added test files contain `skip_on_cran()` or `skip_unless_extended()`, and all new behavioural assertions fail as expected if the corresponding `R/` changes are reverted (apart from the intentional invariance/baseline-behaviour spec tests).
  - `tools::checkDocFiles()`, `tools::checkDocStyle()`, `tools::codoc()`, and `tools::undoc()` on an installed build all passed with zero issues.
