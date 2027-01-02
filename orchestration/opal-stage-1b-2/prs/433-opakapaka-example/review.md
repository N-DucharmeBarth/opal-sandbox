# #433, the bundled Opakapaka example: review of 508fadec

Three commits on `dev` a6ab1d57, read with the plan, the rulings, the notes, the draft, `ss3/` and `study/gap/`. R 4.6.2.

**Result: nothing blocking. The corrections are right, and the fixed copy is where it has to be. Two things to fix in articles,
6 nits. The study of the gap is sound.**

## Should fix

### S1. `assessment-tools.qmd`: a sentence on the index residuals is no longer true

Lines 53-54: "This example has relatively small CPUE SDNRs and a larger research-fleet composition SDNR." The table just above it now gives

| Dataset | SDNR before | SDNR now |
| --- | --- | --- |
| CPUE 1 | 0.21 | 1.09 |
| CPUE 2 | 0.16 | 0.76 |
| LF 1 | 1.05 | 1.05 |
| LF 3 | 1.31 | 1.31 |

CPUE 1 is above one and above LF 1, and both intervals of the indices contain one. The second half of the sentence holds. The draft says of the five articles "their sentences hold",
so it has to change too. Proposed: "The two CPUE SDNRs are consistent with one, and that of the research-fleet composition is larger."

### S2. `dev/vignettes/opakapaka.qmd`: the bias ramp is not that of the estimation model, and the diagnostic is off because of it

Lines 178-181 say that the two ramps are for the cohorts 1906-1949 and "1949-2023", and that both "use the SS3 EM's estimated ramp parameters".

* The second range is now 1950-2024: this commit moved the ramp to the year of the recruits.
* The parameters are not those of `em`. Its `em.ctl` has 1942.7, 1948.3, 2046.5, 2048.0 and 0.998; the article has 1931, 1974, 2021.9, 2022.4 and 0.869. This is
  older, and could be seen only since the SS3 files are here. `study/gap/README.md` says it, the article does not.

It matters for the section "Dynamics diagnostic", which fixes everything at SS3's estimates to show that the dynamics agree:

| Ramp in the diagnostic | opal / `em`, mean 1949-2023 | range |
| --- | --- | --- |
| as in the article | 1.090 | 0.986 to 1.142 |
| that of `em` | **1.026** | 0.993 to 1.055 |

About two thirds of the gap in that figure come from the ramp. *Fix:* `em`'s own ramp in the diagnostic (or in the whole article), and the two sentences. If that is too much here, at least
the sentences, and the ramp as an open item.

## Nits

* `opakapaka-fit-review.qmd`, "opal keeps the bundled fit, and the reference values that the tests compare against, at the default start's minimum": still true of each, but the
  reference values are now of the earlier inputs, so "the stored results then agree with what `opal_fit()` gives" holds for the bundled fit only.
* `dev/CONFIG-SPEC.md:2399-2401` and `:2410` say that the golden test builds its model from `opaka_quickstart_inputs()`. It reads the fixed copy now.
* `.github/CONTRIBUTING.md`, "Numerical changes": "data preparation" counts as a numerical change that the golden test shows. With inputs that are already prepared it cannot any more.
  `test-opaka-example.R` notices such a change instead: it compares all other elements with the copy bit for bit (tried: `lf_addtocomp` 1e-9 fails). One sentence there would do.
* `.github/copilot-instructions.md:11` calls the quickstart model the basis of the golden test.
* The last block of `test-golden-opaka.R` is in the diff only because its line ends changed from LF to CRLF. The file had both before.
* Draft: "The five that use the example were rendered: their sentences hold" (S1).

## The questions

### Are growth ages, bias ramp and index error right?

* **Growth:** `A1`, `A2` are those of the raw `opaka_data` (1, 44). Mean length at all 44 ages equals `Len_Beg` in `em`'s report within 2.4e-6, and its SD within 3.2e-6. Age 0 has 6.000 cm. SS3 gives L2 as Linf
  (age 999); opal's 67.498 cm is that curve at age 43, so both agree.
* **Recruitment:** opal's deviations are SS3's: 1949 for age 0 of the start, 1950 to 2023 after it, 0 for 2024.
* **Ramp:** the two vectors together are one ramp by year of birth, 1906 to 2024, identical to `get_bias_adj_vector()` of these years. 2022 has 0.679 and 2023 has 0.
* **Indices:** the values without error are `em`'s expected ones (ratio constant within 6e-5), scaled to mean 1. Only `value` differs in `cpue_data`. Errors drawn: SD 0.219 and 0.125, mean -0.05 and -0.02, largest 0.64.
  The model is given 0.2 and 0.15 in `log_cpue_tau`, by index in the right order. The commercial index is of month 7, and opal sees the stock at the start of the year; that is older and in the plan.
* **Catch:** equal to `em`'s dead catch for both fleets.
* Apart from these, no element of the data, the parameters or the map changed. `opaka_truth` keeps `om` and `em` bit for bit, and `em_no_platoon` was empty.

### Does the script give the bundled values again?

