# #347 notes (worker)

* Fork branch `347-setup-start-messages`, head 5ab39f6, base upstream `dev` b69f483 (#346 merged; rebased, no conflict).
* Design approved by the orchestrator with changes: the within-year selector is `step_in_year =` (not `steps =`); the samples message does not call summing neutral; finite-start `opal_diagnose()` prints nothing new; the width message is setup's only.
* `opal_diagnose()` on a non-finite start stops with the same error as `opal_fit()` (it builds the runtime through the start check); it does not return a result list. Say so if a returned diagnosis is wanted.
* B0 origin: `opal_obj(opal_setup(cfg))` records `x$configuration$setup$b0_origin`; an object built without a configuration omits the origin.
* "Catch above the vulnerable biomass" = first step and fleet with harvest rate > 1 in `hrate_ysfa` (the report has no vulnerable biomass array).
* `.opal_estimates_width_guard()` is kept (called directly by tests) but `opal_estimates()` no longer calls it.
* Existing tests touched: test-opal-setup.R (baseline var_adjust), test-selectivity-units.R, test-random-effect-validation.R and test-runtime-cache.R (mocks take `...`).

## Verification
* New file `tests/testthat/test-setup-start-messages.R`: 36 expectations, failures on `dev` for every block except the finite-start one (which is a no-regression check).
* Full suite after rebase: no failures (R 4.6.2, `NOT_CRAN=true`).
* `R CMD check` (no tests, no vignettes, no manual): 0 errors; 1 warning (tests' unstated-dependency check needs CRAN/Bioconductor, blocked here) and notes (`.renvignore`, `dev`, `head`/`tail` imports in old code, clock), none from this change.
* `opal_setup()` on io_yft, median of 7 runs, alternating runs: dev 2.79-3.00 s, branch 2.78-3.10 s (noise); the new check alone 13 ms.
* `devtools::document()` run; man pages for `priors`, `parameter_values`, `opal_estimates` updated.

## Review fixes (tmp-347-review-fixes, on 5cc4bbed)
* B1 opal_diagnose returns the list with `passes = FALSE`, `start_finite` FALSE and `start` lines. B2 report failing: retried with multinomial compositions; B0 line needs no report (tested on io_yft B0/20 and a DM opakapaka). B3 key includes sex. B4: 5cc4bbed has the roxygen and CONFIG-SPEC text (git show --stat 5cc4bbed). S1 sum over fleets of the per-fleet maximum harvest rate, top fleets named. S2/S4 labels from the calendar (derived by `.opal_plot_meta()`; storing it failed the plots memory gate test). S3 `years`/`step_in_year` refuse a deviation map other than per_step. N1 one problem per fleet and type; N2 argument named; N3 origin wording; N4 guard kept with a comment; N5 `setup_dm_integerization` classed with a catalogue row; N6 doc sentence.
* Full suite run on aaba78e: only failure was the plots-configured memory-gate test, fixed in the next commit and re-run (passes), plus catalogue test; R CMD check 0 errors, same warning/notes as before.

## Gemini fixes (PR 354; fork branch tmp-354-gemini-fixes, from c32965f4)

All in commit 8b3a3c7 (one commit); tests in `tests/testthat/test-setup-start-messages.R` (section "Gemini fixes"); each code-fix test fails on c32965f4 (checked by running the file against the old R/).

| Finding | Fix | Test |
| --- | --- | --- |
| B1 diagnose loses its list under DM; tolerances swallowed | tolerances validated first; the report/runtime of the fallback is also used for the checks; without any report the observed-catch checks, `warnings` and `invalid_catch` are still given | "opal_diagnose() keeps its usual list under the Dirichlet-multinomial (B1)" |
| S1 fallback switches a disabled component | only switches above 1 become 1; no rebuild when none changes (`.opal_start_report()`) | "the multinomial fallback changes only switches above 1 (S1)" |
| S2 zero-weight terms blamed | judged by the weighted `_w` term where it exists; plain names printed | "a term whose weight is 0 is not blamed (S2)" |
| S3 median n over rows outside the calendar | `.opal_setup_composition_steps()` shared by the samples check and the message | "setup_composition_n looks at the rows the model uses (S3)" |
| S4 integerisation message for unused fleets; test skipped on CRAN | message reports fleets fitted in the component (internal option set by the adapter, direct prep calls unchanged); `skip_on_cran()` dropped | "the integerisation message leaves out fleets that are not fitted (S4)" |
| S5 infinite B0 hidden; gradient not named | B0 line also for Inf/NaN (no origin); a line names the elements of a non-finite gradient when the objective is finite (start check passes value and gradient) | "an infinite B0 start is named, and a non-finite gradient too (S5)" |
| S6 #352 note missing in help | `weights()` / `opal_config_likelihood` / `prep_lf_data`, `prep_wf_data` (observed side was already right; the predicted-side note added) | "the add_to_comp note is in the user-facing help (S6)" |
| S7 sexes pooled in the example; wording | example limited to the first sex with several; "step 12" vs "N steps: ..."; "one sample"; spec row | "samples of one sex are the example, ... (S7)" |
| N1 | 0.2.0 multi-season label "year y, season s of n"; rates to 3 digits | "a step without a calendar ..." |
| N2 | "(only 2001)", "(only 1: dt = 1 has one step per year)" | "a one-year model's range errors ..." |
| N3 | origin "user" wording names `init_from()` | "a non-finite start names ..." |
| N4 | one `years =` example each in `parameter_values()` and `priors()`; pointer in `opal_config_parameters` | (docs) |
| Spec decision 2026-12-20 | CONFIG-SPEC 5.9 and the `deviations` row: indexed by the spawning step | (docs) |
| Design questions 1, 2 | not here: OPEN-ITEMS, stage 1b (#361) | |

Not reproduced / changed differently: none not reproduced. S6's remark that `lf_addtocomp` is added to observed proportions only for Dirichlet is not what the code does (`R/composition-schemes.R` adds it to every observed row), so the observed-side text stays and the predicted-side note is added.

Fix check (review-round2.md bb96e56): G1 the integerisation-report option leaked after a setup recomputing both composition types; it is now set for one `prep_*_data()` call by `.opal_prepare_reporting()` and restored by its own `on.exit` (exported signatures unchanged; test "no option is left ... (G1)"). G2 test of `opal_diagnose()` with no report at all (mocked `.opal_start_report`) and its tolerance error. Spec 5.9 states the spawning-step rule once. Commit df3bee1; full suite without failures.

## Prepared on top of PR 353 (fork branch tmp-354-after-353, head 2466ffa5)

The nine commits of `b69f483b..df3bee12` rebased onto `337-followup` 05256d34, plus one commit retitling #353's N3 test. PR branch not moved.

Differences between `05256d34..2466ffa5` and the reviewed `b69f483b..df3bee12` (compared by their added and removed lines):
* `dev/CONFIG-SPEC.md` "Fit outputs": #353's text, its width-guard bullet (now removed, three lines rather than one) replaced by #347's "width message is `opal_setup()`'s only" bullet (re-wrapped over two lines).
* `tests/testthat/test-selectivity-units.R`: #353's N3 test retitled ("... and the width guard works from the record").
* `R/opal-object.R`: both kept (`.opal_plot_tables(data$config, data$sel_versions)`, then the B0 origin lines); no difference in added or removed lines.

Full suite in four parallel parts (all 92 test files): 13829 expectations passed, 0 failed, 0 errors, 21 skipped. R CMD check not re-run.

## Memory gate (PR 354 CI: opaka_setup +10.6%)

Commit on top of 2466ffa5 (fork branch tmp-354-after-353 only): `.opal_setup_composition_steps()` returns one row per sample with the needed columns. `profmem` bytes, installed package: opaka_setup 16,034,144 -> 14,885,656 (dev b69f483b: 14,894,600); io_yft_setup 1,682,049,920 -> 1,658,652,808. Baseline, limit and gating tests untouched. Full suite (4 parts, 92 files): 13829 passed, 0 failed, 0 errors, 21 skipped.
