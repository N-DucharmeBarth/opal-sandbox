# `plot_prior_posterior()` (#312), notes

* `prior-posterior.png`: Opakapaka, imported, penalised fit, 1,000 draws (2 chains of 500 after 300 to adapt, seed 1). A short run to show the plot, not a result: 45 divergences, R-hat up to 1.025, and `opal_check()` of the fit failed on the gradient (above 0.001). It is not in the pull request, where a relative link does not work.
* From the review (d. 2027-01-02): all names of a shared value, the integral of weighted priors, the two missing tests. The whole suite follows with the next merge of `dev`.
* opal takes a Student prior only for parameters that are estimated as they are. Few are, so weight 0.25 or less is rare; the test puts such a prior in by hand.
