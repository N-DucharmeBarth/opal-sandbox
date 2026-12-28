From the audit of recorded follow-ups (2026-12-23), three points for this issue:

* **`opal_data_weights()` refuses fits with random effects.** It is the check of the default Dirichlet-multinomial weighting, so it should work for random-recruitment fits too.
* **`opal_compare()` and `opal_multistart()` show the raw gradient**, so a good fit at a bound shows, for example, 1.4 beside a passed check. Show the gradient that decides, as `opal_check()` and `opal_profile()` do, and say when a fit converged at bounds.
* **One-step-ahead residuals of samples with a very small effective size** are lost when the size rounds to 0 (ENGINE-SPEC section 13.2). To settle here, together with #363.
