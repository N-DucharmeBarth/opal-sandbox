**Correction to the yellowfin result for `"ss3"`.** The table above gives an error of about -15% for the Stock Synthesis weighting on Indian Ocean yellowfin (true `sigma_r` 0.6). That is an error of the study's own code, not of the method.

The yellowfin model fixes all 28 initial-age deviations at 0. opal's penalty counts `log(sigma_r)` for them too. The study took these terms out for the estimated deviations only, so the 28 stayed in the weight. Stock Synthesis has no such terms, because deviations that do not exist are not in its penalty.

| Data set 3 | `sigma_r` |
| --- | --- |
| The study | 0.530 |
| Calculated again with the 28 terms put back | 0.528 |
| Without them, as in Stock Synthesis | 0.609 |

Over the first six yellowfin data sets the error with the correct weight is -2.6% (standard error 1.8). The opakapaka results are not affected: that model fixes no deviations.
