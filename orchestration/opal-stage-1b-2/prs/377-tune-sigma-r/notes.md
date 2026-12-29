# `opal_tune_sigma_r()` (#377): notes

Branch `377-tune-sigma-r`, pushed to the fork as `tmp-377-tune-sigma-r`; base `upstream/dev` 07db2d71. Design: `design.md`. Scripts and tables: `study/`.

## Results on the study's data sets

Same seeds as the study, through the exported function: 20 data sets of each of the six opakapaka cases (`run-package.R`, `summarise.R`), 6 yellowfin (`run-yft.R`). Table in `pr-draft.md`; per data set in `study/opaka-replicates.csv` and `study/yft-replicates.csv`.

* **Point 1, `"ss3"` more often: yes.** 120 of 120 against 62 of the same 120 in the study.
* **Point 2, fewer refits: yes.** Prototype on the study's tape, 76 data sets and both methods (`proto.R`, `steps.csv`): the secant step settled in 152 of 152, plain steps in 136 within 60 refits; the secant lost no answer that plain steps found; 2.7 s against 8 to 9 s. The function needs a median of 5 to 11.5 refits of the search (largest 20), and 4 or more to test the answer.
* The answers are those of the study where it had one: median difference 0.3%, largest 1.5%. The study stopped at a small change, which is up to 1.9% from the answer.
* `"ss3"` is up to 10% below `"update"` at 0.6 and 0.9, and within 3% at 0.3.
* Its 95% interval of `sigma_r` held the truth in 104 of 109; 11 of 120 have no standard error (all at 0.3 with a tenth of the data).
* Precision (`accuracy.R`, a tolerance 100 times smaller, 3 data sets of each case): @@ACC@@
* @@YFT@@

## Found on the way

* **The study's `"ss3"` on yellowfin was too low.** That model fixes all 28 initial-age deviations, and opal 0.2.0's penalty counts `log(sigma_r)` for them too. The study took out only the estimated ones, so its weight was 28 too large. SS3's formula has no such terms. @@YFTCHECK@@ The -15% in the issue's table for yellowfin is therefore not the method's; opakapaka has no fixed deviations and is not affected.
* A small change alone passes for settled near 0, or in slow steps. Hence the distance rule and the test on both sides.
* One data set of the first run crept towards its answer and did not settle in 60 refits: a line spoiled by a bias adjustment that still moved. Fixed (a step without a line is at least 0.05), with a test.
* One opakapaka data set (0.3, a tenth, no 2) has two optima of the model itself (objective 783.17 and 783.57), with `sigma_r` 0.3754 and 0.3777.

## Proposed, for the project lead

1. No estimate is an error, not an object. The condition holds the refits and the last fit, marked as no estimate.
2. An answer is tested by refits about 5% below and above it, with b settled: they have to point back to it.
3. "Uninformed": no answer when the approximate standard error of `log(sigma_r)` is above 1.
4. When a refit on the way pointed away from the answer, a warning says that there is probably a second one. The function does not search for it.
5. Limits 0.05 to 3; first value 0.6 when the fit estimated `sigma_r`, else the fit's own.
6. A prior on `sigma_r` counts for `"ss3"` only; `"update"` says that it is not used.
7. A deviation fixed at a value other than 0 keeps its b, so its recruitment moves with `sigma_r` and pulls at it under `"ss3"`.
8. The new message also comes when only one of the two blocks of deviations is penalised.
9. The standard error of `"ss3"` is `NA` where the objective has no minimum with b held.

## Differs from the brief

* No run on R 4.5: the function and its tests read no stored files.
* `upstream/dev` has not moved, so PR 428 is not in it and the function has no row in `.opal_engine_functions` yet.
* 0.2.5: of what the function uses, only `.opal_make_tape()` is missing from 0.2.4 (`upstream/main` 9e5a9587); `.opal_sigma_free()` is the one place that calls it. The documents in `dev/` would have to be left out. The commits are not split by this.

## Checks

* Tests: four files, @@TESTS@@
* 40 mistakes on purpose (`study/mut.R`), each noticed.
* @@SUITE@@
