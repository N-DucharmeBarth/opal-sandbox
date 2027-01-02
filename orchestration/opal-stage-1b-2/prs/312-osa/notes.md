# #312, residuals on the new engine: notes of the worker

Branch `tmp-312-draw` (fork) has everything; `tmp-312-osa`, on `302-catchability-unit` 1c0b6fcf, the exact part with the rulings of its review (05aedcf7). Merges with `tmp-444-average-catchability` (3f30c1b4) without conflict; its tests, the gate's and `test-osa-v7.R` pass together.

## How it is built

* `R/opal-residuals-v7.R`: what is calculated, the table, the expected time and progress. The calculations stay where #300 put them.
* `.opal_informs_catchability()` (`R/engine-objective.R`) finds the first value that counts of each averaged catchability. It reads the random set, the map and the priors, so it works for a catchability that the user made random and for #444's setting alike.
* `.opal_predict_index(given = )`: these values are given to all others. Without that a value *before* the first one of another catchability had no finite integral and was blank (test).
* `.opal_index_residuals()` and `.opal_engine_composition_residuals()` wrap themselves in `.opal_with_tape_settings()`, so no caller can forget it.
* The clock is an environment at `object$env$opal_clock`; `.opal_predict()` is the one place where RTMB is called and counts. Without a clock nothing changes. Long runs are cut into parts of at least a minute and 20 times the taping, which changes no number.

* `R/opal-osa-draw.R`: the draw. SparseNUTS, which opal imports already, on a second tape where only the random effects are free, scaled by the Hessian at their most likely values. Two chains must agree (R-hat 1.1, 40 effective draws), else a longer run, else an error. After it the residuals are those of a model without random effects.
* The expected time of the exact residuals comes from calls for one and for three residuals of each kind. Small model, expected and real seconds: multinomial 3.1 and 2.4, Dirichlet-multinomial 7.1 and 9.0, Dirichlet 55 and 105.

## Differences from 0.2.0

Order of the indices (by time); `observed` and `predicted` are proportions; rows for data that the fit does not use; `type` is index, length or weight; one data set for an index whose catchability has versions, where 0.2.0 has one per version.

## For #311

Same columns as its tables where the content is the same, with one exception: `year` is the year of the data, as `years` chooses by it, not the model year.

## Found beside it, not changed

* `opal_from_legacy()` drops weight compositions that a data list holds only in prepared form (`wf_*`, as `opal_example_inputs()` has), without a message: the new engine fits without them, 0.2.0's engine keeps them (term of 187). `study/against-0.2.0.R` removes them first.
* Matrix keeps a Cholesky factor in the matrix, and TMB changes that matrix in place: a second `Cholesky(H)` of `spHess()` gives the old factor. Copy it first.

## To do

* A plot of the trend in the deviations (not decided): `opal_derived(x, "osa")$random_effects` has the drawn ones, but the test works better on the estimates (`study/trend.R`).
* `simulate()`, mean size, `opal_msy()` and the rest of #312 are not here.

## Checked at the end

* Head 494a7946. Merges without conflict with `origin/dev` and `tmp-444-average-catchability` (a4efceec); with the latter `test-osa-v7.R` (132 checks), its own tests and the gate's pass.
* `test-mcmc-processes-v7.R` with the version installed: one failure in one of 14 runs, while the test folder was being edited; its text was not kept. Nine runs under heavy load passed.
* The exact residuals of all of Opakapaka were never run to the end: that run was stopped after 2.6 hours on the overloaded machine. One fleet, 101 residuals, took 500 s, so about 1.8 h for all; 45 composition bins alone, on a free core, took 2.8 s each.

## After the freeze of 494a7946

* `tmp-312-fixes`, on it: the message above `max_hours` gives the whole call with `max_hours = Inf`; the message on a draw says what the recommended exact residuals take at least (63 evaluations for each index value, one of them timed beside the fit) and adds `max_hours = Inf` where that comes near the limit. To be joined with the fixes of the review. `test-osa-v7.R`: 136 checks pass; the whole suite not yet.
* `tmp-312-checkpoints` (16c02a4d), on `tmp-312-fixes`: `directory` for the exact residuals, the name that `opal_grid()` uses. Each call of RTMB is a file named by the fit, the engine's code, the versions of RTMB and TMB and its arguments; the same call of `opal_osa()` reads them. Opakapaka, 28 residuals: a run killed after 100 s and started again gives the numbers of an undisturbed one within 2e-11. Lost is the part that was running: a minute as a rule, up to about an hour for WCPO bigeye. 6 deliberate mistakes, 2 unnoticed at first, each with a test now.
* The second part of the review (fast residuals), on `tmp-312-fixes` and merged into `tmp-312-checkpoints`:
  * A random effect without a distribution or a prior stops the fast residuals too, before anything is drawn. This holds also for deviations whose distribution has weight 0, as it did for the exact ones.
  * `years` ignores years between those of the data that have none. A year outside the range is still an error, and so are years of which none has data.
  * `method = "exact"` is answered with the right name. The help says that `mean_late` is of the last 20 of the years calculated, and that extreme outliers are in neither mean.
  * A test that the draw is the last step of the chain and not one of the warm-up. 4 deliberate mistakes, all noticed.
  * Left for when #361 is in: `standard` in `random_effects` divides by `sigma_r`, and each copy of a shared deviation is listed. It should use `deviation_terms`.
  * `test-osa-v7.R` 147 checks, `test-osa-checkpoints.R` 31 and the gate's tests pass on the merged head; the whole suite waits for Gemini's points.
