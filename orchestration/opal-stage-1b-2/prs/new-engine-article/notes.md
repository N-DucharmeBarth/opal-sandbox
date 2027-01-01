# Article on the new engine: notes

Branch `tmp-new-engine-article` on the fork: the articles on a merge of `dev` 09672bb7 with `301-import` d74459b3, `tmp-usability-fixes` c109e983, `profile-plot-components` d8937e57 and `mcmc-check-standards` ebfb6da6.

Conflicts in the merge: `R/opal-object.R` and its help (the print of an object: the line of the forms from the import and the gradient and Newton lines from the usability fixes, all kept) and three rows of `dev/CONFIG-SPEC.md`. **`301-import` and `tmp-usability-fixes` will conflict there when they are merged into `dev` too.**

The branch has merge commits, so do not rebase it. When all are merged, start from `dev` and take the files of the articles:

```
git checkout -b new-engine-articles upstream/dev
git checkout origin/tmp-new-engine-article -- _pkgdown.yml vignettes data-raw/generate-new-engine-cache.R inst/extdata/new_engine_cache.rds
git diff --cached --stat
```

Look at the last line first: another pull request may have changed a vignette meanwhile (`assessment-tools.qmd` has changes of the profile plots).

## What depends on what

| Part | Needs |
|---|---|
| Profile by component and by fleet | `profile-plot-components` |
| Limit of 400, check of spawning biomass and depletion, the three numbers in the print | `mcmc-check-standards` |
| Import of the quickstart model | `opal_from_legacy()` of `dev`; nothing that only 448 adds |

Text to edit by hand when they merge: #361 (`opal_bias_adjust()`: the paragraph after the first fit, "Does the sampler agree", and the table), #302 (`opal_catchability()`, the table and the index plot), #311 (index and length plots). The sentence on defaults "before 0.3.0" says "when the new engine becomes the default", without a date.

## Checked

* Rendered with Quarto against the merge: 82 to 98 s on four cores, before trimming up to 110 s. The site's computer may be slower; the longest chunks are the profile (17 s), the check of the draws (15 s) and the fits on both engines (12 s).
* The six figures looked at, and the page at 1200 and 390 pixels. At 390 the long lines of code and some tables scroll inside their own box; the labels of the profile plots are small.
* `quickstart.qmd` and `projections.qmd` rendered with their note. The other six were not rendered; the same five lines were added to each.
* Not run: `R CMD check`, the test suite, the whole pkgdown site. The article has no test file of its own; it stops when its statements no longer hold.
* MCMC: 4 chains, 1000 + 500: smallest effective sample size 723, largest R-hat 1.008, no divergence, 220 s. R-hat is close to its limit of 1.01, so another computer may need a longer warm-up when the cache is made again.
* The line with `RENV_CONFIG_AUTOLOADER_ENABLED` was added to the script after the sampling run, and the value for the average selectivity was added to the cache with the script's code, without sampling again. The script as it stands has not been run from start to end.

`new-engine.html` here has smaller figures (72 dpi) than the site will have.

## B0 on the two engines

`b0-rules.R` (with `b0-model.R`) switches one rule at a time and refits. Its model has 44 age classes and SS3's maturity vector, the article's has 35 and a logistic maturity; B0 is the same to the tonne. All fits: gradient below 2e-11, nothing at a bound, Hessian positive definite.

| Model | B0 (t) | Objective |
|---|---|---|
| New engine | 4558.70 | 1676.44 |
| only: average selectivity within an age | 4217.14 | 1762.42 |
| only: prior of the mirrored curve counted again | 4558.14 | 1686.36 |
| only: constant added to numbers | 4527.24 | 1682.87 |
| only: lengths weighted by catch | 4558.70 | 1676.44 |
| only: all classes spawn | 4558.70 | 1676.44 |
| only: penalty reads the sum of rates | 4558.70 | 1676.44 |
| only: length-grid tails accumulated | 4558.67 | 1676.36 |
| all but the tails | 4217.67 | 1779.29 |
| Engine of 0.2.0 | 4217.67 | 1779.29 |

With all switched the objectives agree to 4e-6 at both optima, so no other rule differs. Nine starts on each engine (jitter 0.3) end at the same optimum.

## Spawning biomass against SS3's (`opaka_truth`), 1949-2023

`ssb-against-ss3.R`. Ratio: mean of opal's spawning biomass over SS3's. Trend: root mean square of the log difference, each series relative to 1950.

