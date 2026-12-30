# Plan check of stage 1b: report

Read at: opal `dev` c8b95748, sandbox 435e363c, live issues 2026-12-30 (GET only). Nothing was written anywhere. "Run" means a small trial on my machine (described in part 5); "file" means file and line in `dev`.

## 1. Summary

1. The 33 issues fit the design and the engine. I found no issue that breaks an invariant of DESIGN 6, and no true cycle in README or dates.tsv. Nothing blocks step 1.
2. The most serious gap is work that has no issue: the pull request that makes the new engine the default. Several issues have acceptance points that only it can meet, and the list keeps growing. This does not need the parked date, only a list.
3. #311 plans `get_recruitment()` and `get_selectivity()`; both names are exported today with other arguments and the 0.2.0 engine needs them until #309.
4. The engine already does more than the issues say: the deviation map is walked, uncentred catchability is computed, Hessian compression is set. #361, #302 and #411 are smaller than written, and #352, #364, #412, #403 are done on the new engine.
5. #361 is larger elsewhere: the gate gives it the port of `opal_bias_adjust()`, `methot_taylor_ramp()` and `opal_tune_sigma_r()`, which neither #361 nor #373 names. On a stored-config object this port is most of #373.
6. The rename `rdev_y` to `rdev_est` reaches public arguments (`opal_phases(x, rdev_y = )`, `random = "rdev_y"`) and part C's MCMC records.
7. #314 and #362 rely on fast standard errors and a data-curvature diagnostic "of #340 Part A". Neither exists in `R/`, and no issue builds them.
8. Saved-format changes are spread over #302, #304, #308, #360, #361, #303 and the open scale question of #351. They should be one list, done before the flip.
9. #360 still waits for a decision and three issues of step 3 need the answer.
10. No issue says what happens to about 25 exported functions of the 0.2.0 engine, the bundled data, or 76 test files that read `$data`.

## 2. Findings

### Should change before the issue starts (none blocks step 1)

