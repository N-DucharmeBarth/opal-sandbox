# Review of #398: `opal_estimates()` and `opal_fit_summary()` (`tmp-311-fit-report` 5f045423 against 9c628ef0)

**Verdict: the numbers of both are right but for one column. Nothing blocks. The weak part is "Parameters that need attention": it is never loud on the good fits that
I tried, but silent in three cases where it should speak.**

## Should fix

**1. `start` is not where the fit started** when `opal_fit(x, start = )` was used. The column has the starting values of the object; the help says "the value that the fit
started from".

```r
y <- s301_object(s301_config(estimate = c("B0", "catchability"))); p <- opal_rtmb(y)$par
w <- opal_fit(y, start = p + c(0.5, 0.2)); opal_estimates(w, sdreport = FALSE)$start   # 660, 1; the fit started at 1088, 1.22
```

Keep the start in the fit, or say "the starting value of the model (not that of `start =`)".

**2. "None" where the stored check knows the parameter.** A Hessian that is not positive definite leaves every standard error `NA`, so "no standard error although others have
one" is never true, and the list stays empty but for curves that leave the grid. The fit has the answer: `x$fit$estimability$implicated_parameters` (here `"par_sel"`, one combination
that cannot be estimated). Tried with an estimated selectivity that the data do not see (survey `a50`, bounds -40 to 9): the rules for single estimates gave nothing;
only the text on the grid appeared. Name these parameters. Until then do not print "None" below a failed check: "None found; see Convergence".

**3. Very uncertain selectivity is not named.** The rule needs a lower bound of 0 or more, and locations (`l50`, `peak`) have one of -129 cm. With a standard error of 500 cm for
`fleet_1:l50` of Opakapaka the list is empty. Shares are left out on purpose, but one whose standard error is as large as the whole range says nothing either (0.6 for
`fleet_3:end`, silent). Rule that fits both *(proposal)*: a location is very uncertain when its standard error is above a quarter of the length (or age) grid, a share when it is above 0.3,
about that of a uniform value between 0 and 1 (0.29). Neither names anything on Opakapaka; on `io_yft` the share rule names `fleet_09:plateau_fraction` (0.47, standard error 0.48).

**4. `share` of the objective on the page means nothing when terms are negative,** and index terms mostly are. A small model with a good index: index 210.1%, recruitment -110.1%. Opakapaka:
index -5.6%. `opal_data_weights()` has had this for long, but this is the first page that a user reads. Leave the column out of the page.

**5. Eight deliberate errors, six not noticed** by the two new test files:
* random effects not looked at for attention;
* a Hessian that is not positive definite printed as positive definite;
* "and n more" missing after ten parameters;
* standard error of the stock taken from the first step;
* wrong total under the objective;
* gradient given to the rows in their own order and not by the engine's (the two orders are the same in these models, so a model is needed in which they differ).

Noticed: stock of the first step, the reason of a failed check.

## As an assessment scientist reads it

* **It is not one page for a real model.** `io_yft`: 102 lines, 48 of them selectivity, with bounds such as -292 to 507 cm and 3,584,912,846. Opakapaka fits. Options: on the page no selectivity unless
  asked for (as the deviations; it is best seen in a plot), or no bounds on the page, since an estimate at one is marked. I would do the first.
* **What was assumed is missing.** "24 fixed" says nothing of steepness, natural mortality and sigma_r, which is what a reader asks first. One line with these three, when they are single values.
* **Nothing says how well the data are fitted.** One line for each index (SD of the standardised residuals) and fleet (`variance` of `get_mean_size_fit(by = "fleet")`, which is there
  since eb6e8643) would be the most useful addition. If not now, a line that names the plots: the help does, the page does not.
* **Size of the stock:** with the project lead. If it stays, its place at the end is right. A spawning output of 583 with a standard error of 754 is shown without remark.

## Nits

* `very uncertain: 1.69e+03, standard error 2.52e+03` beside 1,692 and 2,522 in the table.
* "1 parameter": "All 2 standard errors are NA" and the like come from `opal_estimates()` and are long for a page; the first sentence would do.
* `-0.0%` for terms of 0.
* A configured model on 0.2.0's engine prints "last step", although the page has its years in the second line; its dynamic depletion is left out.
* Without a configuration the count of fixed parameters holds the unused places of `par_sel` (32 and not 24 for Opakapaka).

## Checked and right

