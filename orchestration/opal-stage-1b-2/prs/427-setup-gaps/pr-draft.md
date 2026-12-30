Close the gaps in the checks of opal_setup() (#427)

## What this changes

Closes #427. `opal_setup()` now stops, with a classed error in the phase that
checks rows of that kind, for:

1. a fleet whose compositions are fitted with a Dirichlet or
   Dirichlet-multinomial but has no theta row (theta was held at 1 without a
   message); the error prints the `weights()` call that repairs it;
2. a `version` on a parameter without versions, or a fleet or index parameter
   without a target;
3. two `timing` rows with the same key;
4. `length_weight_a` or `length_weight_b` of 0 or below;
5. a fleet, index, pool or version name that is not valid text in the
   session's encoding.

Observed bins narrower than the model's now give one message,
`setup_bins_narrow`, on both engines, naming the fleets. The fuzz test covers
more tables and kinds of edit and checks the id of each targeted edit.

This includes a model imported from opal 0.2.0 inputs whose parameter list has
no `log_lf_tau` or `log_wf_tau`; the error names the parameter. Unchanged, such
an import failed in `opal_build()` before; after an edit of its parameters it ran on the
0.2.0 engine with theta = 1.

A fleet with weight (`lambda`) 0 needs its theta row too, because its data are
still simulated; the printed calls add that row fixed and keep the weight at 0.

## Numerical impact

`data`, `inputs` and `engine_inputs` of `opal_setup()` are identical to `dev`
for every configuration both accept (bundled models and several thousand edited
ones, on both engines), with one exception:
`weights(cfg, <component>, distribution = "multinomial")` without `target` on an
import now also removes the theta rows of fleets without compositions. Under
the legacy preset their priors counted, so the objective changes by those
constants (`io_yft` 14886.447 on `dev`, 14875.073 now; `opakapaka` 67660.923,
now 67658.648). Estimates do not move, but such an objective does not compare
with one of an earlier run.

- [ ] No change to model output
- [x] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally (run without tests and vignettes;
      the test suite was run separately, file by file: 190 files, 52,077
      checks, no failure, 41 skipped; 2 notes from the check, neither from this
      change)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (none changed)

On Windows (hosted runner, R 4.6.2) the four test files of `opal_setup()` were run once: 2,816 checks, no failure.

## NEWS entry

- `opal_setup()` stops for configurations it used to accept or fail on with an
  unclear error: a Dirichlet or Dirichlet-multinomial fleet without its
  `length_comp_theta` or `weight_comp_theta` row, a `version` on a parameter
  without versions, a duplicated `timing` row, a length-weight value of 0 or
  below, and a name that is not valid text in the session's encoding. An import
  of 0.2.0 inputs with Dirichlet compositions and no `log_lf_tau` or
  `log_wf_tau` is refused too. Observed
  bins narrower than the model's are reported as `setup_bins_narrow` by both
  engines. A fleet of weight 0 needs its theta row as well. A catch or observation
  `timing` row without a target is refused. `weights(distribution = "multinomial")`
  for a whole component also removes theta rows of fleets without compositions;
  under the legacy preset the objective changes by the constants of their priors
  (#427).

## What could go wrong

- A script that relied on theta = 1 by dropping the row now stops. The printed
  call estimates theta; to keep it at 1, add the row and set
  `estimate = FALSE`, or use the multinomial.
- An import without `log_lf_tau` or `log_wf_tau` now stops at setup, not at
  `opal_build()`; code that only called `opal_setup()` on it now stops.
- A duplicated catch timing row now reports `setup_duplicate` instead of
  `setup_catch_shares`, for code that catches the class.
- Names that `dev` could run for a few fleets (unmarked UTF-8 in a "C" locale,
  Windows-1252 in a UTF-8 session) are now refused. Read the file with its
  encoding, e.g. `read.csv(fileEncoding = "Windows-1252")`, or use a UTF-8
  session.
- `length_weight_a` or `length_weight_b` of 0 or below is refused also where
  weight does not enter the fit (catch in numbers with fecundity given), which
  ran before: the reports use the weights.
- A configuration with a weight-0 Dirichlet fleet and no theta row, which could
  be fitted before, is now refused. `use = FALSE` leaves its data out instead.
- `setup_bins_narrow` appears for data that gave no warning before (imports
  with stored prepared compositions, and the new engine).
- A catch, index or composition `timing` row without a target, ignored before
  when other rows covered the data, is now refused.
- A second movement row for a step is refused whatever its `target`.
- On Windows in a "C" locale every unmarked name with accents is refused.
- `weights(cfg, component, distribution = "multinomial")` without `target` now
  also removes theta rows of fleets that have no likelihood row (imports). An
  untouched import keeps them, estimated, as on `dev` and in 0.2.0.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2FkfsgVG4KwX4MiUs3
