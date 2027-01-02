# One-step-ahead residuals on the new engine (#312, first part; #415)

## What this changes

Part of #312, and for #415.

`opal_osa()`, `plot_osa_residuals()` and `plot_osa_sdnr()` work on fits of models set up with `engine = "event_walk"`. The calculations came with #300; this is the function for users, with its table, messages, expected time and help. Residuals of the 0.2.0 engine do not change, and no fit changes.

* **Table.** A row for every index value and composition bin of the data, also those that the fit does not use, with the reason where there is no residual.
* **Fast residuals, the default with random effects** (decided 2027-01-01). The random effects are drawn once from what all data together say about them, and the residuals are taken at this draw: 8 s for Opakapaka, minutes for IO yellowfin, about 25 minutes for WCPO bigeye. If the model is true they are independent and standard normal, as the exact ones. They can hide a slow change that recruitment takes up, above all in an index; the message of each call and the help say so and recommend the exact ones as a last step: `method = "one_step"`. Table and plots name the kind of residual. `opal_derived(x, "osa")$random_effects` has the draw, one row for each estimate, with what it is in SDs of its density (#361).
* **Choice.** `types`, `fleets` and `years` calculate a part; years in a gap of the data are ignored. Each residual is still given all observations before it, so the numbers are the same.
* **Time.** For exact residuals with random effects opal calculates a few of them first, says how long all will take, and then once a minute how far it is. Hours for Opakapaka; about two days (IO yellowfin) and two weeks (WCPO bigeye) for the indices alone, more for the compositions. *(proposed)* Above `max_hours`, 24 by default, it stops before the calculation.
* **Long calculations can be stopped** *(proposed)*. With `directory` each finished part of the exact residuals is kept in a file, and the same call goes on where it ended, also in another session, with the same numbers. What is lost is the part being calculated: a minute as a rule, up to about an hour for WCPO bigeye. Files belong to the fit, the code of the calculation and the versions of RTMB and TMB; a damaged one is named and calculated again.
* **Averaged catchability (#415, #444).** In exact residuals the first value of a catchability that is a random effect without an informative prior only informs that catchability. It is left out with this reason and given to all the others. Before, it took 40,000 steps and was called an extreme outlier, and values of other indices before it could not be calculated. *(proposed)* opal's own wide default prior counts as none here; a prior of the user gives the value a residual. The only value of a catchability has none, fast or exact: the catchability follows it, whatever it is. Any other random effect without a prior, such as B0, stops the residuals, fast and exact, with a message.
* **Memory (#411).** Every tape made for residuals uses opal's memory saving and leaves the settings of TMB as they were.

## What is different from the 0.2.0 engine

* Observations are in order of time, the values of all indices together; 0.2.0 takes the rows as they stand. With random effects and several indices the residuals of an index differ for that reason (by up to 0.53 in a small model). Random recruitment deviations have their full bias adjustment (#361), which a 0.2.0 model has to be given. With the rows in order of time the engines agree within 5e-6 (test).
* `observed` and `predicted` of compositions are proportions, as in the likelihood; `fish` has the whole fish of the residual.
* An index with several versions of catchability is several datasets in the summary and the plots, `CPUE cpue (cpue_2001)`, as in `opal_data_weights()`.
* Rounding, weights and samples below one fish: as decided for #300.

### NEWS entry

Goes under `# opal 0.2.9002 (development version)`:

> - `opal_osa()`, `plot_osa_residuals()` and `plot_osa_sdnr()` work on models set up with `engine = "event_walk"`. The table of residuals has a row for every observation in the data, with the reason where there is no residual. Models with random effects get fast residuals at one draw of the random effects; `method = "one_step"` gives the exact ones, which are the recommended last step because the fast ones can hide a slow change in an index. `types`, `fleets` and `years` calculate a part, and nothing is started that is expected to take longer than `max_hours`. With `directory` a long calculation can be stopped and continued (#312, #415).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

No fit changes, and the residuals of the 0.2.0 engine do not change.

## How it was checked

* **By hand:** with the stock known and catchability averaged, the residuals of an index are those of a normal distribution whose mean is the weighted mean of the values before; also with a prior, and with two catchabilities of which the second starts later.
* **Against the 0.2.0 engine:** index residuals and predicted proportions of Opakapaka at the same estimates (1e-8); with random recruitment index and composition residuals of a small model (test: 1e-4; the largest index difference was 5e-6).
* **On simulated data where the model is true** (8 years, one index, two fleets, random recruitment, averaged catchability; true fixed effects), 245 data sets:

| Residuals | Number | Mean | SD | Beyond 1.96 |
|---|---|---|---|---|
| Index, catchability averaged | 1,715 | 0.03 | 1.01 | 5.7% |
| Index, catchability known | 1,960 | 0.01 | 1.01 | 4.9% |
| Multinomial, 20 fish | 23,680 | 0.01 | 1.00 | 4.9% |
| Dirichlet-multinomial, 20 fish | 7,675 | 0.01 | 0.99 | 4.6% |

  A standard normal has 0, 1 and 5.0%.
* **Several recruitment deviations** (two or three, against exact integration, with strong outliers and weak year classes): none of about 5,800 composition residuals was off by more than 0.14. Starting the calculation from other values, tried as a check, does not find wrong residuals, so there is no such check; the help says what is known.
* **Fast against exact residuals**, 12 years, one index, one fleet, true fixed effects; share of data sets (%) in which a 5% test finds something:

| True data | SDNR of the index, fast / exact | SDNR of the compositions, fast / exact | Sets |
|---|---|---|---|
| the model is true | 7.0 / 5.5 | 6.0 / 5.0 | 200 |
| index error twice as large | 83 / 91 | 7 / 1 | 100 |
| overdispersed compositions | 5 / 3 | 82 / 84 | 100 |
| catchability grows 6% a year | **14 / 65** | 5 / 6 | 100 |

* **The draw:** mean and SD of an averaged catchability are those worked out by hand; the index SDNR of Opakapaka over 140 draws is 0.335, with 15,000 draws weighted by the model 0.32.
* **The sampler** is scaled by the variance that opal calculates at the most likely random effects. A sparse form of it, tried on Opakapaka, IO yellowfin and WCPO bigeye, saves nothing: recruitment in all years is tied together by the data, and 97 to 99% of the elements of the precision are not 0.
* **Summary:** the mean of the residuals with the limit that chance allows, for an index also of its last 20 years. In simulations with catchability that grows by 2% a year over 40 years, the mean of the exact residuals of the last 20 years showed it in all of 51 data sets, the SDNR in 55%, the mean of the fast ones in 24%.
* **Stopped and continued:** Opakapaka, killed after 100 s, gives the numbers of an undisturbed run within 2e-11; a small model, killed after 6 files of which one was then cut short, identical ones. The reviewer killed runs at three other moments: identical.
* Whole suite at 981e3201, with `dev` a6ab1d57, #361, #453, #454 and part 1 of #311 merged in: 241 files, no failed check but one that took `opal_osa()` as its example of a function that the new engine refuses. It has another example in f07dfe6e, where its file passes again; that commit changes one line of a test. 59,429 checks in all; one error in `test-mcmc-processes-v7.R`, which needs the installed package and then passes its 48 checks. (One of 14 installed runs had one failure that could not be reproduced.) `R CMD check` without tests, vignettes and manual: 2 NOTEs, neither about this code.
* Mistakes on purpose: 14 in the exact part, 7 in the fast one, 25 in the checkpoints and later fixes, and 33 by the reviewer. Those that went unnoticed at first have a test now, but for four that change no number: a wrong scale for the sampler, which only makes it slower, two checks of the files that the key makes unnecessary, and a file written in place instead of renamed.

## Not in this pull request

Mean size, `opal_msy()`, `plot_prior_posterior()` and the selectivity messages (#390): the rest of #312.

## What could go wrong

* The fast residuals, the default, can hide a slow change in an index. The message of every call and the help say so and give the call for the exact ones.
* Another `seed` gives other fast residuals.

No vignette changes.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without tests, vignettes and manual, the tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2GkGazF6ojDRRQzUqS
