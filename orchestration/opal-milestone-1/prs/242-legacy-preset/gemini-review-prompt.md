You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request branch. Report only; do not change the branch.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-242 && cd opal-review-242
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 242-legacy-preset
  git diff origin/dev...fork/242-legacy-preset     # issue #242: four commits on dev 6e7878b (head ae6861b, or later)
  git checkout fork/242-legacy-preset
Read the diff in full (R/opal-legacy.R, tests/testthat/test-opal-legacy.R, the opal_config() change in R/opal-config.R, test-golden-opaka.R), plus dev/CONFIG-SPEC.md §5.3, §6.1, §8 and §9 and dev/DESIGN.md §5-7 (invariants 4 and 5) as changed on the branch. If R is available, run devtools::test(filter = "opal-legacy|golden-opaka") with NOT_CRAN=true and reproduce any claim you make.

What the PR does: the legacy preset and the temporary adapter. opal_from_legacy() imports a 0.2.0 data list (with parameters and map) as opal_data plus configuration tables; an internal adapter turns a configuration back into the 0.2.0 data list, parameter list and map that opal_obj() takes; init_from() writes fitted estimates (a parameter list or a fitted object) into parameters.init. A hash-guarded record in the configuration (cfg$legacy) restores 0.2.0 inputs exactly while the tables are unedited; an edit makes the adapter recompute those inputs from the tables (with a setup_legacy_recomputed message).

Intended design decisions (made by the project lead; do not report them as bugs, but do report code that does not implement them):
1. Invariants 4 and 5: for every bundled model (opal_baseline, opakapaka, wcpo_bet, io_yft) the adapter's data list, parameter list and map are identical() to the originals; the golden Opakapaka objective and gradient are identical through the legacy path; no engine or contract change.
2. Under preset = "legacy", every default row opal_config() writes gets origin "preset"; data rows keep "data".
3. An index with per-step catchability versions is written as one 0.2.0 index per (index, version) (identical objective while observation terms are fixed and lambdas equal). Mirrored selectivity duplicates the version's slots into each fleet and shares map levels.
4. Bounds equal to get_bounds() pass as NULL; otherwise a data frame in active-parameter order. The legacy preset keeps 0.2.0's priors and bounds exactly.
5. n_season > 1 and sel_fa_external are not imported (clear error). Absent catch is zero catch.
6. Until #243 (opal_setup) there is no opal_obj(cfg) entry point; tests use the internal adapter. Until #246 the legacy preset's opal_config() writes default logistic forms and no biology versions.
7. Recomputed io_yft integer sample sizes differ by 1 where the effective n is a half-integer (15 of 1114 samples), as spec §8.5 says.

Already found and fixed (do not repeat): edited likelihood lambdas dropped by the record; init_from() on a fitted object re-taping the model; four untested adapter behaviours; error ids and message wording; mixed prior types across fleets after form() (now lambda 0); list names restored by position after verb edits; first_yr_catch in step units vs a calendar first_yr; weights(multinomial) leaving an import unrunnable (the objective then differs from the source only by the constant priors on the removed fixed dispersion elements); index year/month/metric restored by position. The verbs (#244, merged) must carry cfg$legacy unchanged and every verb edit must reach the 0.2.0 inputs or be rejected: look hard for any edit the adapter silently ignores.

Review areas (examples, not a checklist):
1. Bugs: edits that the record's hashes do not cover (an edited table whose change is silently ignored is the worst case); partial edits; one fleet, one index, no compositions, weight compositions, random effects, phases, mapped-off parameters; rlang hash stability.
2. Consistency: spec §8 text vs code; message ids vs §9; argument checks vs opal_config().
3. Downstream: nothing in the 0.2.0 fit path changes; makeadfun_args restrictions; rebin_matrix() and pooled end-bin edges unchanged; the verbs (#244) and print() carry cfg$legacy unchanged.
4. Tests: each test fails when its code is changed (try mutants on the adapter and the hashes); no weakened assertions or leaks.
5. Forward compatibility (design questions, never blocking): the adapter is removed in stage 1b; init_from()'s list form is tied to 0.2.0 names (a table-keyed form is a recorded follow-up).

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
