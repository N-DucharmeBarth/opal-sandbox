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