Yes. From the data files of `dev`, `data-raw/opaka-indices.R` writes `opaka_data.rda` and `opaka_truth.rda` byte for byte. `generate-opaka-quickstart-fit.R` gives the stored fit: same data, same starts, largest difference of an estimate 0.

| Fit, run by me | Objective | B0 | 2023 / B0 | R0 | Residual SD |
| --- | --- | --- | --- | --- | --- |
| `dev` | 1,832.41 | 4,499 | 0.674 | 239.8 | 0.021, 0.016 |
| growth and ramp | 1,832.53 | 4,491 | 0.675 | 274.0 | 0.021, 0.016 |
| all three | 1,930.61 | 4,548 | 0.714 | 277.5 | 0.219, 0.114 |

All numbers of the draft's table are right. The second minimum is at 1,930.11 (2 of 9 of my starts).

### Do all comparisons about the model read the fixed copy, and is it today's inputs?

* **The copy** is identical to `opaka_quickstart_inputs()` of a6ab1d57, also serialized.
* **Readers**, traced through the helpers: comparison with 0.2.1 (`reference_inputs()`), golden reference and its generator, the equality of the engines (`helper-engine-equality.R`, `setup_legacy_sources()`), benchmarks, R-side benchmarks and
  their trajectories (`benchmark_inputs()`), `update-reference-values.R`. I found none left behind. What still reads the example tests the example, the stored fit, or a behaviour that does not hang on its numbers.
* The benchmark cases no longer ask a library for `opaka_quickstart_inputs()`, so BASE and HEAD get the same inputs.

### Do the sentences of the articles hold?

Rendered by me: `quickstart`, `phased-estimation`, `opakapaka-fit-review`, `assessment-tools`, `projections` and `dev/vignettes/opakapaka`. Yes, except S1 and S2. The sentences on the two minima hold: 2 of 8 starts reach the better one in one phase and none
with selectivity in phase 2; the gap is 0.5; the minima differ most in `par_sel[1, 2]`. The new paragraph in `opakapaka.qmd` fits its figure: the interval is wide, and opal is a quarter to a third below the truth.

## The study of the gap to SS3

**Sound.** `01-at-estimates.R` gives `r-estimates.txt` again without a difference, and two rows of `02-refit.R` come out to the last digit (1.059 and 1.135).

* **Checked another way:** opal's own engine, not `model.R`, with `em`'s numbers of 1949 and `em`'s recruits put in through the deviations, is at **1.020** times `em`. The study says 1.022 for that set-up. So `model.R` stands for opal.
* **The model of SS3 is convincing,** because it is tested on more than the total: selectivity at age (8.7e-7 and 7.6e-4), mean weight of the catch (8e-6), numbers at age (2.2e-4) and catch at age all agree, with one set of choices.
* **The order of changes** does not mislead: one at a time and cumulative are both given, and the text says that timing and sizes work against each other.

What to say more exactly:

* "At SS3's estimates" means at SS3's **numbers of 1949 and recruits by year**. They are put in as they are, so neither the stock-recruitment curve nor the bias adjustment is part of the 2.2%. With SS3's B0, steepness and deviations instead, opal is at 1.026 with `em`'s ramp and at 1.090 with the example's (S2).
* "The calculation is understood completely": for the dynamics, yes. The likelihood is not covered, and the README says so at the end (about 3% left, `em` fitted to 2048).
* The label "of catch at age 1+" in the output is for ages 2 and older (`[, 3:44]`), and the largest difference of selected weight leaves out ages 0 and 1 as well. These ages are 0.02% and 0.5% of the catch of the two fleets, so nothing depends on it. At age 0 SS3 sets
  selectivity to 0, where `model.R` has 0.00076 for fleet 2: that is the whole 7.6e-4.
* "The rule of #417 fits better by 86 to 110 units ... what one expects if the data were made that way": right, and it is no evidence on real data. The README could say so, because the number is large and will be quoted.

## Run, and not run

* **Tests at 508fadec, 0 failures:** `test-opaka-example`, `-golden-opaka`, `-reference-0.2.1`, `-reference-harness`, `-benchmark-models`, `-benchmark-walk`, `-opal-compare`, `-spec-349-osa-include`, `-min-age-imports`, `-spec-356-simulate-random-effects`, `-opal-object`, `-opal-legacy`.
  In `test-reference-0.2.1` 4 of the tests are skipped here, because the library of 0.2.1 is not installed.
* **Merges:** `dev` has not moved. No conflict with seven of the newest open branches that comes from this change; `tmp-312-msy` (a51d4ed5) conflicts with `dev` itself in `dev/ENGINE-SPEC.md`.
* **Mistakes on purpose:** 5 (ages, both ramps, SDs exchanged, a constant of the compositions); `test-opaka-example.R` notices all.
* **Not run:** the whole suite, extended tests, `R CMD check`, the memory benchmark (so the 15 to 31% of the draft are not checked), `03-why-em.R`, the other rows of `02-refit.R`, and the other two articles under `dev/vignettes/`.
