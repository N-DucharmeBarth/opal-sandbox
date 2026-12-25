# #301: `opal_obj()` and fits on the new engine: design

2026-12-25. Reads with ENGINE-SPEC (R2 to R9, R53, sections 11 and 12) as on
`300-likelihoods` (3db7469e). Rules marked **(P)** are my proposals; the rest is in the
specification. Status: for review.

## 1. What #301 delivers

A configuration can be set up, built, fitted (penalised, phased, with random effects),
checked, diagnosed, profiled, sampled, saved and read on the new engine, and gives what
0.2.0's engine gives under the legacy preset. Not in it: projections (#310), `get_*()`
tables and plots (#311), residuals and reference points (#312), SDs of derived quantities
(#303), the bias adjustment after a refit (#361, #373).

## 2. What first fits showed

Bundled models, legacy preset, `checks/first-fits.R` and `first-laplace.R`, new / 0.2.0:

| Model | Objective at the end | Gradient | Fit, s | Build, s |
|---|---|---|---|---|
| Opakapaka | 1832.412128 both | 0.0092 / 0.0058 | 0.1 / 0.1 | 0.3 / 0.4 |
| `io_yft` | 14406.5848 both | 0.0021 / 0.0022 | 3.0 / 3.8 | 1.9 / 15.5 |
| `opal_baseline` | 4087.142542 both | 0.0016 / 0.0021 | 12.8 / 10.6 | 4.2 / 23.4 |
| `wcpo_bet` | 296,779.5 / 297,722.1, **neither converged** | 9.7e3 / 9.7e4 | 90 / 69 | 1.4 / 20.8 |

Largest relative difference of the spawning output at the end points 8.5e-6 (three models).
Times are single runs beside other work: the build is clearly faster, the fits are not
shown to differ.

What the design takes from it:

1. **Order.** The estimated vector can be in another order than in 0.2.0 (`wcpo_bet`:
   `log_cpue_q` after the deviations). Compare by parameter name and element, never by
   position. My own first comparison got this wrong and showed a difference that does not
   exist.
2. **`wcpo_bet` does not converge** on either engine from these starts: both stop where the
   catch can just be taken. The engines agree there (objective to 2e-15). Their gradients differ
   by up to 60% there, by rounding alone: the slope changes by 2e8 when log B0 moves by
   1e-13. It is no model for a test of fits.
3. **Compare engines at the same point.** Two optimisations from a poor start can part by
   rounding and end in different minima. The tests of fits evaluate both engines at each
   end point, and refit both from the same good point.

With random recruitment deviations (Opakapaka, 8 fixed, 119 random; `checks/first-laplace.R`,
`laplace-end-points.R`):

4. The marginal likelihood and its gradient agree at the start and at 4 random points. From the
   same start the two fits ended in **two different minima**, 1868.366 (new) and 1869.108
   (0.2.0). Both are real: each engine gives the same value at each, to 12 digits. So the new
   engine is not better here; the optimiser took another path. `opal_multistart()` is the
   answer for users.
5. **Memory** (`checks/laplace-memory.R`, new engine). TMB's option
   `tmbad.sparse_hessian_compress` changes no value and decides whether a fit is possible:

| Model | Without: first value, peak | With |
|---|---|---|
| Opakapaka | 21.6 s, 3.77 GB | 2.7 s, 0.60 GB |
| `io_yft` | stopped at 15 GB | 67 s beside two other runs, 1.38 GB |

   Today no function of opal sets it; only one of opal's scripts and a test do. A user who
   makes the deviations of `io_yft` random runs out of memory without a word on the remedy.

## 3. Both engines side by side until the last function is moved (P)

After #301 many functions still read 0.2.0's data and report. If `opal_obj(setup)` changed
its engine at once, `dev` would have no plots, projections or residuals for any
configuration for some weeks, and their tests could not run. But objects of 0.2.0 have to
keep working until #309 anyway, so both kinds of object exist in any case.

* `opal_setup(cfg, engine = c("0.2.0", "event_walk"))`. `setup$engine` holds the choice (the
  field exists today). With `"event_walk"` the setup has `engine_inputs` and no `inputs`;
  with `"0.2.0"` it is today's object, unchanged.
* The default stays `"0.2.0"` until #310, #311 and #312 are in; then one small pull request
  changes the default. #309 removes the argument with the engine.
* A configuration that 0.2.0 cannot run (`.opal_adapter_limits()`) keeps today's message
  under `"0.2.0"`; the message now names `engine = "event_walk"`. `opal_obj()` keeps its error
  for it. An argument is never changed silently.
* What the user reads depends on the engine: messages that are true for the new engine only
  (section 7) are given with `"event_walk"`, and the handlers that hold them back stay for
  `"0.2.0"` until #309. So the row of #301 in ENGINE-SPEC 12 is met for `"event_walk"`: no
  such configuration reaches the adapter.
* The engine is an argument and not a setting: the tables describe the model, not the program.

**One gate.** Every exported function that takes an `opal_obj` either works on a v7 object
or stops with class `opal_engine_unsupported`, which names the function and says to use
`opal_setup(cfg, engine = "0.2.0")` until it is moved. Never a NULL read as data: a v7 object
has no `data` element, and `x$data$something` would be NULL without an error. A test goes
through the exports and fails for a function that does neither. The list of refused
functions is one table in the code, and gets shorter with each issue.

| Works on v7 after #301 | Refused until |
|---|---|
| `opal_build`, `opal_rtmb`, `opal_fit`, `opal_attach_fit`, `opal_check`, `opal_diagnose`, `opal_update`, `opal_phases`, `opal_phase_records`, `opal_profile`, `plot_opal_profile`, `opal_jitter`, `opal_multistart`, `opal_grid`, `opal_grid_mcmc`, `opal_grid_draws`, `opal_mcmc`, `opal_attach_mcmc`, `opal_save`, `opal_read`, `opal_estimates`, `opal_data_weights`, `opal_compare`, `opal_report`, `validate_opal_obj`, `print()`, `summary()` | |
| | #302: `opal_catchability` |
| | #303: `opal_derived`, `opal_posterior` |
| | #310: `opal_project`, `project_*` |
| | #311: `get_cor_pairs`, `get_par_table`, `plot_*` but the profile's |
| | #312: `opal_osa`, `plot_osa_*`, `opal_msy`, `plot_composition`, `plot_prior_posterior` |
| | #361/#373: `opal_bias_adjust`, `methot_taylor_ramp` |

`rebuild_opal_object()`, `opal_fit_object()` and the other functions of the old class
`opal_fit` never take a v7 object.

## 4. The v7 object

| Element | Content |
|---|---|
| `model` | `name` `"opal_engine"`, `scientific_version` `"opal_model_contract_v7"`, `signature` |
| `config` | the `opal_config` as given to `opal_setup()`: data and tables (R5) |
| `engine_inputs` | the inputs of setup, without `parameters`, `map`, `random`, `bounds`, `phases` |
| `parameters`, `map`, `random`, `bounds`, `phases` | as today, at the top. One place per fact: the runtime builder puts them back into the inputs |
| `configuration$setup` | names and plot tables, now from the new tables (labels also without a length grid) |
| `fit`, `mcmc`, `mcmc_history`, `validation`, `derived`, `provenance`, `build`, `control`, `makeadfun_args` | as today |

* **Contract.** Functions ask `.opal_is_v7(x)`, which reads `model$scientific_version` and
  nothing else (section 11). `.opal_obj_compatible()` accepts v6 with 0.2.0's metadata and v7 with
  the engine's.
* **Signature** (P): the checksum of the text of the engine's functions, found from
  `.opal_engine_objective` through the functions of the package that it calls, in
  alphabetical order. Today's covers `opal_model()` alone. As today a difference is a warning.
  The text is written with LF on every system, so one value serves (0.2.0 needs two).
* **Identity** (R5): model, `config` without `outputs`, `engine_inputs`, parameters, map,
  random set, bounds, `makeadfun_args`. `identity$outputs` is the hash of the `outputs` table.
  Phases and `control` are not part of it, as today.
* **`opal_update()`** (R6): `data`, `parameters`, `map`, `bounds` are errors of class
  `opal_update_configured`, naming the verb (`parameter_values()`, `priors()`, `setting()`,
  ...) and "run opal_setup() again". (P) The same for `random`, `phases`, `priors` and
  `lambdas`, which the tables also describe, and which `opal_obj(setup)` already refuses.
  `control`, `metadata`, `makeadfun_args` stay. `outputs` comes with #303.
  A v6 object made from a setup keeps today's behaviour.
* Internal changes of a start or a map (profile, multistart, jitter, grid) go through an
  internal function that does not pretend to change the configuration. A profile pins its
  parameter in the map and keeps the constants of the fit (R9, R35).
* **Reading.** `opal_read()` of a v7 file rebuilds and compares as today. When the inner
  optimisation fails during `rebuild = TRUE`, the error says that, with the message of the
  inner problem, and not "the objective differs".

## 5. One place builds a tape

0.2.0's tape is built in five places (`opal-object.R`, `opal-phases.R`, `opal-mcmc.R`,
`opal-fit.R`, `example-assessment.R`). First step, alone and with no change of results: the
first three (those that take an `opal_obj`) call

```
.opal_make_tape(x, parameters, map, random, silent, constants = "fit")
```

Then that function gets its second branch for v7: the engine's inputs with the given
parameters, map and random set, the constants that depend on them
(`.opal_engine_map_constants()`, R9), `RTMB::MakeADFun()`, and the caller's
`makeadfun_args`. The two of the old class `opal_fit` keep their own until #309.

* **R9.** A phase holds deviations by its map, but they count as estimated: constants come
  from the object's map. Likewise a profile. Only the joint density of MCMC may have others,
  from #361 on. So `constants` names whose map: that of the object, never of the call.
* **R8.** Every global tape setting that opal changes for a build is put back when the build
  ends, by success or by error. There are two: `matmul` of `RTMB::TapeConfig()`, and (P) the
  compression of the random-effect Hessian, **switched on for every v7 object with random
  effects** (section 2, point 5). That option is one of `TMB::config(DLL = "RTMB")`, not of
  `RTMB::TapeConfig()` as the specification says; R8 and the row of #301 are corrected. The
  Hessian is taped at the first marginal value, not by `MakeADFun()`: the runtime builder
  tapes it (as `.opal_runtime_tape_hessian()` does today) inside the setting. A user's own
  setting of the option is kept if it is already 1. Tests read both functions, all fields.
  `TMB` becomes an import if it is not one.
* **Bounds.** `engine_inputs$bounds` also has rows for elements that are fixed or random. The
  optimiser's bounds are those of the first element of each map level, in the order of the
  tape's vector, without random effects. MCMC on the joint density has infinite bounds for the
  random effects, as today.

## 6. Values after a fit

The tape reports only `objective_terms`. Everything else comes from one numeric pass,
`.opal_engine_values(x, parameters)`: the walk with `keep_history = TRUE`, the predictions and
the objective by term. `opal_report(x)` gives that list for a v7 object; its names are internal
until #303 and #311 fix them, and its help says so.

`opal_check()` and `opal_diagnose()` read this list and keep their check names, tolerances
and results:

| Check | On the new engine |
|---|---|
| `initial_equilibrium` | penalty of the initial removals within `penalty_tolerance` |
| `harvest_penalty` | sum of the removal events' penalties within `penalty_tolerance` |
| `population`, `mortality`, `maturity`, `spawning_potential`, `weight`, `selectivity`, `steepness`, `recruitment`, `spawning_output`, `depletion` | the same quantity, over all versions and partitions in use |
| `harvest` | largest harvest rate at age, summed over fleets, after the cap, at most 1 |
| `catch_reconstruction` | largest catch not taken over `pmax(1, catch)` within `catch_tolerance` |
| `catch_observations_valid` | setup has refused bad catch, so TRUE |

(P) Reason to keep the definition of `catch_reconstruction`: a fit must not pass on one engine
and fail on the other. R53's message is separate and relative to the catch itself.

SDs: `sdreport()` gives the parameters. The four derived series of 0.2.0 (spawning biomass,
unfished, two depletions) have no SD on the new engine before #303, and `opal_check()` does
not need them.

`opal_estimates(fit)` and `opal_data_weights(fit)` read `x$config` when `cfg` is not given.
Given and different from the stored one: error, today's check. For v6 as today.

`.opal_attach_fit()` goes today through the old `opal_fit(data =, obj =, opt =)` for its
checks of layout, bounds and objective. These become a function of their own that both paths
call; same errors, same classes.

## 7. Messages with `engine = "event_walk"`

| Task | How |
|---|---|
| Biology that differs by partition; youngest class spawns | `opal_setup()` calls `.opal_engine_one_biology()` and `.opal_engine_spawning_message()` |
| `setup_composition_snapshot`, `setup_composition_outside`, `setup_dirichlet_empty` | no longer muffled |
| Different priors on one label (R57) | an error, `setup_share_conflict`; names the label and the priors that differ. Imported models with 0.2.0's repeated priors: once per element, as decided |
| `setup_truncate_tails` | only for schemes with rule `"truncate_predicted"` (legacy), from the new tables; help and CONFIG-SPEC 5.10 |
| Creep of an imported index out of time order | message at `opal_from_legacy()`; says that results differ from 0.2.0 and why (0.2.0 used row order) |
| Prior on random deviations | default preset: refused at setup, the deviations have their distribution already. Legacy preset: the fit stays as it is; only simulation stops (ENGINE-SPEC, "Simulation") |
| Catch not taken at the estimates (R53) | after a fit, message `fit_catch_not_taken`: fleet, step in calendar terms, share; the worst five, then a count |
| `setup_mortality_length_bins` just below its limit | enough digits that the two numbers differ |
| Which forms a fit used (#384) | `print(summary(x))` and `opal_compare()` name selectivity, growth, M and recruitment forms |
| Help | `weights()` (effective sample size 315, 81, 37 and 1,454 fish), `opal_osa()` only with #312 |

## 8. Pull requests

| Part | Content | Size | Needs |
|---|---|---|---|
| **A** `301-one-tape-builder` | section 5, first step: no change of results | small | nothing |
| **B** `301-object` | `engine =`, v7 object, gate, identity, update, save/read, tape, values, check, diagnose, fits (penalised, Laplace, attach), estimates, data weights | large | A, #300 merged |
| **C** `301-phases-mcmc` | phases, profile, jitter, multistart, grid, MCMC with workers; the benchmark harness through the new engine, 0.2.0 as reference | medium | B |
| **D** `301-messages` | section 7 | medium | B; beside C |

The change of the default is a fifth, after #312.

After B others can start: #361/#373 (needs C for MCMC only), #302, #303, #304, #308.

## 9. Tests

Hand-worked, by an author who reads ENGINE-SPEC, CONFIG-SPEC, the help and this note, but not
`R/engine-*.R`, nor the code of #301. `tests-brief.md` has the list. Beside them, in the worker's
part:

* The four bundled models, legacy preset: objective, terms, gradient at the start, a perturbed
  point and the 0.2.0 optimum of the reference fits (#340 A); then a refit from there. Matched
  by name and element.
* Deliberate errors: constants from the phase's map; bounds by position; `TapeConfig()` not
  restored after an error; a hash without `engine_inputs`; an outputs table in the target hash; a
  gate with one function missing. Each must be noticed by a test.

## 10. Against DESIGN 2, 6 and 7

Setup stays plain R and is tested without a tape (invariant 3); legacy results stay (4), v6 fits
are never read as something else (5); one place per fact (parameters, tape builder, table of
refused functions). Forward: partitions are in every check as "over partitions"; nothing assumes
one removal per step. Cost: the object holds the configuration and its inputs, on Opakapaka
about 620 KB instead of 112 KB. A change of size, not of time.

## 11. Open

* Whether 0.2.0's engine should get the compression too, for users of 0.2.x: a small change of its
  own, no change of results. I would do it (it is what makes `io_yft` with random effects possible).
* **For the user:** section 3, when the new engine becomes the default. The work is the same
  either way until #312: it is the default value of one argument.
* `phases` through `opal_update()`: today allowed on configured objects and keeps the fit. The
  proposal refuses it on v7, because the table would no longer be true.
