# 301-one-tape-builder (part A of #301)

Branch `301-one-tape-builder` on dev ca85ff29. Not pushed.

## Change

* `.opal_make_tape(x, parameters, map, random, silent, fixed_deviations = FALSE)` in
  `R/opal-object.R`; called by `.opal_obj_make_runtime()`, `.opal_phase_runtime()` (kept, now one
  line) and `opal_mcmc()`.
* `fixed_deviations` is the one argument beyond the five asked for. The phase and MCMC tapes never
  touched `data$fixed_deviations`. Deriving it from the call's `random` would give NULL there, and
  assigning NULL removes a data element of that name, which they kept before.
* Design section 5 has a `constants = "fit"` argument for v7 (whose map the constants come from).
  Not added here: nothing reads it yet. Prior weights are always from `x$map`.
* No NEWS entry (internal). No roxygen change.

## Tests

* Installed into /opt/lib301a; base ca85ff29 into /opt/lib301a/base.
* Whole suite, not extended: 167 existing files, 40,641 expectations, 0 failures, 0 errors,
  345 skips, 36 warnings; plus `test-make-tape.R`, 8 expectations.
* 109 files naming objects, phases, MCMC, priors or lambdas, both on base: same counts per file,
  except `test-benchmark-models.R` (base is a `git archive` without `.git`: 4 git warnings).
* `test-prep-wf.R` (27 warnings) gives 27 on base too.
* `devtools::check()` not run.

## Mistakes made on purpose

| Mistake | Existing tests | New test |
|---|---|---|
| Prior weights from the call's map | none of 26 files fails | fails |
| `makeadfun_args` only on the object's runtime | none of 26 files fails | fails |
| `fixed_deviations` never set | `test-simulate-random-effects.R`: 5 failures | - |

The 26 files: those naming `phases`, `makeadfun_args` or `prior_mapped`, and
`test-simulate-random-effects.R`, `test-opal-object.R`.