* The review of the checkpoints, on `tmp-312-checkpoints` (30bdc717):
  * The key of a file has the checksum of the code of all functions that the residuals reach, beside the engine's signature. The number that had to be raised by hand is gone. The code also has the clock and the messages, so a change of these also leaves old files unused: once too often rather than a number of another calculation.
  * A file keeps its content as bytes with their hash, and the hash of its piece. One that does not fit is named in a message (`osa_checkpoint_damaged`), calculated again and replaced.
  * Tests for the scale of the logits, the versions, a changed bit and a wrong name. 5 deliberate mistakes; the scale went unnoticed by the first test, because a small model has no call for one bin alone, and has a test of its own now.
  * A run killed after 6 files, one of them then cut, went on to identical numbers.
  * The help says that two sessions in one folder should take different `types` or `years`, the message where the folder is.

See `../312-old-data-inventory/inventory.md` for what still reads the data list or report of 0.2.0.

* Whole suite on `tmp-312-checkpoints` at 30bdc717 (2027-01-02): 218 files, 55,666 checks, no failure but the known error of `mcmc-processes-v7` from source; package check 2 old NOTEs. Once more after Gemini's points.

## Gemini's review (`gemini-review.md`, rulings in `triage-gemini.md` on the orchestrator's branch), 2027-01-02

On `tmp-312-checkpoints` (d645e681, then `dev` a6ab1d57 merged in: b74869d3).

| Point | True? | What was done |
|---|---|---|
| B1 | Yes, fixed before | Both cases are tests. In the second the last deviation has to be fixed, else the model does not build |
| B2 | Yes | `years` was fixed before. The message takes the years of index values in the fit, and without any the call for all. The printed call is run in the test |
| B3 | Yes: seeds 68 and 895 left the same state | One stream for the draw and the random points; the caller's stream goes on by one number for each try; each try has its own starts. The fast residuals of a given `seed` are others than before |
| SF1 | The precision was not used, yes. That sparse is faster, no | See below |
| SF2 | Yes | After the merge of #361: one row for each estimate, and its SD from the density of the objective, with how often it counts, its weight and normal priors of its own |
| SF3 | Yes | The last 20 years that the index has in the fit, as far as they were calculated |
| SF4 | Yes, all three | The trial calls have the values given, the SD with weight and extra SD, and one kind of composition |
| SF5 | Yes | Help |
| SF6 | Yes | `CPUE cpue (cpue_2001)`, as in `opal_data_weights()`, also for values not in the fit |
| SF7 | Yes | Error `osa_nothing_to_plot` with the reasons |
| SF8 | Yes | The test has a fit away from the starting values, and takes TMB's settings first |
| N1 | Yes, without effect on time | Opakapaka with 4 quantities: 9.5 and 9.1 s to tape, 0.166 and 0.167 s for an evaluation. The quantities are left out all the same |
| N2 to N4 | Yes | Message with what is known; bins in order and a sentence on the edges; the length of the sums in the expected time |
| Question 1 | | The only value of a catchability has the reason "informs catchability: the only value of one ..." |
| Question 2 | | A sentence under Weights |
| Question 3 | | `directory` does not do it: where one call of RTMB ends depends on what is asked for, so another choice has other files. The help says how to put tables together: the rows whose reason is not "not calculated". Tested: the same numbers within 1e-6 |

**SF1, measured.** One run of the sampler, 2 chains of 150 steps after 150 to adapt; a busy machine, so the times are rough.

| | Random effects | Elements of the precision that are not 0 | As it was (own Hessian) | Our matrix, dense | Our matrix, sparse |
|---|---|---|---|---|---|
| Opakapaka, 6 seeds | 75 | 97% | 6.1 s, settled 6 of 6 | 6.0 s, 6 of 6 | 6.6 s, 6 of 6 |
| IO yellowfin, 3 seeds | 256 | 99% | 96 s, 3 of 3 | | 98 s, 1 of 3 |
| WCPO bigeye, 1 seed | 268 | 99% | 1,427 s, settled | 1,334 s, settled | 1,263 s, settled |

The matrix of the sampler's own Hessian and ours are equal within 3e-7 on Opakapaka. Its calculation took 5 s for IO yellowfin and 33 s for WCPO bigeye. The rest of the differences on WCPO bigeye is the machine: a gradient alone took 55, 57 and 53 ms in the three runs, and a step of the sampler 60, 57 and 52 ms, so the scaling itself costs nothing in any form. So opal gives its matrix, as a dense one, and the sampler makes none. That sparse settled less often on IO yellowfin is likely chance: the two forms scale alike.

**The merge of `profile-plot-components` (52015e51)**, head 4e4ec2a5. Two tests have another set-up, no code was changed for them: `opal_setup()` now refuses a random B0 without a prior, so the check of `opal_osa()` is tested on inputs without it; and the comparison with 0.2.0 gives that engine the full bias adjustment which #361 gives random deviations.
