# #301 C1: review B (design, and breaking it), 2026-12-31

Fork branch `tmp-301-starts-profile`, head 81f33004 against ec643924. R 4.6.2 from the release
environment, `devtools::load_all()` of the head; the small model is `profile_config()` of
`test-profile-v7.R` (B0, q, five deviations: one fixed, two shared). No code of opal changed.

**Result: nothing blocking. Two things to fix, one of them only when #303 is merged; four questions of design.**

## Should fix

**S1. After `opal_update(x, outputs = )` (#303) every point of a profile is refused.** Not on this base;
on the merge of 81f33004 with `tmp-303-outputs` d2559143 (the R files merge cleanly; `dev/ENGINE-SPEC.md`
R6 conflicts, both change the same sentence).

```r
x  <- opal_profile(fit, "log_B0", b + c(0, 0.1))
x2 <- opal_update(x, outputs = out)          # one row more with adreport = TRUE; keeps fit and profile
p  <- opal_derived(x2, "profile")$fits[[2]]
validate_opal_obj(p); opal_report(p)
#> Error: The table `outputs` was modified directly; use opal_update(x, outputs = ).
```

The point takes `config` from `x`, but keeps its own `configuration$outputs_id`, which #303 compares
with the table. `opal_update(p, outputs = out)` still works, so the message is also the wrong advice.
The pull request that is merged second needs `.opal_point_whole()` to take `configuration$outputs_id`
from `x` as well, and a test. Also confirmed there: `opal_multistart()` calculates the outputs for each
start when the table is not the default (each of 3 starts has `derived$outputs`), as the worker's notes
say; a profile does not (`check = FALSE`), and `opal_update(point, outputs = )` gives the outputs of a
point with `pinned` kept.

**S2. A stored point given to a function says nothing useful.** `x$derived$profile$result$fits[[i]]` was
the way to a point on 0.2.0's engine, so scripts will do it.

| Call on the stored point | Result |
|---|---|
| `opal_report()`, `opal_check()`, `opal_estimates()`, `validate_opal_obj()`, `opal_save()` | `Invalid or unsupported opal_obj schema.` |
| `opal_fit()` | `argument "obj" is missing, with no default` |
| `print()` | about 500 lines, the whole list |

One message for class `opal_point` ("a stored point of a profile; `opal_derived(x, name)$fits` gives the
objects") in `validate_opal_obj()`, and a `print` method of one line, would do.

## Questions of design

**D1. The stored form holds today; what it rests on should be a written rule.** A point is whole only with
its fit, and its own identity then decides. Tried, and all refused or right:

| Attempt | Result |
|---|---|
| two profiles in one object (`name = "p2"`), read each | both right, points validate |
| a point of one profile put among the fits of the other; a record put on another fit (other bound of B0) | `Stored analysis is stale or has been modified` |
| a stored point made whole with another fit's configuration | `Model state was modified directly` |
| the record renamed by hand in `x$derived` | read under the new name, right |
| `pinned$at$value`, `pinned$configured` changed, `pinned` removed | `modified directly` (also in the tests) |
| `x` fitted again, or fitted otherwise | `derived` is emptied |
| `opal_update(x, phases = )`, `control`, `metadata`; `opal_check(x)` | profile kept, points validate, `phases` of a point stays `NULL` |
| `x$config$parameters$origin`, `x$config$outputs` changed by hand | `x` and the points validate (neither is in the identity) |
| engine signature changed: `opal_read()` with and without `rebuild`, a second profile, a saved point read and fitted again, a point of a point of shared elements | all work, objective to 1e-15 |
| profile of a point, same parameter | `The profiled element is already fixed.` |

Two weak places, neither reachable on this base:

* What describes the configuration but is stored outside `config` and `engine_inputs` goes out of step
  when `x` changes without a change of identity. `configuration$outputs_id` is the first (S1).
* `.opal_obj_migrate()` does not treat a stored point as an object. Its renaming goes into the point
  (it is not an `opal_obj`) but does not renew the point's identity: with a made-up former name
  (`log_B0` to `log_Bzero`, `.opal_with_present_names()` on the record) the parameters, the map and
  `pinned$at$parameter` of the stored point were renamed and `identity` was not. At the next renamed
  vector every stored point would be "modified directly". (Whole points of 0.2.0's engine are skipped by
  the renaming altogether.)

Proposed rule for R6: a stored point takes from its fit exactly what the identity hashes as a whole, and
a migration of an object migrates its stored points.

A form without these two places, for the lead to weigh: store only `pinned$at` and the fit of the point
(11 kB of 38 kB on the small model) and make the point again from `x` on reading. Prototype
(`.opal_pin(x, ...)`, put the stored fit in, seal): the identity is identical to that of the stored point,
only `build` and `provenance` differ; 0.24 s for a point on the small model against 0.04 s for all points
of `opal_baseline` now. It needs `.opal_pin()` to work without `x$fit` for a point of a point. I would
keep the present form for C1 and write the rule down.

**D2. `pinned$at`, and the arguments of `opal_profile()`, name an element by the engine's vector and
position** (`rdev_est`, 4), where the rest of the new interface uses the labels of the configuration
(`recruitment_deviation[2002]` in `opal_estimates()`). `opal_profile(fit, "B0", 7)`, `"rdev_y"` and
`"recruitment_deviation[2003]"` all give `Choose one fixed-effect parameter block.`, with no name that
would work. With #361 the position is no longer the step. The check after a change of the engine does
the right thing then (other lengths, so "fit again"), but the stored `at` and the printed
`Held by a profile: rdev_est[2] = 0.3` are in terms a user of tables does not have (DESIGN 2,
principle 3). Should `opal_profile()` on the new engine take the label, and `pinned$at` store it beside
the position, before the first version in which it works? Cheap now, a break later.

**D3. A point is the first object of the new engine whose model is not its configuration** (decided in
R35). Every later function that goes back to `x$config` has to look at `pinned`:

* C2: `opal_grid(point, scenarios)` with configurations would drop what is held; it should stop.
* #310: the projection of a point needs the inputs with the pin, as `.opal_check_engine_inputs()` makes
  them. One helper that gives the inputs of an object with its pin, used by that check and by the later
  parts, keeps this in one place.
* C3: `opal_mcmc(point)` tapes with `x$map`, so the pin should hold; to test there.
* `init_from(point$config, point)` gives B0 the held value as `init` with `estimate = TRUE`, and
  `opal_obj(opal_setup(point$config))` has no `pinned`: the draft says the second, a message at
  `init_from()` would say the first.
* Gated functions refuse a point as any object of the new engine (`opal_grid`, `opal_mcmc`,
  `opal_tune_sigma_r`, `opal_bias_adjust`: checked).

**D4. `opal_derived()` makes whole whatever has an element `fits`** (`is.list(result$fits)`, with partial
matching of `$`) in every record. Harmless now, and a grid's whole fits pass through; `result[["fits"]]`
would be exact.

## What a user meets (item 3)

| Input | Result |
|---|---|
| `NA`, `Inf`, a character, a duplicate | `Supply distinct finite profile values.` |
| values 1e-12 apart; integer values; unsorted | run; the table is in the order given |
| below the bound of B0 | `Profile values lie outside the configured bounds.`; exactly at the bound it fits and passes |
| element that is fixed, or a vector with nothing estimated (`log_h`) | `The profiled element is already fixed.` |
| `element = 0`, `element = 2:3` | `Invalid parameter element.` |
| the only free parameter | evaluated, in the tests |
| object not fitted | `Profiling requires a fitted model.` |
| `fit_args = list(check = TRUE)` | refused; an unknown or wrong argument is the `error` of every row, not an error of the call |
| phased fit | delta 0 at the estimate (-4e-15), passes |
| fit that has not converged (`iter.max = 2`) | deltas -0.004 and -0.013, `passes = FALSE`, nothing says the fit is the cause |
| every point fails | table with the errors, `components` is `NULL`, the plot is empty with ggplot's warning of removed rows; saved and read |
| a name that exists | replaced without a word (as on 0.2.0) |

Nits from this: the message for an unknown parameter names none; a negative delta deserves a line
("a point is below the fit: the fit is not at its optimum"); on `opal_baseline` with the default
`fit_args` all three points have `passes = FALSE` on both engines (gradients 2e-3 to 7e-3), so a first
plot is all crosses, and the help could say what to pass. All three are as on 0.2.0's engine.

## Simpler with the same result (item 4)

1. `.opal_active_position()` (`R/opal-pinned.R` 34-39) is `removed`, which `opal_profile()` has already
   (`R/opal-sensitivity.R` 76-77): give it to `.opal_pin()`. 6 lines and a second derivation less.
2. The attribute `order` of a stored point (`opal-pinned.R` 60-61, 66): `union(names(x), "pinned")` gives
   the same order (the test `names(point)` says so). 2 lines and one attribute of the stored form less.
3. `if (is.null(point)) return(NULL)` in `.opal_point_store()` (line 58) is not reached: a point is
   stored only when its fit succeeded.
4. The message of `.opal_check_engine_inputs()` (`R/opal-object-v7.R` 326-329) asks `!is.null(x$pinned)`
   twice in a row; one `if` with the whole clause reads more easily.

Nit: `validate_opal_obj()` does not compare `pinned$at` with the map and the values (with the internal
seal a point can say `rdev_est[5]` and hold `log_B0`); only reachable with `opal:::`.

## Memory and time on `opal_baseline` (item 5)

3 values of `log_B0` (estimate - 0.1, + 0.05, + 0.15), the two engines side by side on 4 cores.

| | New engine | 0.2.0 | Claim (20 values) |
|---|---|---|---|
| Fit | 60 s | 117 s | 64 s / 123 s |
| Profile | 109 s, 36 s a point | 203 s, 2 points fitted, about 100 s each | 34 s / 100 s a point |
| Fit object; stored point | 32.4 MB (28.0 configuration); 0.16 MB | 10.8 MB | 38 MB; below 0.1 MB |
| 20 points, extrapolated | 36 MB stored, 144 MB whole for 3, so about 760 MB for 20 | | 39 MB / 793 MB |
| File, save, read | 6.2 MB, 0.8 s, 0.5 s | 12.3 MB (2 points) | 6.8 MB, 0.4 s |
| `opal_derived()` | 0.04 s | | 0.1 s |

The claims hold. Deltas of the two engines at the two values both fit: 0.134868 against 0.134838 and
1.157436 against 1.157350. At the lowest value 0.2.0's engine stops at the start (catches exceed the
stock) and the new one fits (delta 0.571), as the notes say for their lowest value.

## Not checked

Equality with 0.2.0's engine beyond these values, R9, the tests and mistakes on purpose, `opal_compare()`,
help and NEWS text (all reviewer A's). The whole test suite and `R CMD check`. The run with 20 values
(3, extrapolated). Memory inside the session that makes the profile. The plot by eye. Windows. Files of
earlier versions. #361 and #310 only by reading, with no prototype: neither has code to build against.
