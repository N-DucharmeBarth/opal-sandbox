obj$simulate() fails for every model with random recruitment deviations

Found while reviewing #350. On `dev` (b69f483b), RTMB's `simulate()` errors
for any opal model with `rdev_y` as a random effect. This happens before
anything is fitted. Fixed-effect models simulate normally. Simulation is the
basis of self-tests and simulation studies, so a random-effect model cannot
be self-tested or bootstrapped today.

## Reproduce (dev b69f483b, R 4.6.2)

```r
library(opal)
inputs <- opaka_quickstart_inputs()
re <- opal_rtmb(opal_build(opal_obj(inputs$data, inputs$parameters, inputs$map,
                                    random = "rdev_y")))
set.seed(1); re$simulate()
#> Error in number_ysa[y + 1, 1, 1] <- get_recruitment(sbio = spawning_biomass_y[y +  :
#>   number of items to replace is not a multiple of replacement length
```

The same error occurs for:
* a fitted opakapaka random-effect fit (`opal_rtmb(fit)$simulate()`, with or
  without `par = `);
* io_yft with recruitment deviations random:
  `opal_config(io_yft_obs, dt = 0.25, catch_method = "harvest_rate", biology = ...)`,
  then `random = TRUE` on the `recruitment_deviation` rows, `opal_setup()`,
  `opal_obj()`, `opal_rtmb()$simulate()`.

The same opakapaka model with fixed effects (no `random`) simulates without
error.

## Cause

Under `obj$simulate()`, RTMB passes each random effect to the model as an
unfilled `simref`. The `dnorm()` that takes it as `x` draws its values and
fills it. Any use of the random effect *before* that `dnorm()` sees an
unfilled `simref`. `opal_model()` (`R/model.R`) uses `rdev_y` (and
`init_rdev_a`) in `get_initial_numbers()` and `do_dynamics()`
(`R/dynamics.R:314-315`). Their density, `get_recruitment_prior()`
(`R/recruitment.R:13`), comes only later, under "Priors" (`R/model.R:279`).

Minimal RTMB example of the same mechanism:

```r
library(RTMB)
f <- function(p) { getAll(p); x <- numeric(3); x[1] <- exp(r[1])   # use before dnorm
  -sum(dnorm(r, 0, 1, log = TRUE)) }
MakeADFun(f, list(r = rep(0, 3)), random = "r", silent = TRUE)$simulate()
#> Error: incompatible types (from double to environment) in subassignment type fix
g <- function(p) { getAll(p); nll <- -sum(dnorm(r, 0, 1, log = TRUE))       # dnorm first
  x <- numeric(3); x[1] <- exp(r[1]); nll }
MakeADFun(g, list(r = rep(0, 3)), random = "r", silent = TRUE)$simulate()   # works
```

## Smallest fix

Compute the two recruitment priors right after `sigma_r` is defined, before
`get_initial_numbers()` and `do_dynamics()`. Their sum into the objective is
unchanged:

```diff
   sigma_r <- exp(log_sigma_r)
+  # Recruitment priors before the dynamics: under obj$simulate() the random
+  # deviations are filled by these dnorm() calls and must be before any use.
+  lp_rec <- get_recruitment_prior(rdev_y, sigma_r)
+  if (has_init_rdev_a) {
+    lp_init_rec <- get_recruitment_prior(init_rdev_a, sigma_r)
+  } else {
+    lp_init_rec <- 0
+  }
   init_F_f <- exp(log_init_F_f)
 ...
   # Priors ----
-  lp_rec <- get_recruitment_prior(rdev_y, sigma_r)
-  if (has_init_rdev_a) {
-    lp_init_rec <- get_recruitment_prior(init_rdev_a, sigma_r)
-  } else {
-    lp_init_rec <- 0
-  }
```

Checked in a sandbox session on dev b69f483b with this change (not pushed):
* opakapaka with `rdev_y` random and io_yft with `rdev_y` random both
  simulate;
* the simulated observations use the simulated deviations: with
  `sigma_r = 1`, standardised CPUE residuals of the simulated data have sd
  0.97 against predictions at the simulated deviations, and 3.49 against
  predictions at deviations of 0;
* fixed-effect simulation is bit-identical to dev (`identical()` with the
  same seed);
* objective values are bit-identical to dev (opakapaka at the start, with
  fixed and with random effects);
* `test-golden-opaka.R`, `test-opaka-quickstart.R`,
  `test-likelihoods-length.R` and `test-random-effect-validation.R` pass.
  `test-selftest-opaka.R` skips by default.

Not checked: `init_rdev_a` as a random effect (it moves with the same block,
so it is covered by the same reasoning).

## Acceptance

* A test that `opal_rtmb(x)$simulate()` runs for opakapaka with
  `random = "rdev_y"` (fails on dev), and that the simulated `cpue_log_obs`
  depend on the simulated `rdev_y`.
* The golden opakapaka test passes unchanged (the objective is a sum, so its
  value does not change).
* Optionally, a self-test of a random-effect model (simulate, refit) next to
  `test-selftest-opaka.R`.

Only the recruitment deviations have a density in the model. Any other
parameter declared random has none, so it would not simulate or integrate
properly either way. That is outside this issue.
