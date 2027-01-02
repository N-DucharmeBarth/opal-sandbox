# Notes: a likelihood for each fleet

Branch `likelihood-per-fleet` (fork: `tmp-likelihood-per-fleet`), on `usability-fixes` e12fc932. Head b9128926. Brief: `brief.md` on the orchestrator's branch.

* **What refused:** `.opal_setup_check_likelihood_values()`, now for 0.2.0's engine only. The two places in `R/opal-legacy.R` belong to the adapter to 0.2.0's data,
  so they stay, with the same new text.
* **What assumed one value:** `init_from()` read one distribution for all thetas of a fit, and the texts on a missing theta and on one at its bound.
* **What did not:** records, constants, terms, residuals, simulation, `opal_data_weights()` and `opal_compare()` work by sample; the identity has the configuration.
* **Test of the sum** (`test-likelihood-per-fleet-v7.R`), default and legacy preset, each of the four options and each distribution: the terms of a fleet are
  identical to those of the model in which all fleets have its option. Objective and gradient are those of the plain model with the term of this fleet exchanged
  (1e-10 and 1e-8).
* **Weight compositions** have the same code, but no test of a mixed model of their own.
* **Not changed:** the distribution is for a fleet and a component, not for a year or a sex.

## Checks

* **Whole suite** of 188ec099 (usability fixes at 984f5dd0): 225 files, 56,941 checks, 0 failures, 42 skipped; the library was the same as the head's code. After the merge of
  e12fc932, head b9128926, nine files concerned: 0 failures. `R CMD check` of b9128926 without vignettes and tests: 0 errors, 0 warnings, 2 known notes. Extended tests and articles not run.
* **Mistakes on purpose:** 10, 9 noticed. The other one takes the check of 0.2.0's engine out of `opal_setup()`; its adapter then refuses with the same text, so a user sees no difference.
* **Test changed:** `test-opal-setup-gaps.R` (the advice on a missing theta is for that fleet only on the new engine) and a text in `test-opal-setup.R`.

## After the review (commit f964bfdf)

* **Shared theta:** `setup_share_conflict` for estimated rows with one label whose fleets in use have the Dirichlet and the Dirichlet-multinomial. Held rows pass, as each keeps its own value.
* **`opal_compare()`:** the message has "length composition of 'b'", also for an index; the column `differs` keeps the terms only, so that code that reads it stays right.
* **Weights:** the test of the options for `"weight_composition"`, with lengths of the same fleets left alone.
* **Example of the brief** (quickstart Opakapaka, `fleet_1` Dirichlet-multinomial, `fleet_3` multinomial, fitted): it is the model of three tests, `fleet_mixed_fit()`, imported and not from plain tables.
* The two nits that are as before stay: a theta row left by an edit by hand, and a theta carried over between the two Dirichlet distributions as a start.

**Checks of f964bfdf** (pushed as `tmp-likelihood-per-fleet` and `likelihood-per-fleet`): whole suite 225 files, 57,005 checks, 0 failures, 42 skipped; the library was the same as the head's code.
`R CMD check` without vignettes and tests: 0 errors, 0 warnings, 2 known notes. Extended tests not run on it.

## On top of the profile plots (`tmp-plots-next` 57dae767), head 4ab1481d on `tmp-likelihood-per-fleet`

* **Conflict** only in the row `setup_share_conflict` of `dev/CONFIG-SPEC.md`: the cases of #361 and of this branch are both there.
* **New test:** a profile by fleet of the mixed Opakapaka model has each fleet's term as `opal_data_weights()` gives it.
* **Checks:** whole suite 237 files, 58,905 checks, 0 failures, 42 skipped; `R CMD check` without vignettes and tests: 0 errors, 0 warnings, 2 known notes. Extended tests not run.
* `likelihood-per-fleet` is still at f964bfdf; move it when the pull request opens.

## On top of all open pull requests (`tmp-all-open` 624fa32a), head 251fac72 on `tmp-likelihood-per-fleet`

* **Conflict** in `dev/CONFIG-SPEC.md` only: `converged_at_bounds` and `posterior_at_bounds` as here, `composition_argument` as in #311.
* **New code of the chain with a mixed model** (#311, #312): `opal_osa()`, `get_mean_size_fit()` and `get_composition_fit()` take the distribution of each sample. New test: for each fleet they
  give what the model in which all fleets have that distribution gives, at the same parameters.
* **Test changed:** `plot_cpue()` runs on the new engine now (#311), so the example of a refused function is `opal_project()`.
* **Checks:** whole suite 245 files, 59,841 checks, 0 failures, 42 skipped; `R CMD check` without vignettes and tests: 0 errors, 0 warnings, 2 known notes. Extended tests and articles not run.

## Two points of Copilot's reviews of 459 and 460

* **`sigma_r` as a random effect** (4801aaff): `.opal_engine_terms()` took `exp(log_sigma_r)` before it was drawn. It stopped also with deviations that are not random. Now the other random effects are drawn
  first. 2,000 simulations: log `sigma_r` has mean log(0.5) and SD 0.40 as its prior, and the SD of the deviations follows it. The same seed gives the same draws as before without other random effects;
  with others (`B0`, say) it gives other ones, as the order changed. `opal_osa()` worked before and after, `"draw"` and `"one_step"`.
* **Advice for `theta` at its bound:** the wording that was proposed, "as good as a multinomial", does not hold for the likelihood. At theta = 8103 the variance is that of a multinomial to within 0.02%, but for
  fleet_1 of Opakapaka (75 samples, at the estimates of the multinomial) the negative log-likelihood is 16 units below that of the multinomial, and still 2 below at theta = 8e8: fish in bins with almost no
  expected share cost less. So the text speaks of the variance only, and calls an optimum further up possible. `opal_profile()` refuses values above the bound, so the bound comes first. All three calls were
  run as the message gives them, on samples equal to their expectation, where theta goes to its bound.
* **Checks of 3fbe208f:** whole suite 245 files, 59,851 checks, 1 failure, 42 skipped; `R CMD check` without vignettes and tests: 0 errors, 0 warnings, 2 known notes. The failure is
  `test-osa-v7.R:547` (#312), "the time of a residual is measured": the difference of two measured times (2.3 s and 0.7 s when idle) was not above 0, with `R CMD check` running beside the suite. The
  file passes alone. Two tries with other load did not give the failure again, so the stall itself was not seen. It can happen on GitHub too, rarely.