**F1. The default-flip pull request has no issue. Issues: #302, #304, #309, #306, #310–#312.** Fact, plus one choice.
- #304's default (`"accumulate"`) was ruled on 2026-12-30 to apply "from the day the new engine is the default", because 0.2.0 cannot run it. #302 has the same problem and no ruling: its default `"uncentred"` and the `config_format` 2 to 3 migration cannot take effect while `opal_setup()` defaults to 0.2.0. Today neither setting exists (run: `setting(cfg, "catchability_unit", …)` and `"length_grid_tails"` give "is not a setting"); `.opal_config_format <- 2L` (R/opal-config.R:95).
- The acceptance points "regenerate the vignette caches" of #302 and #304 cannot be met at their merge.
- Size of the flip (file counts): 189 test files; 76 read `$data` of an object, 39 use the call form `opal_obj(data, …)`, 33 call `opal_model`/`do_dynamics`/`get_*_like` directly, 9 mention `event_walk`. 18 files build `MakeADFun(cmb(opal_model…`.
- Proposal: one issue (or a checklist in #309) "new engine becomes the default", with: defaults of #302/#304, format step, vignette caches, the tests that move, the benchmark harness. Give #302 the same ruling as #304. Choice for the lead: only the wording of #302's acceptance; the date stays parked.

**F2. Name clash: `get_recruitment()` and `get_selectivity()`. Issues: #311 (R44), #309, #310.** Fact; the way out is a choice.
- Exported today: `get_recruitment(sbio, rdev, B0, alpha, beta, sigma_r, bias_adj)` (R/recruitment.R:70) and `get_selectivity(data, par_sel, pla, len_mid, age_a)` (R/selectivity.R:341) (run: `formals()`). Used by R/dynamics.R, R/model.R, R/engine-curves.R, five test files and three vignettes.
- #311 and ENGINE-SPEC R44 give the same names to tables of a fit (`get_recruitment(x, by, source)`). #311 is dated before #309, so both must live together for weeks. No document mentions it.
- Proposal: in #311, rename the two process functions to internal names first (the new engine calls them internally anyway), or dispatch on the class of the first argument. Either is a visible API change of 0.2.0 before #309.

**F3. #361: scope in the issue and scope in the code differ. Issues: #361, #373, #377, #363.** Fact; one choice.
- Already there: `.opal_recruitment_multiplier()` computes `rdev = r0 + M z` (R/engine-walk.R:140–149); setup writes the identity map (R/engine-records.R:736). Run: I gave a 5-step model a hand-edited map with 3 shared values. The walk gives the same spawning output as 5 values with the same deviations by step, and the density counts 3 elements (objective differs by −0.997 = the quadratic part plus two normalising constants). So "a shared deviation counts once" already holds in the objective. Left for #361: setup of the map from the config, b by estimation mode, `simulate()` (stops on shared values, R/engine-objective.R ~120–140; #363's comment waits for this), the refusal in `.opal_engine_not_run`, the rename.
- Not in the issue: the gate gives `opal_bias_adjust`, `methot_taylor_ramp`, `opal_tune_sigma_r` to "#361, #373" (R/opal-gate.R:66; run: `opal_bias_adjust()` on a v7 object is refused by the gate). On v7 they cannot write into the object (R6: the config is stored and `opal_update` refuses these parts); they must write bias-adjustment and sigma_r rows into `x$config` and return a new object. That is what #373 asks for. So on v7, #373 is nearly done by the port, and only v6 objects keep #373's problem.
- #377 is being built now on 0.2.0 (step 1). Its points "a shared deviation counts once" and "`init_from()` with #373" cannot be met at its merge, and it gets a second port in #361.
- Proposal: add the port of the three functions to #361's scope, state in #373 that its v7 half is that port, and move #377's two points to #361. Choice: whether #373 for v6 objects is still wanted at all, given #309 removes v6.

**F4. Rename `rdev_y` → `rdev_est` touches the public surface. Issues: #361, #301 B3 and C, #281.** Choice for the lead.
- Run: `opal_phases(x, rdev_y = 2)` is accepted and `opal_phases(x, recruitment_deviation = 2)` gives "Unknown parameters". `random = "rdev_y"` is the form in tests (test-spec-301-phases-profile.R:64). Names are hard-coded in R/engine-objective.R:175–178 and R/engine-walk.R:126,145, and R/bias-adjustment.R:732.
- B3 names estimates from config keys, but phases, profiles and jitter still take engine names. Part C stores MCMC draws under engine names about a week before #361. v7 objects stored before #361 are refused after it (`engine_inputs_changed`; there is no v7→v7 migration).
- Proposal: either keep `rdev_y` (the map makes the name inexact but nothing breaks), or let `opal_phases()`/`random =`/profiles accept config names in B3 or C before #361 renames. Decide before part C starts.

**F5. R9 and the #281 row of ENGINE-SPEC 12 disagree. Issues: #281, #361, #310, #301 C.** Fact; needs one sentence in the spec.
- R9: a phase changes no constants, including the bias adjustment. The #281 row: the penalised first phase uses the ramp, the Laplace last phase b = 1. Both cannot hold unless b is a function of (map, random set, mode) at tape time.
- `.opal_engine_inputs_at()` (R/opal-object-v7.R:277) passes parameters, map and random at tape time; `bias_adjustment` sits in the stored `settlement` table (R/engine-records.R:731). Today a model with random deviations before the last phase only gets a stage message naming #281 (R/opal-setup-stage.R:217–231).
- Proposal: #361 builds "b for this tape" as one function of the random set, used by phases, MCMC, profiles and projections. #281 then only calls it. #281 is dated with step 3, after #361: the order is right, the hand-over is not written.

**F6. Fast standard errors and the identifiability diagnostic have no issue. Issues: #314, #362, #340.** Fact.
- #314 (line 40): "marginal Hessian from the Schur complement … (#340 Part A, fast standard errors)". #362 (line 14): "the diagnostic of #340 Part A reports the data curvature of each deviation". #340 Part A was a study. `grep -i "schur|curvature" R/` finds nothing of either.
- Proposal: one small issue "Schur-complement Hessian and per-deviation data curvature", before #362 and #314 (it can sit with #303, which stores the Hessian). Otherwise both issues grow by it unplanned.

**F7. #303: where the outputs live, and one Hessian for all. Issues: #303, #310, #311, #397, #398, #314.** Fact, and two choices.
- The tape reports only `objective_terms` (R/engine-objective.R:209). Numbers and recruits are kept only with `keep_history` (numeric pass). `not_run` contains "outputs other than the default" and is inside the hashed `engine_inputs`. So ADREPORT rows for `numbers`/`recruitment` need the walk to keep records on the tape, and to keep R5 (outputs outside the identity, `outputs_id` hashed apart) the output spec must come in at tape time, like parameters and map, not be stored in `engine_inputs`.
- The issue text says "a function (name to be settled, e.g. `opal_report_outputs(fit, …)`)"; R6 says `opal_update(x, outputs = )`. Run: `opal_update(x, outputs = …)` is "unused argument" today. One of the two texts should go.
- #310's draws, #397's validity check, #398's standard errors, `get_cor_pairs` and #314 all need the fixed-effect covariance. Proposal: #303 stores it once, with its validity flag (#388's rule), and the others read it.
- #398's report wants current fishing mortality with a standard error; #303 keeps `fishing_mortality_*` outputs rejected (stage 3). Choice: drop F from the report in 1b, or give it without a standard error.
- README lists only #301 before #311; #311's plots with intervals need #303. Both are in the right step order (2 then 3), so only the note is missing. #303's cost figures were measured on 0.2.0.

**F8. Saved-format changes are scattered. Issues: #302, #304, #308, #360, #361, #303, #351.** Fact; the bundling is a choice.
- What changes a stored config or object: #304 new setting; #302 `catchability_unit` and format 3 with migration; #308 a `biology_timing` value for "start of step" (today `"auto"`, `"exact"`, `"interpolated"`, R/opal-config.R:67; ENGINE-SPEC 13.2 says to settle it before #308; no issue owns it); #360 `min_age`; #361 parameter names and the meaning of per-year deviation rows; #303 stored Hessian and outputs; #351's MCMC test may change the scale of z and `cap_eps`, which is in the hashed inputs.
- R49 allows one contract change before #309. Every one of these, merged separately, makes earlier v7 objects fail with `engine_inputs_changed`. That is harmless while v7 is opt-in, and not after the flip. #351's test (step 3, to 3 Feb) and #363 (to 10 Feb) end after #312, the earliest point the flip could happen.
- Proposal: one list in the plan with a single `config_format` 3 step carrying all config changes, and the rule "the flip waits for this list". Build z's scale in #361 as one switch so that #351's test can change it without another format step.

**F9. #360 needs its answer by about 18 January. Issues: #360, #311, #398, #308, B3.** Choice for the lead (already pending).
- `min_age` exists as a setting, default `dt` (R/opal-config.R:71, :298). Run: `setting(cfg, "min_age", 0)` is refused ("fixed once it is set … min_age follows dt"). The engine reads `first_age = min_age/dt` (R/engine-inputs.R:111) and notes that growth ages count from 1 (#360).
- The issue's own order ("before #298 builds age-indexed inputs") is already missed: #298 is merged.
- It decides the age labels of B3's estimate names and #398's table, the age grouping of #311 (R44: "plus 1 when min_age is above 0"), and #308's swordfish acceptance. If the answer is yes it belongs before #311 and #308; if no, the setting should be removed from the writable list so it is not half there.

**F10. Hidden loop between #361 and the MCMC test of #351. Issues: #351, #361, #340 B, #301 C.** Fact about order.
- The test needs #361 (map) and part C (MCMC on v7). Its result may change what #361 built (scale of z; ENGINE-SPEC 13.2) and the cap's sharpness. #340 B starts 3 Feb, the day the test ends.
- Proposal: the switch of F8, and the rule that #340 B does not start its reference runs before #351's test is closed.

**F11. #302: where the start of q comes from. Issues: #302, #312, #377.** Choice.
- The engine already handles both units (R/engine-objective.R:52–58; `options$catchability_unit` fixed to `"centred"`, R/engine-inputs.R:134). So #302 is setup, migration, start rule and `opal_catchability()`.
- The start of an uncentred q and the centre of its default prior depend on B0's start and on selectivity. If computed in `opal_config()`, later edits of B0 or `init_from()` leave a stale start; if computed in `opal_setup()`, the stored config does not show it. The issue does not say which. `opal_catchability` is "#302" in the gate and also in #312's title: one owner, please.

### Small

- S1. Gate and plan disagree: `get_cor_pairs = "#311"` in the gate, #397/R46 put it with #310. `plot_composition`, `plot_prior_posterior`, `plot_osa_*` are "#312" in the gate, while #311's acceptance says every exported plot and #389 (arguments of `plot_composition`) is scheduled with #311.
- S2. Done on the new engine, close with a test at the flip, not by #309's work: #352, #364, #412 (README says #309 closes them), #403, and #411 (`tmbad.sparse_hessian_compress` is set for v7 builds, R/opal-object-v7.R:360; left: MCMC workers in part C, and today's engine by the lead's decision). #415 belongs to #312 as listed.
- S3. #308: `opal_report()$removals` has step, year, step_in_year, fleet, in_weight and no fraction (R/opal-values-v7.R). With seasons as pulses at dt = 1 (R42), several pulses of a fleet in one step are not told apart, also in R53's message. The 0.2.0 seasons (R/dynamics.R:246–321) map to R42 as planned.
- S4. Texts name functions that do not exist: `opal_sensitivity()`, `opal_residuals()` (#301, #312); `plot_projections()` (#310/#311, new). `opal_tune_sigma_r` does not exist yet (#377).
- S5. `opal_as_tmbfit` is "never" in the gate; the capability leaves with #309 without an issue saying so.
- S6. Stale dependency lines: #301 "after #281" (the plan has it the other way), #306 depends on #305 (outside the milestone), #360 "before #298", #363 describes `fit$data` through `opal_update()`. #340, #373, #377, #380 and later issues carry no stage label.
- S7. `vignettes/seasonal-cpue-impact.qmd` is about contracts v4/v5 and the old call form: rewrite or retire in #306/#309.
- S8. #427 and #378 (outside) touch the same setup code in step 1; #378 "without changing behaviour" should wait for #427 or go first, not in parallel.

### What changed since the engine design check (2026-12-28)

Its items 1–3 are done (curves by partition, PR 431; guard in `.opal_engine_check`; partition columns R61). Item 4 (names before B3) is handled by B3's brief with names from config keys, and F4 above is what remains of it. B1 and B2 are merged (PR 432), so the gate table is now the real list of what is left, and S1 comes from reading it against the issues.

## 3. One row per issue

| # | Verdict | Where it attaches | Really needs first |
|---|---|---|---|
| 281 | fits; hand-over missing (F5) | tape builder per phase, opal-setup-stage.R:217 | #361's "b for this tape" |
| 301 | partly done (A, B1, B2) | B3 names, C profiles/MCMC, D messages/import | decision F4 before C |
| 302 | changes needed (F1, F11) | setup, migration, start; engine part done | ruling on default; start rule |
| 303 | changes needed (F7) | walk records on tape; tape-time spec; `opal_update` | nothing; early in step 2 |
| 304 | fits (default ruled) | new setting, engine-records schemes | flip list (F1) |
| 306 | fits; stale depends | docs, DESIGN | #309; drop #305 |
| 308 | changes needed (F8, S3) | `opal_from_legacy`, R42 | `biology_timing` value; #360 answer; #304 |
| 309 | changes needed (F1, part 4) | removal, v6 rebuild R48 | fate list of exports, data, tests |
| 310 | fits | new code on walk; R46 | #303 covariance; #361 (b, map) |
| 311 | changes needed (F2) | opal-values-v7.R, plots | name decision; #303; #360 answer |
| 312 | fits; owners (S1, F11) | MSY, OSA, validation ports | #303; #363 full build for OSA |
| 314 | changes needed (F6) | `opal_fit` Newton | Schur Hessian issue; #281 |
| 340 | fits; order (F10) | study | #351 test closed |
| 351 | fits; scale open (F8, F10) | MCMC test on v7 | #361, part C |
| 352 | done on new engine | — | test at flip |
| 360 | decision pending (F9) | opal-config.R:71, engine-inputs.R:111, growth ages | answer by ~18 Jan |
| 361 | changes needed (F3, F4, F5) | setup map, density, b, simulate, port of 3 functions | F4 decision; #377 merged |
| 362 | changes needed (F6) | diagnostic plus map rows | #361; curvature diagnostic |
| 363 | fits | full-likelihood build, `opal_simulate`, config on new data | #361 (shared draws); #303 not needed |
| 364 | done on new engine | — | test at flip |
| 373 | mostly absorbed by #361 on v7 (F3) | config writer | decide v6 half |
| 377 | fits on 0.2.0; two points move (F3) | R/bias-adjustment.R | nothing; second port in #361 |
| 380 | fits (study) | composition tails | #304 |
| 389 | fits | `plot_composition`; gate says #312 (S1) | #311 |
| 390 | fits | selectivity messages | with #312 or part D |
| 397 | fits | validity of covariance | #303 (F7), #310 |
| 398 | changes needed, small (F7) | parameter table, report | #303; B3 names; #360 answer |
| 403 | done on new engine | — | test with #363 |
| 410 | fits | MCMC lambda warning | part C on v7 |
| 411 | done for v7 builds | opal-object-v7.R:360 | part C workers; lead's call for 0.2.0 |
| 412 | done on new engine | — | test at flip |
| 415 | fits | OSA | #312 |
| 427 | fits | `opal_setup` checks | not in parallel with #378 |
| 305 (outside) | no conflict | selectivity forms | still listed by #306 |
| 365, 406 (outside) | no conflict | MCMC | build on part C, after #410 |
| 378 (outside) | order (S8) | setup code | #427 |
| 384 (outside) | no conflict | tutorial | after #309 |

## 4. Gap check: what a user can do on the old engine

129 exports in NAMESPACE, read against the gate table.

| Capability today | Moved by | Gap |
|---|---|---|
| Configure, set up, fit, report, phases | #301 A–B2 (done) | none |
| Names of estimates, tables | #301 B3, #311, #398 | F4 |
| Profiles, jitter, MCMC, diagnostics | #301 C, #410, #365, #406 | `opal_as_tmbfit` has no issue (S5) |
| Messages, import of legacy inputs | #301 D, #308 | `biology_timing` value (F8) |
| Bias adjustment, ramp, sigma_r tuning | gate: "#361, #373" | not in either issue (F3) |
| Catchability table | #302 or #312 | two owners (F11) |
| Reported outputs, standard errors, posterior | #303 | Hessian owner (F7) |
| `get_*()` tables and all plots | #311, #389; some gated to #312 | name clash (F2), S1 |
| Projections, `get_cor_pairs` | #310, #397 | gate says #311 for cor pairs |
| MSY, OSA, sensitivity, validation | #312, #415 | none |
| Simulation, self-test | #363, #403 | none |
| Random effects with phases, Newton steps | #281, #314 | Schur Hessian (F6) |
| Seasons | #308 (R42) | removals without fraction (S3) |
| Direct use: `opal_model`, `cmb`, `do_dynamics`, `get_harvest_rate`, `get_initial_numbers`, `get_*_like`, `get_growth`, `get_maturity_at_age`, `sel_*`, `posfun`, `evaluate_priors`, `get_priors`, `get_lambdas`, `get_bias_adj_vector`, `check_bounds`, `prep_lf_data`, `prep_wf_data`, `get_data`, `get_parameters`, `get_map`, `resolve_bio_vector`, `convert_*` | **no issue** | #309 must list keep / internal / remove. The new engine itself calls `get_sd_at_age`, `get_weight_at_length`, `get_pla` (R/engine-curves.R:66,73,85,209) and `get_recruitment_prior`, so these stay. |
| Example inputs: `opal_example_inputs`, `opaka_quickstart_inputs`, `opal_globals`, `data/*.rda` (0.2.0 lists) | **no issue** | form of bundled data after #309 |
| Stored fits: `inst/extdata/*.rds` (9), test references, fixtures, benchmark, vignette cache | #309 (R48 rebuild) | list them in #309 |
| Vignettes (7 of 8 read `$data`) | flip, #306 | F1, S7 |
| Tests on the old call form | **no issue** | F1 |

## 5. What I did not check

- **Runs made** (5-step, 3-age model of tests/testthat/helper-spec-301.R, opal's `R/` files sourced with RTMB; scripts in my scratchpad `trials/`, not kept elsewhere): the shared-map objective and walk (F3); `formals()` of the two clashing functions (F2); gate refusals; `opal_phases()` names (F4); `opal_update(outputs=)`; `min_age` and the two missing settings. Everything else is by file and line. No fit, no MCMC, no seasonal or two-sex model was run.
- The fast R install of the sandbox was not available ("no release for recipe hash"); the full build was still running when I finished, so the package was not installed and no test suite was run. I loaded the code by sourcing `R/*.R`.
- `dev/CONFIG-SPEC.md` was only searched, not read. ENGINE-SPEC sections 3–6 (lines 380–1005, 1060–1262) were not read in full.
- I did not check dates.tsv day by day against capacity, only order. Later stages were looked at only through F7 (fishing mortality outputs) and found nothing a 1b issue builds that they must undo.
- Cost and memory figures in #303, #340, #411 were not re-measured.
- An earlier note of mine that #363 adds a stored column for the added constant could not be confirmed in the issue text; it is not in the report.
- No access was refused on GitHub. Nothing was committed or written to any repository.
