opal_osa(): the residual table's `include` is TRUE for composition bins that have no residual


Found while replicating the IO yellowfin fits (#320), opal upstream `dev` 12864ad, R 4.6.2.

## What happens

`opal_derived(opal_osa(fit))$residuals` has an `include` column and a `reason` column. For the stored IO yellowfin C2 fit (`io-yft-workflow-fit.rds`, 20 fleets, multinomial length compositions), 18,659 of the 43,446 composition rows have `residual = NA` and `include = TRUE`: 17,545 with `reason = "exhausted counts"` and 1,114 with `reason = "constrained final bin"`. No row has `include = FALSE`. The same holds for the AGE-SF fit (18,965 of 45,224 rows).

`?opal_osa` says that fisheries, zero lambdas, zero sample sizes, exhausted counts and numerical failures "remain in the table with explicit exclusion reasons". A user who filters on `include` to count or plot the residuals gets 18,659 NAs, and has to filter on `is.finite(residual)` or `reason == ""` instead. The `excluded` column of the SDNR summary does count them (for example 126 of 147 for dataset LF 1 of C2), so the two disagree.

## Repro

```r
library(opal)
x <- opal_read("case-studies/io-yft/vignettes/data/io-yft-workflow-fit.rds")   # sandbox repository
r <- opal_derived(opal_osa(x))$residuals
table(include = r$include, finite = is.finite(r$residual), reason = r$reason)
```

## Suggested fix

Either set `include = FALSE` where a bin has no residual (and keep `reason`), or document that `include` is the row-level likelihood inclusion and `reason` the per-bin exclusion; say which column to filter on. Add a test that `include` implies a finite residual, or the documented alternative.
