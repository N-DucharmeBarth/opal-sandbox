# Review of `design.md` (#301)

2026-12-25. Code: `/home/user/opal`, branch `read-300` (3db7469e). Line numbers are of that
commit; paths are under `R/` unless given. "Run" means checked in R with the package in
`/opt/lib300`; everything else was read in the code. Section numbers (§) are those of `design.md`.

Must-fix: 1-13 and 19. Should-fix: 14-17, 20-26. Nit: 18, 27-29.

## 1. What breaks or is silently wrong

**1. Must-fix. The new `.opal_engine_values(x, parameters)` overwrites an existing function.**
`.opal_engine_values(cfg, rows)` is at `engine-inputs.R:323` and makes the parameter vectors in
`.opal_engine_parameters()` (`:347`). A second definition in the package replaces the first or is
replaced by it, so either setup or the numeric pass fails.
*Remedy:* another name, for example `.opal_numeric_pass()`.

**2. Must-fix. `init_from(cfg, fit)` writes a v7 fit's selectivity into the wrong rows, without an
error.** It takes an `opal_obj` (`opal-legacy.R:2114`) and is in neither column of §3. It reads
`par_sel` as 0.2.0's fleet by slot matrix, in column order; the engine's vector goes version by
version, then slot. Run, with the engine's own start values given back to the configuration they came
from (so nothing should change):

| Model | Selectivity rows changed |
|---|---|
| Opakapaka | 14 of 18 |
| `io_yft` | 105 of 120 |
| `opal_baseline` | 84 of 90 |

The length check passes, because both hold the same number of values. Also, `fit$data` (`:2153`) is
NULL on v7, so the bias adjustment of fixed deviations is not carried over (R35) and the messages
about it are not given.
*Remedy:* a v7 branch that writes by the engine's parameter rows (`.opal_engine_parameter_rows()`),
in part B, with the round trip above as a test. Until then, refuse it.

**3. Must-fix. The gate covers exports, but the readers of `x$data` that fail are internal functions
of the "works" column.** A NULL there gives a wrong or missing message and no error:

| Reader | With `x$data` NULL |
|---|---|
| `.opal_warn_bias_below_one` (`bias-adjustment.R:776`, values at `:28`) | silent. Run: on a v6 object with b = 0.5 and random deviations it warns; without `data` it does not |
| `.opal_inform_init_bias_adj` (`lambdas.R:138`) | always says that `init_bias_adj_a` is missing (run) |
| `.opal_warn_tempered` (`opal-mcmc.R:102`) | never warns (run) |
| `.opal_warn_lambda_identifiability` (`opal-lifecycle.R:982`) | never warns |
| `.opal_start_report`, `.opal_start_findings` (`opal-object.R:657`, `:687`) | read `lf_switch` and the `lp_*` report names: an empty diagnosis of a failed start |
| `.opal_check_draws`, start diagnosis (`opal-validation.R:345`, `:85-96`) | `.opal_diagnose_report(x$data, ...)`, `x$data$catch_obs_ysf` |
| `.opal_build` (`opal-object.R:1013`, `:1025`), `opal_read` (`opal-io.R:276`) | catch check passes on NULL (run); `x$data <- .opal_fill_length_grid(x$data)` |
| `validate_opal_obj` (`opal-object.R:217-245`) | requires `data` and the name `"opal_model"`: stops every v7 object |

`x$data`, `fit$data`, `object$data` or `obj$data` is read on 83 lines in 20 files (comments left out).
*Remedy:* list these readers in the note with what each does on v7; read the element through one
function that stops on a v7 object; add a test that scans the package's code for direct reads
outside the 0.2.0 files.

