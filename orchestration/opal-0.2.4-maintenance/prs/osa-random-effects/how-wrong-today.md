# How wrong `opal_osa()` is in 0.2.0 to 0.2.3 for fits with random effects

For #393, NEWS and the PR text. Through `opal_osa()` at a582724a; 12 samples per case; exhausted bins left out; "outside" is more than 0.001 in probability outside the exact range. With the fix every case has 0 blank and 0 outside.

| Likelihood | Cases | Residuals | Blank | Outside |
| --- | --- | --- | --- | --- |
| Dirichlet-multinomial | 4 (8 or 15 bins, 30 to 200 fish) | 454 | 0 | 344 (76%) |
| Dirichlet | 4 (8 or 15 bins) | 504 | 20 | 460 (91%) |
| multinomial, whole counts | 4 | 476 | 0 | 19 (4%) |
| multinomial, fractional counts | 4 | 476 | 20 | 182 (38%) |

The first table (7 of 336 for the Dirichlet-multinomial) came from samples with many fish in the last bin. In the old code the calculation never looks further above a count than the number of fish in the last bin, and real compositions have few or none there. The blank values in the issue (11 and 19) come from a bare call without random effects, which opal never makes.
