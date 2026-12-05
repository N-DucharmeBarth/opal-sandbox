Issue: #194 (part of #190)

## What this changes

New exported **`opal_multistart(x, starts, ..., summarise = NULL,
tolerance = 1e-4, summarise_tolerance = NULL, keep = c("best", "minima",
"all"), verbose = getOption("opal.verbose", 0L))`**. It fits an `opal_obj`
from each start with `opal_fit(x, start = starts[i], ...)` (#193), so
`n_passes`, `control`, `check`, `check_args` and `newton_steps` pass
through. Every fit is attached to `x` itself (same `parameters` and target
identity), so the fits are directly comparable.

* **Errors and warnings are recorded, not thrown:** `table$error` and
  `table$warning` (e.g. a failed `opal_check()` or `nlminb()`'s
  "NA/NaN function evaluation").
* **`table`**, one row per start: `start` (label), `objective`,
  `convergence`, `max_gradient`, `positive_hessian`, `check_passed` (from
  `opal_check()`; `NA` with `check = FALSE`), `elapsed`, `minimum`, `error`,
  `warning`, and the columns of `summarise(fit)` (a named numeric vector,
  e.g. `log_B0` or terminal depletion).
* **`minima`**, one row per distinct minimum: `minimum`, `objective`,
  `n_starts`, `start` (representative, the lowest objective in the group),
  `delta` (above the lowest minimum), `check_passed`, and the `summarise`
  columns. Converged end points (`nlminb()` code 0) are grouped greedily
  from the lowest objective. A fit joins a minimum when its objective is
  within `tolerance` (absolute) of the representative's and, with
  `summarise_tolerance`, every `summarise` column is within that relative
  tolerance. Fits that errored or did not converge belong to no minimum.
* **`fit`**: the lowest-objective fit that passes `opal_check()`; if none
  passes (or `check = FALSE`), the lowest converged one; if none converged,
  `NULL` with a warning. `settings$selected` names its start.
* **`fits`** per `keep`: none (`"best"`), the representative of each
  minimum (`"minima"`, named `minimum_1`, ...), or one per start (`"all"`,
  `NULL` where the fit errored).
* **`print()` method:** a header (starts, minima, tolerance, errors and
  non-converged counts), the minima table, the per-start table without the
  text columns, and the selected start.
* **`verbose`:** at `1`, one line per start (`opal_multistart: 3/8
  jitter_2: objective ..., convergence 0, check passed, 2.1 s`, or the
  error); each fit runs at `verbose - 1`, so `2` adds `opal_fit()`'s own
  per-pass lines (#195).

Sequential; no parallel hook (out of scope in #190). Exported in the
"assessment workflow" family (one link line on each family page),
`_pkgdown.yml`, NEWS.

## Example: the Opakapaka quickstart has two minima (#199)

```r
inputs <- opaka_quickstart_inputs()
x <- opal_obj(inputs$data, inputs$parameters, inputs$map)
starts <- opal_jitter(x, n = 7L, seed = 174L)  # the timing benchmark's starts
opal_multistart(x, starts, newton_steps = 5L,
  summarise = function(fit) c(log_B0 = fit$fit$opt$par[["log_B0"]]))
```

(output to be added from the local verification run)

The draft for #190 expected the jittered Opakapaka starts to reach one
minimum. They don't: jitters 1 and 2 reach a minimum 0.743 lower than the
bundled fit's (#199). The Opakapaka test therefore checks that the
grouping is consistent rather than counting minima:

* every start converges and passes `opal_check()`;
* fits within one minimum are within `tolerance`;
* `fit` and `minima[1, ]` are at the lowest objective;
* the fits keep `x`'s target identity and `parameters`.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

Adds a function only; `opal_fit()` and `opal_jitter()` are unchanged. The
Opakapaka quickstart fit (`opal_fit(x)` and `newton_steps = 5L`, at
`verbose` 0, 1 and 2) is `identical()` to `dev` (`f47eb4b`). The smoke
timing A/B should show no change.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check --no-manual --ignore-vignettes`)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (new function only)
- [x] Roxygen documentation regenerated if signatures changed

Tests (`tests/testthat/test-multistart.R`). Most use a stand-in for
`opal_fit()` on a one-parameter objective with two known minima
(`local_mocked_bindings()`):

* starts on either side group into two minima with the right counts, and
  `fit` is the lower one;
* a start that errors and one that does not converge are recorded, belong
  to no minimum and are not chosen; all starts failing gives `fit = NULL`
  with a warning;
* a passing check is preferred over a lower objective;
* `summarise` columns appear in both tables, and `summarise_tolerance`
  separates minima with equal objectives;
* `keep` gives the documented `fits`;
* `verbose = 1` gives one line per start, including the error line;
* invalid arguments error.

On the real model: four Opakapaka starts (seed 174), as described above.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2GwCfJfEvxbGPotqZV