| Model | Ratio, operating model | Trend | Ratio, estimation model | Trend |
|---|---|---|---|---|
| Article's model, new rule (new engine) | 1.06 | 0.030 | 1.15 | 0.032 |
| Article's model, average selectivity (0.2.0) | 0.98 | 0.032 | 1.06 | 0.033 |
| Quickstart model, new rule | 1.05 | 0.028 | 1.14 | 0.029 |
| Quickstart model, average selectivity | 0.97 | 0.030 | 1.05 | 0.031 |

The new rule is **not closer in level**, and hardly differs in trend. It fits the data better (objective 97 lower in the quickstart model, 86 in the article's), but these data do not show that it gives a better biomass:

* It is one simulated data set. The standard error of spawning biomass is 4 to 6%, as large as the distance; the operating model is within two standard errors of the new engine's fit in 74 of 75 years.
* `dev/vignettes/opakapaka.qmd` says that SS3's estimation model has growth platoons, which opal has not, and that the model without platoons is the one to compare with. That element, `opaka_truth$em_no_platoon`, is an empty list in the package, although its help describes two tables. The same article says that opal (an earlier version, with the average selectivity) lies 10 to 20% below that model; the new rule raises biomass by about 8%, so it would be closer. Not checked: the series is missing.
* Whether SS3's spawning biomass has the same definition (sex, fecundity) was not checked; its files are not in the package.

So the article shows no comparison and gives no such reason. "Like SS3" is out of its paragraph on the rule.

## After `tmp-usability-fixes`

The branch did not exist on 2027-01-01. `new-engine.qmd` has comments `USABILITY-FIXES` at every place to change, with the text to put in. Until then the calls keep `newton_steps`, without which the profile fails its checks. `opal_derived(fit, "outputs")` needs no change, because the article adds rows to `outputs` before the fit; random deviations are not in the article.

## After the readability review (`triage.md`)

All rulings done. What differs from the review's wording:

* "For MCMC the model as it is, without such an adjustment, is the right one" would be wrong: the model has an adjustment of 1, the full one. The text says that the sampler uses the model as it is, which is right for MCMC.
* Wrapping is done by a line of CSS in the article, so that it works on the pkgdown page too, whatever that does with Quarto's `code-overflow`. Not seen on a pkgdown page: the R package `quarto` is not installed here.
* The note at the top of the other articles does not say "what it shows stays valid": numbers under the default preset will change.
* "Fifteen minutes of reading" is left out: nobody has measured it.
* The first length rows shown are ones with fish; the very first have counts of 1e-169.
* `setting(cfg, "preset", "default")` refuses to turn an imported model into one with the new rules, so the second article uses the first one's model again.

Checked at 2db85da5: both pages looked at, 1200 pixels and partly 390; links between the articles followed. The script of the cache ran from start to end and gave identical draws; it runs once more, because names of chunks changed. All older articles rendered with the first wording of their note but `io-yft-new-interface`, still running (longest: `assessment-tools`, 407 s while four other jobs ran). Tests that read articles, extended: `test-io-yft-new-interface-part1.R` 26 passed, 0 failed; the other three running. `pkgdown::check_pkgdown()` cannot run without the package `quarto`; every article is in the index of `_pkgdown.yml`, compared by hand.

## After the reviewer's check (`review-check.md`)

All five points done: the code that fills the tables, the summary of the configuration and the code of the status figure and table are folded (3,390 words, 13,450 pixels; before 3,860 and 15,000); the fold of the index figure says that later steps need it; "How to move" starts from `imported$data`; the two wordings; no visible code line over 80 characters.

* The script of the cache ran from start to end in its final form (9 minutes): the same file, byte for byte.
* All eight older articles render. `io-yft-new-interface` took 21 minutes beside four other jobs; its time alone was not measured.

## On the usability fixes

All marks are resolved. opal takes the last Newton steps itself; `newton_steps = 5` is left in the second article, for the imported model on both engines, which is compared to the last digit, and for the engine of 0.2.0. `opal_derived(x, "outputs")` calculates what is missing, B0 of the posterior comes from its table `parameters`, random deviations have their call, and `adapt_delta` is a direct argument again (tested: it changes the step size now).

Rendered alone on four cores: 59 s and 25 s. The cache was made again with this code (under 5 minutes): smallest effective sample size 723, largest R-hat 1.008, no divergence. Not run yet: `R CMD check` and the test suite on this merge.
