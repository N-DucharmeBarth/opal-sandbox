# #311, part 1: notes

Code: `tmp-311-data-fit` in the fork, on `tmp-360-min-age` 39ce5696 (which has `dev` 09672bb7). The same commits on
`tmp-302-catchability-unit` 1c0b6fcf, with one more: `tmp-311-on-302`.

## What is where

* `R/data-fit.R`: `get_composition_fit()`, `get_index_fit()`, the SDs, the times and partitions of observations.
* `R/mean-size.R`: `get_mean_size_fit()`, `plot_mean_size()`.
* `R/opal-posterior.R`: `plot_composition()`. Both engines give one frame (`.opal_plot_samples_of()`), which one function
  draws.
* `R/plots.R`: `plot_cpue()`, `.opal_plot_cpue_input()` for either engine.
* ENGINE-SPEC R63, CONFIG-SPEC (4 messages), two articles (`by = "sample"`), gate and its tests.

## For the merge with #302

`.opal_index_expected()` gets a fourth argument there. In `.opal_index_fit()` the call has to become
`.opal_index_expected(pass$vulnerable, parameters, inputs, pass$vulnerable_unfished)`. Without it a model with
hyperstability and an uncentred catchability stops with an internal error. The last commit of `tmp-311-on-302` has it, with a
test by hand. My commits add no conflict to the 7 files in which #302 and #360 conflict.

## Checked

* **Against 0.2.0's engine**, same parameters, legacy preset, every value (`.opal_composition_fit()` and `.opal_index_fit()`
  against `opal_report()` of the other engine):

| Model | Index rows | Length cells | Weight cells | Largest difference |
|---|---|---|---|---|
| Opakapaka | 82 | 1,394 | - | 2e-15 relative (index), 1e-16 (proportions) |
| `io_yft` | 176 | 43,446 | - | 0, 3e-16 |
| `opal_baseline` | 268 | yes | 238,800 | 9e-15, 1e-16 |

  `wcpo_bet` fits no compositions and its start is not finite on 0.2.0's engine, so it was not compared.
* **By hand:** expected proportions and mean sizes of a model with 3 ages and 5 steps, pooled and dropped tails, the index with
  extra SD, the SDs of all three likelihoods, and these SDs against 40,000 simulated samples. The rows of the tables give the
  terms of the objective back, for each likelihood and with a weight of 0.7.
* **Deliberate errors**, one at a time, each noticed by the three new test files: variance factor of the Dirichlet-multinomial and
  of the Dirichlet; end bins not widened; units of bins ignored; time without the fraction of the step; SD without the extra SD;
  samples added without weights; samples of weight 0 in the sum; mean from widened bins (each engine); variance of the
  observed in place of the expected; line that never breaks; seasons without a shared scale; one `theta` for all samples;
  partition always "all". The one of 0.2.0's engine was missed at first and has a test now.
* **Whole suite** (`NOT_CRAN=true`, file by file, from a copy of the branch six small edits earlier): 225 files, 56,954 checks. Two failed checks, in the
  strip test of `test-spec-348-outputs.R`, which now asks for `by = "sample"`. One error in `test-mcmc-processes-v7.R`, which needs an
  installed opal; against one it passes. All touched files again at the final head 1f7fc37d, with the extended tests.
* **R CMD check** without tests and vignettes: no error or warning, 2 notes that the branch does not cause (`.renvignore`; `head`, `tail`).
  The articles `assessment-tools` and `io-yft-new-interface` render.
* **Looked at:** 1, 2, 3, 15 and 25 fleets, narrow and wide.

## Samples in steps without catch

