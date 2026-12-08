Issue: #193 (part of #190)

## What this changes

* **`opal_fit(x, start = NULL)`** (object path only). `start` is a named
  numeric vector matching `opal_rtmb(x)$par` (names and length), finite and
  inside `x$bounds`, or a list of one such vector (e.g. `starts["jitter_1"]`),
  whose name is kept as the label. The first `nlminb()` pass starts there;
  the fit is attached to `x` itself, so `x$parameters`, the target identity
  and the RTMB tape are unchanged and fits from different starts are
  directly comparable. The start is recorded in
  `x$fit$diagnostics$optimisation$start` (`label`, `par`). `start = NULL`
  keeps today's behaviour and records nothing. `start` on the legacy
  `opal_fit(data, obj, opt)` path errors.
* **`opal_jitter(x, n, scale = 0.1, parameters = NULL, method = c("uniform",
  "normal"), seed = NULL, include_start = TRUE, around = c("start", "fit"))`**
  returns a named list of starts in `opal_rtmb(x)$par` space (`start`,
  `jitter_1`, ..., `jitter_n`): elements tied by `map` move together and
  random effects are not jittered. `scale` is absolute, a scalar or a vector
  named by parameter (unnamed parameters are then not jittered);
  `parameters` restricts the jitter to those names; every start is clipped
  to `x$bounds`; `seed` sets the RNG for the draws and the caller's RNG
  state is restored afterwards. `around = "fit"` centres on `x$fit$opt$par`;
  for a fitted object, `around = "start"` centres on the starting values
  from `x$parameters`, not on the optimum.
* With `seed` under R's Box-Muller normal generator
  (`RNGkind(normal.kind = "Box-Muller")`), `opal_jitter()` warns. Restoring
  `.Random.seed` cannot restore Box-Muller's cached normal deviate, which
  `set.seed()` clears, so the caller's next `rnorm()` may differ. This
  follows Copilot's review on this PR. It is documented in `@details`, and
  a test checks that under Inversion (R's default) the caller's subsequent
  `runif()` and `rnorm()` draws are unchanged by a seeded call. Separate
  commit, `86f3caf`.
* `opal_jitter(x, n = 7L, scale = 0.1, method = "uniform", seed = 174L)`
  gives exactly the timing benchmark's eight Opakapaka starts
  (`tests/testthat/helper-benchmark.R`). A test checks this against the
  harness's own code (`benchmark_fit_starts()` with its fits stubbed out).
  The harness itself is not changed.
* Exported, in the "assessment workflow" family (which is why every family
  member's `man/` page gains a link), `_pkgdown.yml`, NEWS.

`opal_jitter()` lives in a new `R/opal-multistart.R`, where
`opal_multistart()` (#194) will follow.

Builds on #195 (merged): `start` is resolved in `.opal_optimise_start()`,
the step #195 set aside for it. With `verbose >= 1`, a supplied start adds
one line before the passes, `opal_fit: start jitter_1` (or `start supplied`
for an unlabelled vector). The default start prints nothing new.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

With `start = NULL`, the Opakapaka quickstart fit (`opal_fit(x)` and
`opal_fit(x, newton_steps = 5L)`, at `verbose` 0, 1 and 2) is `identical()`
to `dev` (`b0941d5`): `opt` including evaluations, passes, Newton record,
controls and check. The smoke
timing A/B should show no change in counts.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check --no-manual --ignore-vignettes`)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (new argument and function; defaults unchanged)
- [x] Roxygen documentation regenerated if signatures changed

Tests (`tests/testthat/test-fit-start-jitter.R`): `start = NULL` and the
object's own start give the default fit (fixed and random effects); a fit
from another start keeps `parameters` and the target identity and records
the start with or without a label; invalid starts error; `opal_jitter()`
is reproducible, restores (or leaves absent) `.Random.seed`, moves only the
named parameters, stays inside the bounds, keeps the `obj$par` layout,
centres on start or fit; it reproduces the harness starts; and
`verbose = 1` names a supplied start and only then; the caller's later
draws are unchanged under Inversion, and Box-Muller with `seed` warns (not
without `seed`).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2GwCfJfEvxbGPotqZV
