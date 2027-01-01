# #301, last part: notes

Base `tmp-301-mcmc` ea1e15b6. Two pull requests: `tmp-301-benchmarks`, `tmp-301-import` (fork).

## Benchmarks: choices

* `<model>_walk_<operation>` is `<model>_<operation>` on the new engine, from the same inputs through
  `opal_from_legacy()`, reached as users do (`opal_rtmb(fresh = TRUE)`, `opal_report()`).
* 17 new cases, 43 in all. `opaka_random_walk_*`: 75 random recruitment deviations (comment on #306).
* `obj$fn(obj$par)` before the measured calls, as an optimiser asks for it: without a first value the random
  effects start from the beginning at every call, and a gradient takes about 0.8 s instead of 0.3 s.
* A BASE without the engine (its `opal_setup()` has no argument `engine`, read from the installed code) skips
  the cases.
* No `sdreport`, trajectory or full IO yellowfin fit on the new engine.

## What the case with random deviations is good for

Its time is that of the Hessian of the random effects. Work added to the objective alone does not move it (1.000
times, noticed by the size of the tape); the same work on the deviations does (1.21 times, noticed by time, tape
size and memory; [53015814074](https://github.com/N-DucharmeBarth/opal/actions/runs/53015814074)).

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

**Quiet hosted machines** ([53010505757](https://github.com/N-DucharmeBarth/opal/actions/runs/53010505757)), Opakapaka, two
machines, all four on each, one after the other:

| | gradient, s | whole `opal_fit()`, s | peak in the fit, MB |
|---|---|---|---|
| new, with | 0.298 / 0.868 | 87 / 269 | 764 |
| 0.2.0, with | 0.252 / 0.677 | 60 / 161 | 753 |
| new, without | 0.143 / 0.323 | 93 / 175 | 4,359 |
| 0.2.0, without | 0.135 / 0.290 | 78 / 130 | 4,177 |

* At one setting the new engine is slower: its gradient tape is 16% larger. New kinds of operation: 3,225 `max()` and
  their derivatives, for the largest harvest rate at age that the cap reads. Not yet timed without the cap.
* Same optimum to 1e-8. The last pass of the new engine ends with "false convergence (8)", 0.2.0's with "relative
  convergence". The objective near the optimum scatters by 9e-12 and 2e-12: rounding is a likely reason, not shown.

**IO yellowfin**, 256 random and 54 fixed parameters (same run), 80 minutes at most for each of the four:

| with compression | first machine (Xeon 8573C) | second (EPYC 9V45) |
|---|---|---|
| gradient, new / 0.2.0, s | 12.1 / 15.4 | 8.2 / 10.6 |
| value, new / 0.2.0, s | 3.6 / 4.8 | 2.6 / 3.5 |
| build, new / 0.2.0, s | 66 / 97 | 43 / 67 |
| peak of the build, new / 0.2.0, MB | 1,397 / 1,548 | 1,396 / 1,469 |
| `opal_fit()`, new | stopped at 80 min | 66 min, 2,656 MB, objective 14,428.239, converged |
| `opal_fit()`, 0.2.0 | stopped at 80 min | stopped at 80 min |

* Without compression: both machines (15 GB) went down 2 to 3 minutes into the build of the new engine, before any result. The
  rule below gives 56 GB. So 0.2.0 without it was not tried there.
* Here the new engine is the faster one, by a fifth to a quarter for each gradient. On Opakapaka it is the slower one.

**Memory against size** ([53016022171](https://github.com/N-DucharmeBarth/opal/actions/runs/53016022171)), new engine, peak MB of the
build without / with compression, and how many times as long a gradient takes with it:

| random | 5 | 10 | 20 | 40 | 75 | 256 |
|---|---|---|---|---|---|---|
| Opakapaka (74,000 operations) | 668 / 616, 1.9 | 780 / 616, 2.2 | 959 / 616, 2.4 | 1,334 / 616, 2.6 | 2,035 / 617, 2.8 | |
| IO yellowfin (871,000) | 1,860 / 1,387, 1.5 | 2,891 / 1,416, 1.6 | 4,880 / 1,424, 2.0 | 8,852 / 1,414, 2.1 | fails at 14.5 GB / 1,408 | fails / 1,410 |

* With compression the memory does not depend on the number of random effects. Without it, it grows by about 250 bytes
  for each operation of the objective's tape and random effect (239 and 282 from the slopes of the two models).
  Both numbers are known before the Hessian is taped, so "compress above 1 GB, say" could be a rule. A fit holds
  about twice the memory of a build (4.4 against 2.0 GB on Opakapaka).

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

Stored 0.2.0 fits of the case studies and of opal, imported and evaluated on the new engine at their optimum. The ten
fits that import (five of IO yellowfin, one of EPO bigeye, four of North Pacific swordfish) give the stored objective
to 5e-15 (relative). Not imported: fixed selectivity at age (`sel_fa_external`), four seasons, a selectivity `start` of
0 (all #308). `opaka_quickstart_fit.rds` was not tried properly: my script does not read its layout. No albacore fit
that imports was found among the stored ones.

## Checks

On both branches merged (301-benchmarks 31a78391 and 301-import 8db54c7c, base 8f3582cd; the benchmarks branch has had one
change of CONTRIBUTING since):

* Whole suite, `NOT_CRAN=true`, one process per file: 217 files, 55,212 checks, 0 failures, 42 skipped.
* Extended tests of `test-engine-objective.R` and `test-spec-300-likelihoods.R`: 1,571 checks, 0 failures. The other
  extended files were not run.
* `R CMD check` without vignettes and tests: no error or warning, 2 notes (hidden files of the checkout; `head()` and
  `tail()` without an import, an open line).
* 32 mistakes on purpose (12 benchmarks, 20 import), before the last merge of the base: 31 noticed at once. A fit without
  the bounds of its object was not; it has a test now.
* Times of new test files: `test-messages-v7.R` 7 s, `test-benchmark-walk.R` 12 to 15 s.

## After the review (`review.md`, `triage.md` of the orchestrator)

| Finding | Done |
|---|---|
| 1 prior on random effects | only `recruitment_deviation` and `initial_deviation` whose own density has a weight; ENGINE-SPEC section 6, CONFIG-SPEC; tests: catchability as a random effect, and the density as a prior equals the usual model |
| 2 row of `opaka_setup` | renewed from a hosted run on `301-benchmarks`; table in the pull request text |
| 3 creep | sort by `ts` and `month`; test in one step of IO yellowfin |
| 4 nine mistakes | a test each |
| 5, 6 weight at age | names fleets, longer or shorter; only from 1% difference in mean length on, in classes that the fleet takes *(proposed)* |
| 7 to 11 | done; the youngest class reads "over 99%"; the limit of the error stays 1e-12 |
| Design 2 creep given after the import | said at set-up, for an import with unchanged index rows. A configuration that was never imported needs no message for rows in other steps: the adapter sorts those by step. Rows of one step and several months, out of order, still differ there without a message |
| Cuts | `opaka_walk_fn` off pull requests; no unused argument; forms from the table of versions |

Checks after the review, heads `301-benchmarks` d60d0906 and `301-import` d806760d on f45de1b1 with dev 0e9e676f:

* Whole suite on both merged (8fe429bf): 217 files, 55,268 checks, 0 failures, 42 skipped. Since then one test and the row of
  `opaka_setup` were added; their files were run again on the heads.
* Extended tests of the two likelihood files: 1,571 checks, 0 failures. `R CMD check` without vignettes and tests: 0 errors,
  0 warnings, the same 2 notes.
* 21 new mistakes on purpose (4 benchmarks, 17 import): 20 noticed at once, the last one after a test was added.
* Hosted, equal code with the three cases: passes ([53028550196](https://github.com/N-DucharmeBarth/opal/actions/runs/53028550196)).
* Hosted memory job on both merged, against the new rows: passes ([53031797249](https://github.com/N-DucharmeBarth/opal/actions/runs/53031797249)).
  `opaka_setup` allocates 1.6% more with the import branch. Against the old row that is 1.11, over the limit of 1.10: the benchmarks
  pull request has to be merged first.

**Second check of the reviewer** (A to C): a curve that is 0 on all bins is skipped, with a test; the message names no side any more (text,
CONFIG-SPEC, draft, NEWS); tests for initial deviations, their weight, and creep at set-up. Seven more mistakes on purpose, all noticed.

## Import after Gemini (67ff9d03 -> 9ee34a05, with 0d78cec3 merged)

* 1: text only (ENGINE-SPEC section 6, draft); the repair is in #361. 2 to 10 and question 1 (new engine) done as ruled, a test each.
* **3, case 5 changes results on the 0.2.0 engine**, for an index with creep that has several values in one step out of order of time and is no unchanged
  import. `test-engine-records.R` had the old order as its expectation, with the remark "not changed before #301": updated, and as strict.
  An import keeps the order of its source, now also where a step has several values (case 4): there its rows were sorted before, unlike the source.
  The data given to the 0.2.0 engine are identical before and after for the four bundled models, also with rows reversed or one row left out.
* 5: the check makes the curves once more at set-up on the 0.2.0 engine; the memory job was not run again for it.
* **Checks:** whole suite on a322c96c 216 files, 55,291 checks, 1 failure: that expectation. After its update the file passes (15,351 checks), and nothing else
  changed since. `R CMD check` 0 errors, 0 warnings, 2 known notes. 14 mistakes on purpose, all noticed. Extended tests not run.
