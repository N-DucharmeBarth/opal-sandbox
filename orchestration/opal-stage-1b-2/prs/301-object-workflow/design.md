# #301: `opal_obj()` and fits on the new engine: design

2026-12-25. Reads with ENGINE-SPEC (R2 to R9, R53, sections 11 and 12) as on
`300-likelihoods` (3db7469e). Rules marked **(P)** are my proposals; the rest is in the
specification. Status: revised after the review
(`design-review.md`, 29 findings, all taken); the question of section 3 is with the user.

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

   Known as #411, and named with its remedy in the NEWS of 0.2.9001; no function of opal sets
   it yet.

## 3. Both engines side by side until the last function is moved (P)

After #301 many functions still read 0.2.0's data and report. If `opal_obj(setup)` changed
its engine at once, `dev` would have no plots, projections or residuals for any
configuration for some weeks, and their tests could not run. Objects of 0.2.0 have to
keep working until #309 anyway, so both kinds of object exist in any case.

* `opal_setup(cfg, engine = c("0.2.0", "event_walk"))`; another value is the error
  `opal_setup_argument`. `setup$engine` holds the choice. With `"event_walk"` the setup has
  `engine_inputs` and no `inputs`; with `"0.2.0"` it is today's object, unchanged. Code decides by
  `setup$engine`, never by an empty `inputs` (`print()`, `opal_obj()`).
* The default stays `"0.2.0"` until #310, #311 and #312 are in; then a pull request of its own
  changes it. #309 removes the argument with the engine.
* A configuration that 0.2.0 cannot run keeps today's message and error under `"0.2.0"`; both now
  name `engine = "event_walk"`. An engine is never changed silently.
* The handlers that hold back messages of the new engine stay for `"0.2.0"` until #309.
* An argument and not a setting. But one configuration then has **two meanings** under the default
  preset (shared priors R57, youngest class R23, steps without catch R18, penalty R29). So `print()`
  and `summary()` of setup and object name the engine, and `opal_compare()` says so when fits differ in it.

Costs: the change of the default is no small pull request (tests, and seven of eight vignettes, read
`$data`), and nobody uses the new engine by accident before it. Therefore, from part B2 on, a
workflow on a `tmp-*` branch of the fork runs the whole suite with the new default against a list of
expected failures, and the case studies (NPO swordfish B7, south Pacific albacore M3) are fitted with
`"event_walk"`.

Texts that change if the user agrees: R3, the row of #301 in ENGINE-SPEC 12, "from #301 on" in 3.3,
R23 and R57, and CONFIG-SPEC 9.4. They are proposals, not decisions.

**The gate.** Every exported function that takes an object, or the runtime of one, works on v7 or stops
with class `opal_engine_unsupported` (fields `fn` and `engine`). The message names the function and
says to use `opal_setup(cfg, engine = "0.2.0")` until it is moved. The refused functions are one table
in the code. A v7 runtime carries a mark that the gate reads.

| Works on v7 | Part |
|---|---|
| `opal_build`, `opal_rtmb`, `opal_update`, `opal_save`, `opal_read`, `opal_clear_cache`, `validate_opal_obj`, `print()`, `summary()` | B1 |
| `opal_fit`, `opal_attach_fit`, `opal_phases`, `opal_phase_records`, `opal_check`, `opal_diagnose`, `opal_report`, `opal_derived` (it only reads what is stored), `get_bounds`, `check_estimability` | B2 |
| `opal_estimates`, `opal_data_weights`, `opal_compare`, `init_from` | B3 |
| `opal_profile`, `plot_opal_profile`, `opal_jitter`, `opal_multistart`, `opal_grid`, `opal_grid_mcmc`, `opal_grid_draws`, `opal_mcmc`, `opal_attach_mcmc` | C |

| Refused | Until |
|---|---|
| `opal_catchability` | #302 |
| `opal_posterior` | #303 |
| `opal_project`, `project_*` | #310 |
| `get_cor_pairs`, `get_par_table`, `opal_par_index`, `plot_*` but the profile's | #311 |
| `opal_osa`, `plot_osa_*`, `opal_msy`, `plot_composition`, `plot_prior_posterior` | #312 |
| `opal_bias_adjust`, `methot_taylor_ramp` | #361, #373 |
| `opal_set_prior_lambda`, `opal_from_fit`, `opal_as_tmbfit`, the old class `opal_fit` | always: for 0.2.0's objects |

Until its part is in, a function of the first table is refused too. #302 to #312 and the user may move rows.

**Inside the package.** The gate does not see internal readers. `x$data`, `fit$data`,
`object$data` or `obj$data` stands on 83 lines in 20 files, and on v7 it is NULL without an error: warnings
vanish, names fall back to the engine's. So (1) those lines read through `.opal_data_of(x)`, which stops
on a v7 object; (2) a test scans the package for direct reads outside 0.2.0's files; (3) the notes of B1
have a table of all readers with what each does on v7. The review lists the first ones (finding 3).

