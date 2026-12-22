You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request branch. Report only; do not change the branch.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-324 && cd opal-review-324
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 321-wcpo-bet-baseline
  git diff origin/dev...fork/321-wcpo-bet-baseline     # PR 324, issue #321: 9 commits on dev 874bfb6, head f5a5963
  git checkout fork/321-wcpo-bet-baseline
Read the diff in full: data-raw/generate-wcpo-bet-baseline.R, R/data.R, R/get-data.R, R/opal-object.R, tests/testthat/test-opal-baseline.R and the other changed tests, tests/testthat/helper-benchmark.R, the dev/vignettes changes, and dev/CONFIG-SPEC.md §5.12, §8.1 and §8.5. If R is available, run devtools::test(filter = "opal-baseline|opal-object|opal-legacy|config-parameters|data-accessors") with NOT_CRAN=true and reproduce any claim you make. A random-effect build of the full model (random = "rdev_y") needs more than 16 GB of memory; use random = "log_cpue_q" for the same code path.

What the PR does: it replaces the bundled WCPO bigeye fixture (opal_baseline_data, _parameters, _map, plus a new opal_baseline_bounds and the stored fit opal_baseline) with the WCPFC SC22 retained 15-fishery diagnostic model:
* the same data and fleets as wcpo_bet_*;
* MFCL's -1 missing-catch code at fleet 12, step 265 set to 0;
* compositions weighted by var_adjust;
* four seasonal CPUE indices;
* 21 estimated selectivity slots;
* no priors;
* the SC22 estimates as parameters.
The objective at the stored estimates is 4087.164083, and a refit with the bundled bounds passes opal_check(), with three selectivity slots at bounds.

Intended design decisions (made by the project lead; do not report them as bugs, but do report code that does not implement them):
1. `model = "baseline"` in opal_obj() uses opal_baseline_map and opal_baseline_bounds when the map or the bounds are not supplied and the parameters have the bundled layout, also after opal_update(). Each is decided separately, and anything supplied wins. With random effects, the bounds of the random blocks are left out.
2. `.resolve_bundled_model()` tells opal_baseline from wcpo_bet by n_index (4 or 1/NULL); any other shape gives the existing "Could not infer" error.
3. wcpo_bet_data keeps its -1 (the raw MFCL inputs; #242's restore stays tested).
4. Legacy identity through the #242 adapter still holds with identical(). log_cpue_q of opal_baseline rebuilds as log(exp(q)), which is asserted exactly; CONFIG-SPEC 5.12 and 8.5 say so.
5. The bet benchmark trajectory and the bet_* rows of the memory baseline (tests/testthat/_benchmark/baseline.rds) were regenerated in this PR: the rows on a hosted runner, with every other row byte-identical. The timing baseline is refreshed at the end of the milestone.
6. NEWS.md is not edited in PRs; the entry is in the PR text.
7. The package tarball grows by about 3.7 MB (LazyDataCompression: xz); nothing stored is redundant for a consumer.

Already found and fixed (do not repeat):
* a stale bet trajectory that broke the memory job;
* the stored report not being at the estimates;
* an edited copy of the data misdetected as wcpo_bet;
* model = "baseline" building a reduced model;
* lost -Inf save/read coverage;
* a tolerance where an exact assertion works;
* the bundled map and bounds keyed on the parameters' origin;
* bundled bounds loaded in full with random effects;
* docs passing bounds to opal_fit() for an opal_obj;
* an integer option code in the builder.
Look hard for inputs that this PR's new defaults now mishandle.

Review areas (examples, not a checklist):
1. Bugs. Each changed path:
   * with random effects;
   * after opal_update() (parameters, map, bounds, random changed one at a time);
   * with a user-supplied map, bounds and parameters;
   * on every bundled model (opal_baseline, opakapaka, wcpo_bet, io_yft).
   Also: fleets with no composition samples; fixed tau 1e-8; save and read of the stored fit.
2. Consistency: docs, examples and CONFIG-SPEC text against the code; error classes against the message table in CONFIG-SPEC §9.
3. Downstream: get_data(), get_parameters(), opal_from_legacy(), opal_setup() and the verbs on the new fixture; the dev vignettes; the benchmark cases bet_*.
4. Tests: each new test fails with its code change reverted; no weakened assertions (tolerances, removed expectations, skips); no leaks.
5. Forward compatibility (design questions, never blocking): bounds outside the configuration tables; a bundled model as one unit of data, parameters, map and bounds.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
