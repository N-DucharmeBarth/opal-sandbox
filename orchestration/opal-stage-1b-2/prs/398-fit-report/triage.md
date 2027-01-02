# Rulings on the review of 5f045423 (`review.md`), 2027-01-02

| Finding | Ruling |
| --- | --- |
| 1 `start` after `opal_fit(x, start = )` | Show where the fit began |
| 2 Hessian not positive definite | Name the parameters that the fit stores |
| 3 uncertain selectivity is silent | The reviewer's rule for locations and shares; test that good fits (Opakapaka, io_yft) stay at "None", or say which are named and why |
| 4 share of the objective | Off the page |
| 5 errors that no test notices | A test for each |
| Reader: 48 lines of selectivity | One line for each fleet's curve off the page by default, with the number of estimates and how many need attention; `selectivity = TRUE` shows them. What needs attention is always named |
| Reader: fixed steepness, M, sigma_r | On the page, marked "fixed" *(proposed)* |
| Reader: how well the data are fitted | One line for each index and fleet *(proposed)*: number of observations, for an index the SD of the standardised residuals (near 1 is right) and the estimated extra SD, for compositions the variance of the standardised mean sizes (Francis) and theta; from `get_index_fit()` and `get_mean_size_fit(by = "fleet")`. It points to the plots |
| Size of the stock | **Decided by the project lead, 2027-01-02: not on the page.** Its last line names `get_ssb()` |
