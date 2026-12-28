# Gemini review of #393 (6d0d2710): triage, 2026-12-24

**Overtaken (0.2.4 orchestrator, 2026-12-24):** `method = "cdf"` is not used for the index residuals; it gives wrong ordinary residuals where the index error is small next to the random effect (`check-cdf-ordinary.R`).

The follow-up branch `tmp-024-osa-index` (1076f05f) was not in the review. All findings accepted.

| Finding | Verdict |
| --- | --- |
| 1 a bin that holds as many fish as the largest sample gets a wrong finite value (`range = c(0, largest)`) | **must fix**; still in 1076f05f (`walk()`). One step past the largest count, as proposed. Then look for the same fault at the other ends: count 0, smallest samples, the shorter sums of the follow-up. Tests: all samples of one fish; all of equal size with one bin holding all; every count from 0 to n of a small sample against the exact range, for each likelihood. That last test would have found it |
| 2 `opal_osa()` stops with an error when every residual of a stream fails | must fix, for compositions and indices |
| 3 help: tails and time of the Dirichlet | accept, for the final behaviour of the follow-up |
| 4 two changes that no test notices (rounding of .5, order of the bins) | accept, both tests |
| 5, 6, 7 | accept |
| Index residuals | **use `method = "cdf"`**. Checked here (`check-cdf-method.R`): exact to -30 and to about +7.5, blank from about +8.2; Gemini: 16 times faster than today. Above +7 (or where it is blank) use the follow-up's recomputation, exact to about 20, then "extreme outlier". Compare the two where both work (3 to 7). Ordinary residuals change by about 2e-4 (two Laplace approximations): NEWS says that index residuals of such fits change too |
| Question 1, the Dirichlet's unused `mean` integral, or `cdf` with a beta | not in 0.2.4 unless it is a few lines and exact; noted for #300 |
| Question 2, times | the help gives the measured times: 2.6 to 3.6 times with 120 fish per sample, 9 or more for the Dirichlet |
| Question 3 | nothing to do; the limit stays noted for #300 |

Gemini ran RTMB 3.0 and TMB 1.9.27, not the versions of `renv.lock`: our own checks run with the locked ones.
