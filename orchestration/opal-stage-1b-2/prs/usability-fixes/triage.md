# Rulings on the review of c109e983 (`review.md`), 2027-01-01

| Finding | Ruling |
| --- | --- |
| 1 time of the steps | In the help and the draft with numbers, and `fit_args = list(newton_steps = 0)` for long profiles, grids and starts. The message of a fit gives the time when it was above 5 s |
| 2 readable posterior with dt = 0.25 | Test |
| Design: an optimiser that did not converge | No automatic steps after the iteration or evaluation limit: the fit is not finished, the check fails all the same, and the message says to go on with `opal_fit(fit)` or more iterations. Other messages of the optimiser, such as "false convergence": steps, because there they help *(proposed)* |
| Nits | All; `opal_build(cfg)`, `opal_check(cfg)`, `opal_mcmc(cfg)` get the same clear message |