The legacy preset compares them with equal proportions in all bins, on both engines (0.2.0's rule). `opal_setup()` warns
(`composition_no_catch`). `io_yft`: 69 of 1,114 samples (fleets 10, 12, 13: 24, 29, 16), 8.0% of the sample size. Opakapaka and
`opal_baseline`: none. `wcpo_bet`: none; fleet 15, whose 242 weight samples have no catch beside them, never has catch, and the
rule is for fleets with some. These samples do not inform the fit. `io_yft` refitted on the new engine with
them as snapshots: B0 4,043,706 for 4,095,640 (-1.3%), final depletion 0.323 for 0.329, objective 13,866.3 for 14,406.6. The
default preset compares them with the numbers at age times selectivity (small model, same expected values as with catch).

## Open

* Names `plot_mean_size()` and `get_mean_size_fit()`: decided 2027-01-01, as they are.
* The likelihood per fleet needs no change here: `distribution`, `n`, `theta` and `lambda` are read by record (test "each sample is
  judged by its own likelihood").
* #312 can take `residual` of `get_mean_size_fit()` for the mean size part.

## After the review (2027-01-01)

New head of `tmp-311-data-fit`: 4c7bb857, on `tmp-360-302` 44e78fd6 (merged without a conflict), with the line for #302.

| Finding | Done |
|---|---|
| 1 | Sum weighted by the effective sample size, `1 / .opal_sampling_factor()` |
| 2 | Column `flat` in the tables. Left out of the sum, with a line that names fleets and numbers; crosses in `plot_mean_size()`, and `expected`, `sd`, `residual` NA there. On both engines |
| 3 | Samples are added by the bins of the likelihood, drawn to the widest end bin |
| 4 | Open points and a caption in `plot_cpue()`; `plot_composition()` names the fleets it leaves out, also in its error |
| 5 | 95% bars in both plots, both engines. `lambda` is in the SD of an index and the multinomial, as `simulate()` draws them; 0 counts as 1; the Dirichlet kinds have no SD with another weight, no bar, and the caption says so. Sent to the session of #312 as the shared function |
| 6 | The nine errors and ten for the new rules, one at a time: all noticed |
| Nits | One bin: its middle and no residual. No message for single samples. Sentences on `add_to_comp`, a small or estimated `theta`, and the year of `years`. The function's own name in its error. Not done: a break in the line of `plot_cpue()` over missing years |

**Decided 2027-01-01 after the review, built in a3c770f9:** `plot_cpue()` has a thick inner bar for the SD given with the data and a
thin one with the extra SD, only for an index that has one. Pictures: `index-with-and-without-extra-sd.png` (made data) and
`index-opakapaka.png`, where the data's own SD is 0.0001, so that the thick bar is hidden behind the points.

## Final head of part 1: fd8fcae3

On `tmp-360-302` 8044a5ff. Whole suite on b0de0dc7, which differs in text of the two specifications only: 228 files, 57,573 checks,
0 failures, 1 error in `test-mcmc-processes-v7.R`, which needs an installed opal and passes against one. R CMD check without tests
and vignettes: no error or warning, the 2 older notes.

**Second look of the reviewer (A, B and the two nits):** fixed on `tmp-311-data-fit-fixes`, one commit on fd8fcae3, which stays as
Gemini reads it. To go on top together with Gemini's points, and then into part 2 and the trend plot.

**Francis weights** (project lead on #312, 2026-12-24; eb6e8643 on `tmp-311-data-fit-fixes`): `get_mean_size_fit(x, by = "fleet")` *(argument
proposed)* has the variance of the standardised differences for each type and fleet and its inverse, the multiplier of the sample size
in use. The help says what to do with it: divide `var_adjust` by it and fit again. None for the two Dirichlet likelihoods, whose variance
depends on `theta` too. Checked by hand, with simulated data (40 sets of 5 samples from the true model: mean variance near 1), and by
putting the multiplier back (variance 1). Opakapaka: 1.3 for fleet_1 (75 samples), 2.9 for fleet_3 (7 samples).

## Gemini's review of fd8fcae3 (`gemini-review.md`, `triage-gemini.md`), fixed in f9b3f148 on `tmp-311-data-fit-fixes`

Each point was tried on the code before. The new tests fail there, but for B2 and the points marked *.

| Point | Found | Done |
|---|---|---|
| B1 fleet out of use, weight 0, 0.2.0's engine | as reported | left out |
| B2 sample without catch, weight 0, 0.2.0's engine | **not any more:** fixed in 5ce44179 after the reviewer's second look | a test on both engines |
| B3 y axis from bars that are not drawn | as reported, 4.9 to 28.4 | drawn bars and all lines count |
| S1 `scale = "auto"` by step | as reported | by fleet and year |
| S2 two schemes of one bin with one middle | as reported, on both engines | middle and width of the bins themselves |
| S3 two observations of an index in one step | as reported, on both engines and for the two together | told apart by the month of the data, which both engines keep, or else by order. One observation in a step stays the same one whatever its month. `plot_mean_size()` uses the time of the engine, which is the start of the step until stage 6 |
| S4 bar over open points | points above the bars, white inside: done in 5ce44179 | the key of the plot is open too when no index is fitted. Looked at |
| S5 "NA" on a strip | as reported | "sexes combined", in both plots. Looked at |
| S6 example of the help | as reported | `get_mean_size_fit()`, and the links |
| S7 `cpue$se` reads `season` | as reported; no other user table in these files is read by a name that another column begins with | the whole name; without `se` the SD of the model |
| N1, N2, N3 | as reported | done |
| N4 * | as reported | the three assertions |
| Design 1 and 2 | 2 was done in 5ce44179 | 1: a sentence in the help |
| Design 3 | | a comment in the code |

**Head of part 1: `tmp-311-data-fit-fixes` 0ade7a89**, with dev a6ab1d57. Whole suite on b148ad81: 231 files, 57,899 checks, 1 failure and 1 error. The failure
was the gate's: `plot_cpue()` read the configuration in a way that the scan takes for the data of the object; fixed in 0ade7a89, one line, and the
tests of the gate and of the plots run again. The error is that of `test-mcmc-processes-v7.R`, which needs an installed opal. `R CMD check`
without tests and vignettes on b148ad81: no error or warning, the 2 older notes.

**After the reviewer's look at 0ade7a89** (`tmp-311-data-fit-fixes` 3808eb72): the month is missing where the data give a season, so that two observations of one
step had one key. Now by month or by season; where two models do not say the same (0.2.0's engine keeps no season), by value, and in other
units by order. An index whose observations are all at one time shows its expected value.

**With #452, #453 and #454** (profile-plot-components 52015e51) merged in: head **4524c3ea**. Conflicts in the gate's table and the message catalogue only. A test
of #453 took `plot_cpue()` as its example of a function that the new engine refuses; now it is `opal_osa()`.

**Final head of part 1: 4524c3ea.** Whole suite on 1d0a1c3d, which differs from it in one line of `test-usability-v7.R`: 239 files, 59,172 checks. The test
in that line gave 1 failure and 1 error there; with the line changed the file passes. 1 more error in `test-mcmc-processes-v7.R`, which needs an
installed opal; on 4524c3ea it passes against one. `R CMD check` without tests and vignettes: no error or warning, the 2 older notes.
`pr-draft.md` is in its final form. To open after 452, 453 and 454, which are merged into it.

The reviewer confirmed part 1 on 4524c3ea. One optional point is open, for plots that compare a model whose index has months with one that has
seasons: a revised value stands beside the old one, or one of two equal values in a step is missing. Not changed, as the head was handed over.
