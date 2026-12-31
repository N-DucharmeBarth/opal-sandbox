# #301, last part: notes

Base `tmp-301-mcmc` ea1e15b6. Two pull requests: `tmp-301-benchmarks`, `tmp-301-import` (fork).

## Benchmarks: choices

* `<model>_walk_<operation>` is `<model>_<operation>` on the new engine, from the same inputs through
  `opal_from_legacy()`, reached as users do (`opal_rtmb(fresh = TRUE)`, `opal_report()`).
* 17 new cases, 43 in all. `opaka_random_walk_*`: 119 random recruitment deviations (comment on #306).
* `obj$fn(obj$par)` before the measured calls, as an optimiser asks for it: without a first value the random
  effects start from the beginning at every call, and a gradient takes about 0.8 s instead of 0.3 s.
* A BASE without the engine (its `opal_setup()` has no argument `engine`, read from the installed code) skips
  the cases.
* No `sdreport`, trajectory or full IO yellowfin fit on the new engine.

## Found

* **The compression of the Hessian (#411) makes gradients slower.** Opakapaka with random deviations, one machine,
  four processes, two at a time; both engines alike:

| | build, s | 20 gradients, s | 20 values, s | peak memory, MB |
|---|---|---|---|---|
| new, with (as opal sets it) | 3.5 | 10.0 | 3.9 | 608 |
| new, without | 12.7 | 5.9 | 3.3 | 2,051 |
| 0.2.0, with | 3.2 | 9.8 | 3.4 | 511 |
| 0.2.0, without (as today) | 12.2 | 5.9 | 3.2 | 1,887 |

  It is needed for memory (IO yellowfin stopped at 15 GB without it). For the user's decision on #411.

## Hosted runs of the benchmarks

* [53008333713](https://github.com/N-DucharmeBarth/opal/actions/runs/53008333713): six runs on equal code, each case passed
  in all six, also the builds; one run with a slow-down in the new engine; memory and instruction baselines.
* Time: the four new cases take 4.1 to 7.0 min of the measuring step (old six: 9.8 to 14.3), that is 27 to 29% of
  the whole job on the three machines where it was worked out.
* `io_yft_walk_makeadfun` passes, but with intervals from 0.88 to 1.10, and takes 2.9 to 4.9 min: not on pull requests.
* `opaka_setup` allocates 1.095 times its baseline (limit 1.10) on this base, before my changes: the next change of
  set-up can fail the memory job. A look at it, or new baseline rows, are due.

## Open lines that name #301

| Line of OPEN-ITEMS | Result |
|---|---|
| `random = character()` | done here: `.opal_make_tape()` gives RTMB NULL. No argument `purpose`: one flag is left (`fixed_deviations`) and it is explained |
| `.opal_adapter_dirichlet_zero()`, handler, restarts, `.opal_adapter_limits()` (two lines and HANDOVER 6) | stay until #309 (ruled 2026-12-31): they act only with `engine = "0.2.0"`, whose models would else stop. On the new engine `setup_dirichlet_zero`, `setup_share_conflict`, `setup_composition_*` and `setup_dirichlet_empty` are given |
| Engine records sort with "radix" | done here for the last place (`tapply()` in the message on empty bins) |
| R58 message | done here: `setup_weight_of_selected` |
| Trial on stored fits | done here: `stored-fits-trial.R`, below |
| HANDOVER 6: youngest class | done here: was written and never called. With it the check that some class spawns |
| HANDOVER 6: catch not taken, bounds of the optimiser, one biology | done before (B2, B1, curves by partition) |
| HANDOVER 6: truncated tails | done before for the message (legacy only); help done here |
| HANDOVER 6: creep out of order | done here: `legacy_creep_order` |
| HANDOVER 6: prior on random deviations | done here: `setup_prior_random` |
| HANDOVER 6: numbers in the help of `weights()` | done here, calculated again: 315, 81, 37, 1,454 |
| HANDOVER 6: digits of the mortality warning | done here |
| HANDOVER 6: tests that waited for fits | rounding, theta at its bound: done before. Recovery with 5, 15, 30% outside the range (#380): studies of wave 5 |
| HANDOVER, head: order of parameters, benchmark harness | done (B3; here) |
| Weight samples out of use need no `length_weight` | done here |
| Catch of -1 | done here: `legacy_catch_negative` |
| Forms in `summary()` | done here for the new engine; `opal_compare()` had them |
| Gate labels | done here |
| Memory option | done before on the new engine; 0.2.0's: project lead (#411) |
| `opal_multistart()` without outputs, `length_grid_tails` in `opal_compare()`, inputs checked in `opal_check("mcmc")` | done before |
| Prior on `sigma_r` lost in a profile point (Gemini on #377, 11) | with the port of `opal_tune_sigma_r()` (#361): it refuses new-engine objects until then |
| `opal_bias_adjust()` named by a message although it refuses such objects | with #361 |
| Test-time rows | need the artifacts of upstream's runs, which this session cannot read: `add-test-time.sh` |
| Article line 221, default engine | #306, with the default engine |
| `start` of 0, fixed selectivity at age, seasons in the import | #308 |
| Guide to the converter | no text on the Dirichlet-multinomial found in the sandbox's `shared/` and vignettes. If it is elsewhere, this is right (R54): "Under the default preset the constant is added to the predicted proportions only; Stock Synthesis adds it to the observed ones as well." The help of `weights()` now says it |

## Trial on stored fits

Stored 0.2.0 fits of the case studies and of opal, imported and evaluated on the new engine at their optimum. The nine
different fits that import give the stored objective to 6e-15 (relative). Those that do not import have fixed
selectivity at age (`sel_fa_external`), four seasons, or a selectivity `start` of 0 (all #308).
