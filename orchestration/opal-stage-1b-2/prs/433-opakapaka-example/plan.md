# Plan: the bundled Opakapaka example (#433)

Plan only, no code in opal yet. Measured on `dev` a6ab1d57; scripts in `study/`. Both engines give the same numbers in every row that both could run.

## 1. What is wrong today

| | today | right |
| --- | --- | --- |
| **Growth** (`A1`, `A2` with `min_age` 0) | 0, 43: fish one year ahead; youngest class 19.2 cm | 1, 44, as in the raw `opaka_data`: 6.0 cm, as SS3 |
| **Indices** | SS3's expected values: residual SD 0.021 and 0.016, assumed 0.1 | scatter as large as assumed |
| **Bias ramp of recruitment** (new) | one year off, see below | year of the recruits |
| **`opaka_truth$em_no_platoon`** | an empty list; its help describes two tables | filled, or gone with its help |

* **Bias ramp, not in the issue.** Deviation `y` makes the recruits of year `y + 1`. `opaka_quickstart_inputs()` shifts the deviations for that, but gives `bias_adj_y` the value of year `y` (one late) and `init_bias_adj_a` that of `1950 - age` (one early). Small: B0 +0.8.
* **The length compositions are all right.** They have ordinary sampling error: chi-square per degree of freedom 1.1 (commercial) and 2.2 (survey).

## 2. How much the results move

| | B0 | 2023 / B0 | R0 | objective |
| --- | --- | --- | --- | --- |
| today | 4,499 | 0.674 | 240 | 1,832.41 |
| growth right | 4,490 | 0.675 | 274 | 1,832.47 |
| growth and ramp right | 4,491 | 0.675 | 274 | 1,832.53 |
| and index error, SD 0.1, 24 seeds | 4,508 (SD 72; 4,363 to 4,615) | 0.667 (SD 0.018; 0.621 to 0.703) | | |
| and index error, SD 0.2 and 0.15, 24 seeds | 4,501 (SD 104; 4,267 to 4,648) | 0.673 (SD 0.032; 0.594 to 0.738) | | |
| data set of March (source A), growth and ramp right | 3,664 | 0.644 | 224 | 1,920.27 |

Growth and ramp alone hardly move B0 and depletion; unfished recruitment rises by 14%. Index error moves both by a few percent, by chance of the seed.

## 3. Where indices with error can come from

The source project (github.com/noaa-pifsc/Opaka_simulation, public) has only the templates, with index observations of 1, not the simulated data of this run. Two ways remain:

**A. The data set that opal had until May 2026** (commit 574fd74f; replaced in 3aeb0e19, "update paka case study").
* For: simulated by SS3 itself; SE 0.2 and 0.15, and the fit has residual SD 0.19 and 0.10; `em_no_platoon` is filled; I found one minimum only (14 starts), where today's data have two.
* Against: the lead replaced it on purpose, and the history does not say why. opal's spawning biomass is 14% below SS3's estimation model without platoons, 22% below the one with them and 27% below the operating model; today's data are within 5% of both. I have not looked for the cause. Everything about the example changes.

**B. Today's data, with error drawn by a script** (*proposed*).
* `value * exp(rnorm(n, 0, 0.1))`, with the SD that the model assumes already (`log_cpue_tau`), from a seed in a new `data-raw/opaka-indices.R`, which keeps the expected values and says so. Catch, lengths, parameters and `opaka_truth` stay.
* For: small, can be repeated, results stay close to SS3. Against: the error is ours, not the source's; `em_no_platoon` cannot be filled from the package's history, because that belongs to A's data. The second minimum stays (0.77 better at B0 4,457 with the one data set tried), so the section on it in the fit review still has its example.
* The seed is fixed before looking at its fit: 1949, not among those tried. Seed 433, which I tried first, gives 0.635 for 2023 / B0, at the low end.

## 4. Changes in opal

* **Data and inputs:** `opaka_quickstart_inputs()` (A1, A2, ramp), `opaka_data` (B: index values), the new script, help of `opaka_data` (indices, ages), `opaka_truth` and `opaka_quickstart_inputs()`.
* **Message on growth ages:** an import with `min_age` 0 shows it until both reference ages are confirmed with `parameter_values()`. The articles that use `opal_from_legacy()` get these two calls, with one sentence why. The quickstart builds without `opal_setup()` and has no message.
* **Stored fit:** `opaka_quickstart_fit.rds`, by its own generator. `opaka_mcmc_fit.rds` has no generator and is read only by `dev/vignettes/projections_opakapaka.qmd`, as a legacy file: *proposed* to leave it and say there that its growth is one year ahead.
* **Articles.** Use the inputs: `quickstart`, `phased-estimation`. Use the stored fit: `opakapaka-fit-review`, `assessment-tools`, `projections`, and the README. `seasonal-cpue-impact` only names the files. Under `dev/vignettes/`: `opakapaka`, `opakapaka-double-richards` and `projections_opakapaka` set the ages themselves. Most numbers are computed; all are rendered and their sentences read again, above all those on the two minima.
* **New tests:** youngest class 6.0 cm; unfished spawning biomass per recruit that of SS3 (16.40) within 0.1%; ramp at the year of the recruits; residual SD of both indices near the assumed one; the script reproduces the bundled values.
* **NEWS:** the example's results change, no model does. So no new scientific version.

## 5. Tests and baselines that keep today's inputs

A fixed copy in `tests/testthat/_fixtures/` (34 KB), read by one helper:

* **Comparison with opal 0.2.1** (`reference_inputs()`, `_reference/opal-0.2.1.rds`): its stored hash is of today's inputs.
* **Golden reference** (`_reference/opaka-quickstart.rds`). Its protocol asks for a new scientific version when it is made again, and the model does not change.
* **Comparison of the two engines** (`walk_config()`, `setup_legacy_config()`).
* **Benchmarks** (`benchmark_inputs()`, `opaka_legacy`, `opaka_setup`, `opaka_build`, trajectories). Otherwise BASE and HEAD of the pull request would have different inputs, and baseline and trajectories would have to be made again.

Tests of how the example behaves, or of the stored fit, take the new inputs. Up to 87 test files use one of these helpers or the stored fit; most change through the helpers only. Every number that has to change is listed in the notes with its reason; no tolerance is widened.

## 6. Order of work

1. Fixed copy and helper, no result changes (whole suite equal). 2. Growth and ramp. 3. Index error. 4. Stored fit, articles, help, NEWS. A commit each, one pull request. Checks: whole suite, extended tests, all articles rendered, `R CMD check`, the A/B benchmark.

Open branches of #311 and #312 may quote Opakapaka numbers in tests or articles: whoever is merged second takes the other's.

## 7. Questions for the project lead

1. **Source of the indices:** B (*proposed*) or A? And why was the data set of March replaced in May?
2. **If B:** SD 0.1 as assumed today (*proposed*), or 0.2 and 0.15 as in the data of March?
3. **Ramp:** corrected with the growth (*proposed*)?
4. **`em_no_platoon`:** do you still have SS3's run without platoons for today's data? If not, the empty element and its help go (*proposed*); the comparison planned for #306 then needs another source.

Seen, not part of this: the survey index is in month 1 in opal (also in the data of March), in month 7 in the templates of the source project. I do not know which the run had.
