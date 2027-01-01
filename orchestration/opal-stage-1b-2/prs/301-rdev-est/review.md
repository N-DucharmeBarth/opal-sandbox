# Review of the rename `rdev_y` to `rdev_est` on the new engine (#301)

Head a8839b36 of `tmp-301-rdev-est` against e17dec35. Libraries of my own built from the
head, from e17dec35 and from `dev` a04317d4 (`git archive`, nothing in the shared
checkout was changed). Run unless marked "read". Report only; nothing committed.

## Verdict

**Blocking: none.** The rename does what the brief asks, results are identical to the
last bit, and fits saved by both older versions read and work. Two things should be
fixed (1, 2), both about a name that arrives and is lost or answered with the wrong
advice. Three cuts are possible (section "Is 77 lines needed").

## Should fix

**1. `opal_from_legacy(random = "rdev_est")` gives a model without random effects, and
says nothing.** The import ignores every name in `random` that it does not know
(`"nonsense"` too; the same at e17dec35). Before the rename no one had a reason to write
another name. Now the new engine's own name is the one that is lost:
`opal_from_legacy(data, calendar, parameters, map, random = "rdev_est")` has 0 random
rows, no message, and the new engine then fits the deviations as penalised fixed
effects; `random = "rdev_y"` gives 75 random rows and `rdev_est` random on the new
engine. *Effect*: another model than asked for, silently. *Fix*: stop on a name in
`random` that is no vector of 0.2.0, and for a present name say the reverse of the hint
that the calls on the new engine now give ("here it is `rdev_y`").

**2. An object taken with `readRDS()` is told to be fitted again, where saving and
reading mends it.** `saveRDS(fit)` is an ordinary way to keep a fit. Such an object of
e17dec35: `validate_opal_obj()`, `opal_estimates()`, `init_from()`, `summary()` and
`opal_update(control = )` work; `opal_check()` gives "The fit check failed" with the
text below; `opal_report()`, `opal_diagnose()`, `opal_rtmb()`, `opal_data_weights()`,
`opal_compare()` and a refit stop with `opal_engine_inputs_changed`: "This object was
made with another version of opal's new engine ... Set the model up again and make a
new object ... and fit the new object if this one was fitted." The error is clear as an
error, and wrong as advice: `opal_save(x, file); x <- opal_read(file)` gives the object
back with `rdev_est`, and its report works (run). On such an object the hint is also the
wrong way round: `opal_phases(x, rdev_y = 2)` works and `rdev_est` is "Unknown
parameters". *Fix*: where the object still has a former name, the error names
`opal_save()` and `opal_read()`; one sentence. The draft says so; the user who meets the
error does not read the draft.

## Nits

3. On 0.2.0's engine `rdev_est` in a call gives "Unknown parameters: rdev_est", "The map
   contains unknown parameters", "Invalid random-effect names", without the hint. The
   tests ask for that; a user who moves between the engines would be helped by it.
4. The hint is also added to the errors of `opal_update(parameters = , map = , random = ,
   bounds = )` and `opal_obj(setup, ...)`, which refuse these arguments on the new
   engine whatever they name (see the cuts).
5. Merging with #303 (`tmp-303-outputs`, d2559143): text conflicts in
   `R/opal-lifecycle.R` and `dev/CONFIG-SPEC.md`, and seven new lines of its tests name
   `rdev_y` on new-engine objects (`git merge-tree`, not resolved).

## What I confirmed

**Identical to e17dec35 to the last bit** (`identical()`), four models on the new engine
(penalised; four deviations at a bound and one fixed; random deviations; two phases) and
three on 0.2.0's: objective and gradient at the start, objective, estimates, iterations,
the table of `opal_estimates()` without the engine's name, standard errors, terms,
numbers at age, check and its gradient, random effects. The only difference is the
vector's name in the error of `opal_data_weights()` for random effects.

**Fits saved by e17dec35 and by `dev` a04317d4**, read with the head (four new-engine
fits each):
* `opal_read()` gives `rdev_est` in the parameter list, `opt`, random set, phases, phase
  records, passes and the stored check; the old name is left nowhere outside `config`.
* Report, estimates, check and numbers are identical to what the saving version gave.
* Against a fresh fit: `delta` 0, largest difference of an estimate 0, all compared.
  Start values identical to those from the fresh fit. Refit: the same objective (two
  within 1.4e-12, as a refit from the optimum is).
* Saved again and read with `rebuild = TRUE`: the same fit and identity.
* The three 0.2.0 fits of each version: the object is the file's, untouched, `rdev_y`.

**The old name arriving at a new-engine object**:
* `phases` (`opal_phases()`, `opal_update()`, `opal_obj(setup, phases = )`): error with
  "On the new engine `rdev_y` is `rdev_est`."
* An `opt` with the old names, with both mixed, and `opal_fit(start = )` with the old
  names: translated; the objective is the fit's own.
* `get_bounds()` of a runtime: -5 and 5 for the deviations. `simulate()` runs.
* A bare list of the new engine after `c()`: "unknown parameter(s) rdev_est", so the gap
  left in B3 (a list that lost its mark) is closed for any model with deviations.
* `opal_from_legacy(random = "rdev_y")`: random on both engines, bounds kept.
* Profiles, jitter, multistart and the bias adjustment still refuse a new-engine object
  (part C and D), so no name can be lost there yet.

## Is 77 lines needed? Three cuts (read; no result would change)

* **The hint on arguments that are refused anyway**, about 16 lines: the list branch of
  `.opal_former_name_text()`, the `mget()` plumbing in `opal_update()` and
  `opal_obj()`, the second argument of `.opal_update_check_v7()`. Keep the hint for
  `phases`, the one argument that is accepted.
* **`.opal_stored_names()`** (B3, 8 lines with its call): after this change only an
  object that came past `opal_read()` still has a former name, and it is half served
  (names yes, report no). With finding 2 fixed it has no use.
* **Two helpers for one table**: `.opal_present_name()` and `.opal_former_name()` are
  the same six lines mirrored; one function with a direction saves five.
What cannot go: `.opal_with_present_names()` and its block in `.opal_obj_migrate()`
(about 30 lines) are what makes stored fits work, and the brief asks for that.

## Later parts

* **#361** (fewer values than steps): nothing hinders. The engine reads
  `parameters$rdev_est[m$column]`; the stored-fit code renames by name and never by
  length; `get_bounds()` finds the elements by name.
* **#303**: see nit 5; who merges second changes seven test lines and resolves two text
  conflicts. Its derived quantities are not among what the migration renames
  (`derived` is left out on purpose): if #303 stores names of the engine there, a stored
  fit keeps `rdev_y` in them. To look at when #303 is merged.

## Messages, help, draft, NEWS

True as far as run: the errors, the NEWS sentence, "saved fits get the new name from
`opal_read()`", and both points of "What could go wrong". ENGINE-SPEC R33 says "decided
2026-12-30" (read). The draft's "An object taken with `readRDS()` cannot be reported or
rebuilt; saving it with `opal_save()` and reading it with `opal_read()` mends that" is
true (run).

## Not checked

MCMC fields of a stored fit (no draws can be attached to a new-engine object yet), the
four large models, priors given by name at import, the suite, `R CMD check`, the 22
mistakes on purpose, messages of 0.2.0's engine beyond those of the seven fits.

Scripts: `/tmp/claude-0/s/001378285473/scratchpad/design-check/rd/` (`m1.R` makes and
saves the fits with each version, `r1.R` compares results, `s1.R` stored fits, `b1.R`
and `b2.R` breaking).