**4. Must-fix. Names of parameters disappear.** `.opal_plot_meta()` returns NULL when
`x$data$n_year` is NULL (`plot-meta.R:89-90`); then `.opal_names_context()` (`opal-names.R:101`) and
`.opal_named_rows()` do too (run). `.opal_sel_fit_context()` (`opal-estimates.R:861`) reads forms,
bases and grids from `fit$data`. The failures are caught, so `opal_estimates()`, the messages on
bounds, `summary()` and `opal_compare(parameters = TRUE)` fall back to engine names without a word. §4 only says that the names in
`configuration$setup` come from the new tables. A partial repair is worse: the selectivity names
assume the fleet by slot matrix of finding 2 and would label the wrong element.
*Remedy:* on v7, make every name from the engine's parameter rows and the stored `config`; say so in
§4, with a test on a model with at least two fleets.

**5. Must-fix. Constants "from the object's map" are wrong for a stored profile fit.**
`opal_profile()` keeps each conditional fit as a complete object (`opal-sensitivity.R:103`), whose own map has the pinned
element fixed. Rebuilt later (`opal_rtmb()`, or read with `rebuild = TRUE`), its constants are made
from that map: under `prior_mapped_only` the pinned prior is dropped (`engine-inputs.R:448-457`) and
the objective is no longer that of the fit. From #361 on the bias adjustment has the same problem.
0.2.0 avoids it by storing the resolved priors, marked as resolved (`opal-sensitivity.R:66-71`,
`lambdas.R:172`).
*Remedy:* the constants in the stored `engine_inputs` are the reference. The tape builder uses them as
they are; only a function that means to change them (#361) makes them again. The map in the inputs
must still be the tape's, because `simulate()` reads it (`engine-objective.R:122`). Correct
the sentence in §5 and test a rebuilt profile fit.

**6. Must-fix. Every point of `opal_profile()` fails.** Its components are the report names
`lp_prior_w`, `lp_penalty_w` and so on (`opal-sensitivity.R:99-102`). The engine has none of them, and
`data.frame(value = , component = character(0), ...)` stops with "arguments imply differing number of
rows: 1, 0" (run). The error is caught and becomes a failed row.
*Remedy:* fix the names of the terms in §6 (they are also the interface of `opal_data_weights()` and
of the tests), and say how they map to today's.

**7. Must-fix. `opal_grid()` and `opal_grid_mcmc()` cannot be in the "works" column.** A scenario is
a list of arguments of `opal_update()` (`opal-sensitivity.R:168`). §4 refuses data, parameters, map,
random, bounds, phases, priors and lambdas, so a grid could only vary `control`, `makeadfun_args` and
`metadata`. The refusals are caught and shown as failed scenarios.
*Remedy:* for v7, scenarios are configurations or setups, a new interface to be specified; or refuse
both until it is. An internal update that changes only the map or the values does not help: a
scenario is a change of the model, and the tables would be untrue.

**8. Must-fix. The identity changes with things that §4 says are not in it.**
* *Phases.* `config` is hashed without `outputs` only. It holds the `phases` table and the `phase`
  column of `parameters`. So a change of phases changes the identity, against §4 and topic 2 of
  the test brief.
* *Outputs.* `identity$outputs` is inside `x$identity`, which is hashed whole for the runtime
  cache (`opal-object.R:143`) and compared whole by `.opal_check_identity(scope = "fit")`
  (`opal-lifecycle.R:845`), which also ties the check and the stored analyses to the fit. A new
  `outputs` table would make all of them stale, against R5 and R6.
* *Text only.* `origin` in `parameters` and `cfg$legacy` (248 of about 450 KB on Opakapaka) are
  hashed too: two equal models differ.

*Remedy:* list what is removed before hashing (`outputs`, `phases`, the `phase` and `origin` columns,
`legacy` where it does not reach the engine); leave `outputs` out of the runtime id and the
check's identity.

**9. Must-fix. The signature misses the functions of the forms.** Following the calls from
`.opal_engine_objective()` reaches 67 functions, but not `sel_logistic()`, `sel_double_normal()` or
`sel_double_richards()` (run): the registry names them as strings (`opal-forms.R`, field `engine`) and
`.opal_form_function()` looks them up. A changed selectivity curve would leave the signature the same.
User forms (#384) are missed as well, and so is data the functions read, such as `.opal_forms`.
*Remedy:* add the `engine` functions of all registered forms to the start of the search, and the
registry fields that the engine reads; for a user's form, the checksum of its own function. A test:
change the body of one form, and the signature differs. Compute it once per session, because
`.opal_obj_compatible()` asks for it at each use.

**10. Must-fix. Functions that take an object and are in neither column.** Besides `init_from()`:
* `opal_set_prior_lambda()` (`lambdas.R:256`) reads `x$data$priors` and says "No prior is defined
  for ...", which is false on v7; it then calls `opal_update(priors = )`, which §4 refuses.
* `opal_from_fit()`, which `opal_save()` calls (`opal-io.R:124`); `opal_par_index()`;
  `opal_as_tmbfit()`.
* Functions that take the *runtime* of the object: `get_par_table()`, `get_cor_pairs()`,
  `project_*()`, `get_bounds()`, `check_estimability()`, `plot_*(data, obj)`. A gate on class
  `opal_obj` never sees `opal_rtmb(x)`.

*Remedy:* complete the table; put a mark (attribute) on a v7 runtime that the gate also reads; make the
test go through all exports with both an object and its runtime.

**11. Must-fix. `opal_derived()` is refused, but works on any object and is needed.** It only reads
`x$derived` (`opal-posterior.R:16`). `plot_opal_profile()`, in the "works" column, calls it
(`opal-sensitivity.R:129`), and it is how a user reads a profile. *Remedy:* move it to "works". What
#303 adds is the derived quantities, not this reader.

**12. Must-fix. `x$config` on a v6 object is not NULL.** `$` on a list matches partial names, so it
returns `x$configuration` (run: a plain list). "`opal_estimates(fit)` reads `x$config` when `cfg` is not
given" would pass that list on for v6. *Remedy:* `x[["config"]]` everywhere, or ask `.opal_is_v7()`
first; a test on a v6 object.

**13. Must-fix. `opal_phases()` works, but its result has no use.** Its only use is
`opal_update(x, phases = )` (its help, `opal-phases.R:401` and `:417`), which §4 and §11 refuse. R6 does
not refuse phases: it names data, parameters, map and bounds.
*Remedy:* allow `phases` in `opal_update()`. Phases do not change the model and are outside the
identity. The table is then the default, and the object's `phases` is what the fit used. Otherwise
refuse `opal_phases()` as well and name the verb.

**14. Should-fix. `print(setup)` and `opal_obj()` use an empty `inputs` as "cannot be built".** For
every `"event_walk"` setup, `print()` would say "Not built by opal_obj() in this version of opal: ."
with no reason (`opal-setup.R:195-198`). `opal_obj()` has the same test (`opal-object.R:421-427`) and
would go on with NULL inputs. The setup messages that read the adapter's `inputs$data`
(`.opal_warn_compositions_without_catch()`) need a source too. *Remedy:* decide by `setup$engine`; list
the setup messages that read `inputs`.

**15. Should-fix. Texts that advise what v7 refuses.** `opal_update(x, bounds = )` in
`.opal_at_bounds_warning()` (`opal-lifecycle.R:662`), `opal_update(data = )` in the bias warning
(`bias-adjustment.R:819`), `opal_obj(y$data, ...)` in the advice of `opal_read()` (`opal-io.R:234`).
*Remedy:* a row in §7; a test that no message on a v7 object names a refused call.

**16. Should-fix. "Different from the stored one: error, today's check" is not today's.**
`opal_data_weights()` uses `cfg` only for names and falls back silently
(`opal-data-weights.R:109`). The check of `opal_estimates()` compares with `fit$data`, which is gone,
and lets a configuration through whose priors, starts or phases differ. *Remedy:* define it: the
hash of finding 8, one class for both functions.

## 2. The specification and the decisions

**17. Should-fix, for the user. Keeping `"0.2.0"` as the default goes against the written rules.** R3 says
that `engine_inputs` *replaces* `inputs` and `engine` *becomes* `"event_walk"`; the row of #301 says
"no configuration reaches the adapter"; two messages of CONFIG-SPEC 9.4 "go with #301". The note says
that the row is "met for `event_walk`", which is another rule. These lines are proposals, not entries of
13.1, so they can change, but the note should ask for that. *Remedy:* put the texts to change (R3,
the row of #301, CONFIG-SPEC 9.4, the "from #301 on" places in 3.3, R23 and R57) in the question
to the user.

**18. Nit on R8.** R8 itself does not name `RTMB::TapeConfig()`; only the row of #301 (line 1619) and topic 7 of
the test brief do. The note is right about the option, so correct those two, and leave R8.
R9 and R35 agree with finding 5: "a profile pins its parameter in the map, but these constants stay
those of the fit".

## 3. Sections 4 and 5

**19. Must-fix. Compression is lost in the processes of an MCMC with the Laplace
approximation.** `opal_mcmc(laplace = TRUE, metric = "unit")` hands the object to the chains'
processes. There its pointers are dead, and TMB tapes again, the Hessian included, under the default of
that process. Restoring the option in the parent does not matter; the child never had it. Run, Opakapaka with
`rdev_y` random, a compressed object after serialising, first value:

| Option when it is taped again | Time | Peak memory |
|---|---|---|
| on | 1.9 s | 0.62 GB |
| off | 13.7 s | 2.08 GB |

The value is the same. With four chains the memory is needed four times; `io_yft` would not run (§2,
point 5). "Set and restored inside parallel workers" does not say how: SparseNUTS starts the processes, and opal has
no code in them. Sampling the joint density, the default, has no such Hessian and is not affected.
*Remedy:* set the option inside what the child evaluates (for example a wrapper around the
object's `fn` and `gr` that sets it, evaluates and restores); test it with a serialised object, by the
option in force when it is taped again. If that is not possible, refuse Laplace sampling for v7 with a clear
message.

**20. Should-fix. Part A is not free of changes as described.** The three builders differ:
only `opal-object.R:502` sets `data$fixed_deviations`; `opal-phases.R:306` and `opal-mcmc.R:123` do not.
It decides what `simulate()` draws. *Remedy:* say that the difference is kept (an argument) or
removed (a change to state). Also give the allowed values of `constants`: only `"fit"` is named.

**21. Should-fix. `matmul` is listed as a setting of the build, but is set per operation today**
(`engine-likelihood.R:37-39`, `utils.R:5-7`), and restored there. *Remedy:* leave it; the build has
one setting, the compression. `TMB` is not in `DESCRIPTION`, so it has to be added.

## 4. Two engines side by side

It is sound as a way of working, if the gate is complete (findings 3 and 10). Costs that the note leaves out:

**22. Should-fix.**
* *One configuration, two models.* Under the default preset the engines differ by decision (R57
  shared priors, R23 youngest class, R18 snapshots, R29 penalty, R32 constant). "The tables describe
  the model, not the program" is then not true, and neither the configuration nor a script that
  stores it says which one was fitted. *Remedy:* `print()` and `summary()` of setup and object name
  the engine and contract; `opal_compare()` says so when two fits differ in it.
* *The later change of the default is not small.* All tests, vignettes and stored examples that read
  `x$data` or the report of a configured object change on that day, just before #309.
  Seven of the eight vignettes contain `$data`. *Remedy:* a CI job that runs the suite with the new default from
  part B on, with the list of expected failures; plan the change as a pull request of its own size.
* *Little use before the change.* Users who do not set the argument never run the new engine, so
  problems show late. *Remedy:* name the case studies that run with `"event_walk"` in the meantime.

**23. Should-fix. "A change of size, not of time" (§10) is not so.** `validate_opal_obj()` hashes the
target on every call. Run, one hash:

| Model | `data` | `config` + `engine_inputs` | Time per hash, old / new |
|---|---|---|---|
| Opakapaka | 0.09 MB | 0.60 MB | 0.002 / 0.008 s |
| `io_yft` | 1.6 MB | 5.7 MB | 0.009 / 0.038 s |
| `opal_baseline` | 10.6 MB | 32.2 MB | 0.06 / 0.27 s |

(Sizes by `object.size()`.) A profile stores a full copy per point. *Remedy:* give these numbers in
the note; store conditional fits without `config` and `engine_inputs`, or hash the two once and keep
the hash.

## 5. The cut, and missing tasks

**24. Should-fix. B is too large and depends on C.** It has the object, the gate, the numeric pass, checks,
fits and the readers. Between B and C a configuration with a `phases` table would be fitted, because
`opal_fit()` runs phases itself. *Remedy:*
* **B1** setup, object, gate, identity, `opal_update()`, save and read, `opal_build()`;
* **B2** tape, numeric pass, check, diagnose, start diagnosis, fits *with phases*;
* **B3** names, `opal_estimates()`, `opal_data_weights()`, `opal_compare()`, `init_from()`.

C keeps profile, jitter, multistart, grid and MCMC, and each is in the gate's table until then.

**25. Should-fix. Tasks not in the note.**
* The tests that waited for fits (ENGINE-SPEC, row of #300): rounded against unrounded data on a real
  model, recovery with 5, 15 and 30% of the fish outside the range (#380), theta at its bound.
* Removing the restart `opal_every_prior` (`engine-inputs.R:496`, `opal-setup.R:146`) for
  `"event_walk"`, with the sentences in R57, 13.1 and CONFIG-SPEC 9.4. While the default is `"0.2.0"` it
  must stay for that engine.
* `.opal_engine_one_biology()` stops with an unclassed text that starts with "internal:"
  (`engine-inputs.R:278`). Called from `opal_setup()` it is a user's error: it needs a class, an id in
  CONFIG-SPEC and another text.
* `opal_setup()` still requires a `length_weight` for weight compositions that are out of use, only for the
  adapter (notes of #298).

## 6. Can the tests be written from the note?

**26. Should-fix. Not for these. Each needs one line in the note.**

| Interface | Missing |
|---|---|
| `opal_engine_unsupported`, `opal_update_configured` | the full class or id as a test catches it, and the fields |
| `engine =` with a wrong value | the class |
| "an object says which contract it has" (topic 1) | where: `x$model$scientific_version`, or `summary()` |
| `opal_report()` on v7 | names and shapes of the values that topics 4, 6 and 8 need: terms, spawning output, catch, not taken |
| identity (topic 2) | where it is read; what does not count (finding 8) |
| phases and identity | brief and design contradict each other as built (finding 8) |
| refused `cfg` (topic 11) | the class, and what counts as different (finding 16) |
| messages of §7 | ids for creep on import and for a prior on random deviations; the threshold (R53: 1e-6) and the unit of the share in `fit_catch_not_taken` |
| `harvest` check | the rate at age, summed over fleets, is not kept by the walk: say that it is computed, and its name |
| `opal_grid()` | what a scenario is (finding 7) |
| compression (topic 7) | the brief names `TapeConfig()` only: add `TMB::config(DLL = "RTMB")`, field `tmbad.sparse_hessian_compress`, and a failed build |

**27. Nit.** Topic 12 of the brief ("none gives a value made from missing data") needs the list of exports with a call for each;
give the author a table, or they will write one that differs from the gate's.

## Smaller points

**28. Nit.** "A user's own setting of the option is kept if it is already 1": a user who wants it off cannot
have that, since 0 is also the default. Say so in the help, or add an R option.

**29. Nit.** The numeric pass takes 0.29 s on `io_yft`, `opal_model()` 0.19 s (run, single
measurement). `.opal_check_draws()` calls it for every retained draw, so 2,000 draws take about 10
minutes. The function has to take the parameters and the prepared inputs, not `x`, so that nothing is prepared again per draw.

## Not checked

The full test suite was not run. Finding 19 was tested by serialising the object within one process, not with real chains.
The effect of finding 5 was read from the code, not run, because no v7 object exists yet.