* **Every element once:** Opakapaka on both engines (159 elements: 127 estimated, 32 fixed), shared and fixed deviations (29 elements, 28 rows, one in `shared`), random effects (2, 5 and 22). No label twice.
* **Against the engine:** estimates and starts of all logged parameters, gradient by name at a point away from the optimum, number of estimates, estimates between their bounds.
* **The two engines agree** on all 159 rows of Opakapaka: labels, estimates 7e-14, standard errors 2e-14, bounds equal.
* **Bad fits:** at a bound, stopped early (each parameter with its gradient, also deviations that are not in the table), theta without an optimum, without check, without standard errors: said, with the reason.
* **Good fits:** Opakapaka (both engines) and `io_yft` (310 estimates): "None". 5 s for the page of `io_yft` with standard errors.
* **Stock:** equal to `get_ssb()` and, with its standard errors, to `opal_derived(x, "outputs")`.
* The two test files pass (296 checks).

**Not checked:** the whole suite, R CMD check, the article, the removal of `get_par_table()` in the documents.

# Check of the fixes (30ad1c9d)

**My five points are fixed, the new lines on the fit to the data are right, and both articles run. One new point should be fixed before the pull request (A), one is a proposal (B).**

**A. An unchecked fit with an estimate on its bound: nobody says so.** With `opal_fit(check = FALSE)` and no standard errors, `at_bound` is `NA`, although the gradient is there and the same table uses it to
judge that the estimate is held (`gradient_ok` `TRUE` with a gradient of 0.94). The table has no mark. The page says "None found; see Convergence", and there "Check: not run". Its sentence "estimates at a
bound are not known here" comes only when no gradient is known.

```r
cfg <- s301_config(estimate = c("B0", "catchability")); cfg$parameters$lower[cfg$parameters$parameter == "B0"] <- 650
x <- opal_fit(s301_object(cfg), check = FALSE)
opal_estimates(x, sdreport = FALSE)      # B0 650, lower 650, no note
opal_fit_summary(x, se = FALSE)          # None found
```

It shows in `bet.qmd`: `par_sel[31]` is -2.62 with a lower bound of -2.62, without a note; `get_par_table()` marked such a value "LO". Take `at_bound` from the gradient that the table has, or keep the sentence
"not known" whenever `at_bound` is `NA`.

**B. One estimate at a bound hides the uncertain ones.** The default `io_yft` model (`io_yft_part1_direct_config()`, 308 estimates) has `fishing_ps_4:length_comp_theta` at its upper bound, so there is no standard error at all and the page
names two: that theta, and `fishing_ll_2:l95_minus_l50`, which reaches 95% above the grid. Both are right. With that theta fixed at its bound and fitted again it names seven:

| Named | Estimate, standard error |
|---|---|
| theta of `fishing_other_1`, `fishing_trol_1` | 1,647, 1,770; 7.19, 8.52 |
| `l95_minus_l50` of `fishing_gi_1`, `fishing_ll_3`, `fishing_trol_1`, `fishing_trol_2` | 4.6, 5.5; 6.2, 12.0; 2.4, 3.2; 9.5, 16.1 |
| `fishing_ll_2:l95_minus_l50` | leaves the grid |

These are the right ones: the same as my own list of standard error over estimate above 1. No location is above a quarter of the grid (largest: 27.8 cm). Proposal: below the list, when there are no
standard errors, "Uncertain parameters cannot be named without standard errors".

**Checked**
* `start`: 1088 and 1.22 after `start =`; the estimate before for a fit that goes on.
* A Hessian that is not positive definite: `srv:a50` is named. `l50` with a standard error of 500 cm and a share with 0.6: named. Opakapaka: "None".
* Fit to the data, default `io_yft` with the theta fixed: SD of the index residuals 0.778 by hand and on the page; variance and number of samples of every fleet equal to `get_mean_size_fit()`, by sample and by fleet.
  Opakapaka: both engines equal. An index of weight 0 is marked as not fitted. Not tried: an index with an estimated extra SD (my small model for it did not fit).
* The six errors that went unnoticed are noticed now. The two test files pass (355 checks).
* **Articles,** all chunks run one after the other in R as extracted by knitr (not rendered): `opakapaka.qmd` and `bet.qmd` without an error, the tables of `opal_estimates()` are made (four in the first, one in the second).
  No text or code of theirs uses the old table any more.

**Not checked:** the whole suite, R CMD check, the article `io-yft-new-interface.qmd`.

# Second look (14fd1406)

**A and B are fixed, and the page without the size of the stock is right. Nothing to fix.**
* A: the unchecked fit with `B0` on its bound has "AT A BOUND" in the table and "B0: at a bound" on the page.
* B: the page says that an estimate at its bound takes away all standard errors, and what to do.
* The page ends with the name of the function for the size of the stock. Opakapaka: "None". `io_yft` as imported: 78 lines, and one parameter named, `fleet_09:plateau_fraction` (0.474, standard error 0.476), rightly.
* The sentence on values near, above and below 1 is plain, and the help says that these are no test.
* The two test files pass (365 checks). Not checked: the whole suite, R CMD check, the article.