## 4. The v7 object

| Element | Content |
|---|---|
| `model` | `name` `"opal_engine"`, `scientific_version` `"opal_model_contract_v7"`, `signature` |
| `config` | the `opal_config` given to `opal_setup()`: data and tables (R5) |
| `engine_inputs` | the inputs of setup with the constants made from the map, without `parameters`, `map`, `random`, `bounds`, `phases` |
| `parameters`, `map`, `random`, `bounds`, `phases` | as today, at the top; the tape builder puts parameters, map and random set back into the inputs. `bounds` are those of the optimiser; the table with the bounds of fixed and random elements is made from `config` when needed (corrected 2026-12-28) |
| `configuration$setup` | names and plot tables, from the engine's parameter rows and `config` |
| `fit`, `mcmc`, `mcmc_history`, `validation`, `derived`, `provenance`, `build`, `control`, `makeadfun_args` | as today |

* **Contract.** `.opal_is_v7(x)` reads `x$model$scientific_version` and nothing else (section 11).
  Elements are read as `x[["config"]]`: on a v6 object `x$config` is `configuration` by partial matching.
* **Names.** Every name of a parameter comes from the engine's parameter rows, never from the fleet by
  slot matrix of 0.2.0, whose order is another. No silent fall back to engine names on v7.
* **Stored inputs** (P, 2026-12-28, second review of B1): when the signature differs, the inputs are made again from `config` before a runtime is built; if they differ from the stored ones, error `opal_engine_inputs_changed`.
* **Signature** (P): checksum of the text of the engine's functions, found from
  `.opal_engine_objective()` and from the engine functions of all registered forms, with the fields of
  the registry that the engine reads. A form of the user (#384) adds its own function. Written with
  LF on every system; made once per session. A difference is a warning, as today.
* **Identity** (R5), in `x$identity$target`: model, `config`, `engine_inputs`, parameters, map, random set, bounds,
  `makeadfun_args`. Left out of `config` before hashing: the tables `outputs` and `phases`, the
  columns `phase` and `origin` of `parameters`, and `legacy`. What of these reaches the engine is in
  `engine_inputs`. The hash of `outputs` is `x$configuration$outputs_id`, outside `x$identity`, so a
  new table makes no check, draws or cached runtime stale.
* **Cost.** One hash takes 0.008 s on Opakapaka, 0.04 on `io_yft` and 0.27 on `opal_baseline` (0.2.0:
  0.002, 0.009, 0.06) and is made at each validation; the object is 0.6, 5.7 and 32 MB. B1 measures
  a whole fit; above 1 s in total, the hashes of the two large elements are kept for the session.
* **`opal_update()`** (R6): `data`, `parameters`, `map`, `bounds`, and (P) `random`, `priors`, `lambdas` are errors
  of class `opal_update_configured` (field `argument`), which name the verb and "run opal_setup() again".
  `phases`, `control`, `metadata` and `makeadfun_args` stay: phases are how a model is fitted, not the
  model. The object's `phases` is what the fit uses, the table its default. `outputs` comes with #303.
  v6 objects keep today's behaviour.
* **Changes inside opal** of a start or a map (profile, multistart, jitter) use an internal function.
* **`opal_grid()`** (P): a scenario on v7 is an `opal_config`, made with the verbs; the grid sets it up with the
  engine of `x` and takes `control` from `x`. A list of `opal_update()` arguments is refused with
  that advice. Changed tables are the only way to change a model.
* **`init_from(cfg, fit)`** writes a v7 fit by the engine's parameter rows. Test: a configuration given its own
  start values does not change. (Today's code, run on the engine's vector, changes 84 of 90
  selectivity rows of `opal_baseline`, without an error.)
* **Reading.** `opal_read()` rebuilds and compares as today. When the inner optimisation fails during
  `rebuild = TRUE`, the error `opal_read_inner_failed` says so, with TMB's message.

## 5. One place builds a tape

Part A, with no change of results: the three places that build a tape for an `opal_obj` call one function,
`.opal_make_tape(x, parameters, map, random, silent)`. Their one difference stays, as an argument: only
`.opal_obj_make_runtime()` marks fixed deviations for `simulate()`. Then the function gets its branch for v7:
the inputs with the given parameters, map and random set; the constants; `RTMB::MakeADFun()`; the
caller's `makeadfun_args`.

* **R9.** The constants are those stored in `engine_inputs`, used as they are. A phase, a profile and a
  stored profile fit all pin elements in their map, and must keep the constants of the fit; made
  again from their own map they would lose the prior of the pinned element under `prior_mapped_only`.
  Only a function that means to change them makes them again: from #361 on, the estimation mode.
* **R8.** One global setting belongs to the build: (P) the compression of the random-effect Hessian,
  `TMB::config(tmbad.sparse_hessian_compress = , DLL = "RTMB")`, **on for every v7 object with random
  effects** (#411). The Hessian is taped at the first marginal value, not by `MakeADFun()`: the builder
  tapes it (`.opal_runtime_tape_hessian()`) inside the setting, and puts the old value back, also after an
  error. (`matmul` is set and put back at each operation.) Shown first: same objective, gradient,
  SEs and residuals, and the time on small models. Whole fits of Opakapaka had the same optimum and
  SEs (to the 6 digits printed), 93 instead of 110 s (new) and 63 instead of 74 s (0.2.0), single runs.
  It cannot be switched off by TMB's option, whose default is 0; the help says so. `TMB` goes into Imports.
* **Processes of the sampler.** With `laplace = TRUE` the chains' processes tape the Hessian again, under
  their own default: 13.7 s and 2.08 GB instead of 1.9 s and 0.62 GB (Opakapaka). The setting must be made in
  what the process evaluates (part C). If SparseNUTS leaves no way, Laplace sampling is refused on v7 with
  a clear message. The default, sampling the joint density, has no such Hessian.
* **Bounds.** `engine_inputs$bounds` also has rows for fixed and random elements. The optimiser's bounds are
  those of the first element of each map level, in the order of the tape's vector. Random effects have
  infinite bounds in the joint density, as today.

## 6. Values after a fit

The tape reports only `objective_terms`. Everything else comes from one numeric pass,
`.opal_numeric_pass(parameters, inputs)`: the walk with its history, the predictions and the terms. It takes
prepared inputs, because the check of the draws calls it for each draw (0.29 s on `io_yft`; 0.2.0's
model 0.19 s).

`opal_report(x)` gives, on v7, a list with at least: `objective_terms` (weighted, named `recruitment`,
`initial_recruitment`, `prior`, `penalty`, `index`, `length_composition`, `weight_composition`),
`spawning_output` and `spawning_output_unfished` (by step), `numbers` (step, age, partition), `harvest_rate`,
`catch` and `catch_not_taken` (by removal row), `cap` and `largest_harvest_rate` (by removal event, before the
cap). The help says that names can change until #303 and #311. `opal_profile()` and
`opal_data_weights()` read the terms by these names; for v6 today's `lp_*_w`.

`opal_check()` and `opal_diagnose()` keep their check names and tolerances:

| Check | On the new engine |
|---|---|
| `initial_equilibrium` | penalty of the initial removals within `penalty_tolerance` |
| `harvest_penalty` | sum of the removal events' penalties within `penalty_tolerance` |
| `population`, `mortality`, `maturity`, `spawning_potential`, `weight`, `selectivity`, `steepness`, `recruitment`, `spawning_output`, `depletion` | the same quantity, over all versions and partitions in use |
| `harvest` | `largest_harvest_rate` at most 1. Before the cap: after it the check could not fail, and 0.2.0 has no cap |
| `catch_reconstruction` | largest catch not taken over `pmax(1, catch)` within `catch_tolerance` |
| `catch_observations_valid` | TRUE: setup has refused bad catch |

(P) Reason to keep `catch_reconstruction`: a fit must not pass on one engine and fail on the other.

The start diagnosis and the check of the draws read the same pass. `sdreport()` gives the parameters; the four derived
series of 0.2.0 have no SD on the new engine before #303, and `opal_check()` does not need them.

`opal_estimates(fit)` and `opal_data_weights(fit)` read the stored configuration when `cfg` is not given. On
v7 a given `cfg` whose identity (as hashed in section 4) differs is the error `opal_config_mismatch` in both. For v6 as today.

The checks of layout, bounds and objective in the old `opal_fit(data =, obj =, opt =)` become a function
of their own that both paths call; same errors, same classes.

## 7. Messages with `engine = "event_walk"`

| Id | When |
|---|---|
| `setup_partition_biology` (error) | biology differs by partition. Now an internal, unclassed text of `.opal_engine_one_biology()`: gets the id and a text for users |
| `setup_spawning_youngest`, `setup_spawning_youngest_only` | `.opal_engine_spawning_message()`, called by `opal_setup()` |
| `setup_composition_snapshot`, `setup_composition_outside`, `setup_dirichlet_empty` | no longer muffled |
| `setup_share_conflict` (error) | different priors on one label (R57); names the label and the priors. Imported models: once per element, as decided. The restart `opal_every_prior` stays for `"0.2.0"` until #309 |
| `setup_truncate_tails` | only schemes with rule `"truncate_predicted"` (legacy), from the new tables; help and CONFIG-SPEC 5.10 |
| `legacy_creep_order` (message) | `opal_from_legacy()`: an index with creep has rows out of time order; the new engine follows time, 0.2.0 the rows |
| `setup_prior_random` (error) | default preset, a prior on deviations that are random. Legacy preset: the fit stays; only simulation stops |
| `fit_catch_not_taken` (warning) | after a fit, more than 1e-6 of a fleet's catch in a removal event is not taken (R53): fleet, step in calendar terms, percent of the catch; the worst five, then how many more |
| `setup_mortality_length_bins` | just below its limit: enough digits that the mortality given and the one the age class gets differ in the text |
| a weight sample out of use | needs no `length_weight` any more (only the adapter did) |

* No text on a v7 object advises a call that v7 refuses: `.opal_at_bounds_warning()`, the bias warning and the
  advice of `opal_read()` do today. A test reads the messages for refused calls.
* `print(summary(x))` and `opal_compare()` name the forms used (#384).
* Help of `weights()`: the effective sample sizes 315, 81, 37 and 1,454.

## 8. Pull requests

| Part | Content | Needs |
|---|---|---|
| **A** `301-one-tape-builder` | section 5, first step | nothing |
| **B1** `301-object` | `engine =`, object, gate, `.opal_data_of()`, identity, signature, `opal_update()`, save and read, tape, `opal_build()` | A, #300 merged |
| **B2** `301-fits` | numeric pass, check, diagnose, start diagnosis, fits with phases and random effects, compression, message on catch not taken | B1 |
| **B3** `301-names` | names, estimates, data weights, compare, `init_from()` | B2 |
| **C** `301-profiles-mcmc` | profile, jitter, multistart, grid, MCMC; benchmark harness through the new engine, 0.2.0 as reference | B2; beside B3 |
| **D** `301-messages` | the rest of section 7 | B1; beside B2 |

After B2 others can start: #361 with #373, #302, #303, #304, #308.

## 9. Tests

Hand-worked, by an author who reads the specifications, the help and this note, but not `R/engine-*.R` nor the
code of #301 (`tests-brief.md`). In the worker's part:

* The four bundled models, legacy preset: objective, terms, gradient at the start, a perturbed point and
  0.2.0's optimum of the reference fits (#340 A); then a refit from there, except `wcpo_bet` (section 2).
  Matched by name and element.
* Those that waited for fits: rounded against unrounded data for the Dirichlet-multinomial on a real
  model; recovery with 5, 15 and 30% of the fish outside the size range (#380, with the studies of wave 5);
  theta at its bound says so.
* Deliberate errors: constants from the phase's map; bounds by position; the compression not put back
  after an error; a hash without `engine_inputs`; `outputs` in the target hash; one function missing in the
  gate; one selectivity form changed without a new signature. Each must be noticed.

## 10. Against DESIGN 2, 6 and 7

Setup stays plain R and is tested without a tape (invariant 3); legacy results stay (4); v6 fits are never read as
something else (5); one place per fact (parameters, tape builder, table of refused functions). Partitions are in
every check; nothing assumes one removal per step. The object is larger and slower to validate (section 4).

## 11. Rulings on the test author's questions

`spec-tests/README.md`, same numbers.

1. A phase keeps the constants of the fit, priors included, as 0.2.0. The row of #281 in ENGINE-SPEC 12 and
   "phases included" in R9 say otherwise: corrected with B2.
2. Catchability is centred under both presets until #302.
3. Until #361 every deviation is in the recruitment density, fixed and shared ones too, as in 0.2.0.
4. `harvest` reads the rate before the cap (section 6). `catch_observations_valid` is always TRUE; it stays for the
   same names on both engines.
5. `fit_catch_not_taken` is in B2, with two significant digits.
6. Until its part is in, a function of the first table stops with `opal_engine_unsupported`. The gate file
   comes with C; B1 to B3 test the table as it stands.
7. `makeadfun_args` is part of the identity: a change drops the fit, as today. The help says so.
8. For `random` the message names the column `random` of `cfg$parameters`; for `data`, `opal_config()`.
9. The seven functions of the old class that take an object are refused with the gate's class.
10. A start that is not finite because the inner optimisation fails is `opal_read_inner_failed`. A changed
    file is an error without a class of its own, as today.
11. `engine` is matched exactly.
12. The identity depends on the order of rows and on `share` labels: a fit then belongs to a table as written.
    Values do not depend on them.
13. `cfg$legacy` can go unhashed because what the engine uses of it is in `engine_inputs`.
14. See section 7.
15. b in sampling changes with #361, not here.
16. Forms are shown by their names in the registry (`logistic`, `double_normal`).

## 12. Open

* **For the user:** section 3, when the new engine becomes the default. The work is the same either way
  until #312, but for the texts named there.
* Compression for today's engine too (#411): recommended, as a small pull request of its own.
