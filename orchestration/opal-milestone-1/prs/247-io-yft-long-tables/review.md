# Review: opal `247-io-yft-long-tables` @ b0473bf (base upstream/dev 1295532), issue #247

Result: **0 blocking, 1 should-fix, 4 nits, 4 design questions.** Pre-PR reviewer; report only, nothing pushed to the fork.

## Blocking
None.

## Should-fix
1. **Catch unit `"1000s"` is not supported by the SS3 source** (`data-raw/generate-io-yft-obs.R` fleets block; `R/data-io-yft.R` Fleets paragraph). `data.ss_new` says only `2 #_units of catch: 1=bio; 2=num`, and the table header text says "mtons" (a stale label). Nothing in the file, the sandbox converter or the vignettes says thousands of fish. The docs state "in units of `"1000s"` as SS3 reads it (the default `count_units` of the model)", which presents an assumption as a fact. The label changes every biomass the adapter derives (x1000). **Plausible** (checked the source and grepped the sandbox for "thousand"/"1000s": no hit). Fix: either cite where the simulation's catch is in 1000s fish (Goethel et al. 2024 / the operating model), or document it as the package's convention matching `io_yft_data`'s count units, with the SS3 evidence ("numbers, scale not stated"), and say in the script comment that it is a decision.

## Nits
1. `sd_log` is checked only with `expect_equal`'s default tolerance (1.5e-8): a +1e-9 change passes; **verified** (+1e-6 fails). Use `tolerance = 1e-12` as for the other checks.
2. Script: the size-composition block checks method (col 1) and fleet (col 4) but not the season column (col 3 == 1), unlike the length block. Add `all(sf[, 3] == 1)`. Also add a comment for `abs(fields(...))` (SS3's negative first bin -30 stored as lower edge 30; it is in notes.md but not in the script).
3. Provenance: neither the script header nor `@source` gives the sandbox commit of the copied `data.ss_new`. Add the SHA (the lines 1-1775 copy is byte-identical to the case study file at the sandbox head: **verified**, `diff`).
4. The test repeats the calendar (`1952`, `4`) of the script; if the script's `first_year` changed, both would need editing. Fine for a one-off dataset; a comment in the test noting the duplication is enough.

## Design questions (not blocking)
1. **Index units `"numbers"` for a relative index.** The values (28,591-65,148, mean 43,093) are SS3 relative observations, with q free. `opal_data` documents `"numbers"` as "already in the model's units, never converted", which reads as absolute abundance. Is that the intended meaning for an index with a catchability, or should relative indices carry no units? Not ambiguous in this PR's docs ("SS3's relative units (`"numbers"`)"), but the pairing is.
2. **Zero catch dropped.** Zero rows are not stored, so a structural zero (fleet not yet operating: `fishing_ps_4` has 136 rows from 1977) and an observed zero look the same, and `fishing_ll_3`-type fleets with no rows at all stay only in `fleets`. Fine here, but #242's adapter must treat absent rows as zero; worth a sentence in the data docs.
3. **Plus-bin upper edge 205 cm** is the model grid's top, not an observation property (worker flagged for #241/#243). The data table thus carries a model choice; alternative is `NA`/`Inf` if the spec allows.
4. **Survey timing** (SS3 survey timing 0.5 within the step) is not in the tables (`month` is NA, `season` = quarter). Midpoint of the quarter is then a convention of the adapter; one line in the docs.

## Orchestrator decisions
- One index series `llcpue`, quarterly rows, q by quarter as configuration: implemented as decided; test maps quarter to series 16 + s. **Clean.**
- **Per-series mean scaling of CPUE stays out of the data**: correct. The table holds SS3's raw observations; the scaling lives only in the test (`value / mean(value)` by quarter, tolerance 1e-12). The docs say `io_yft_data` "rescales the index and splits it into four quarterly series"; that is the right place, and `sd_log` is unchanged by scaling (checked equal). No change needed; optionally mention that scaling by quarter mean is what the legacy fit used.

## Checks done
- **Data-raw script against `data.ss_new`**: 16 fisheries + `llcpue` (names from line 17); catch 256 steps x 16 fleets, step column and season column asserted; the SS3 step to year/quarter mapping (1952 + (k-1) %/% 4, (k-1) %% 4 + 1) covers 1952-2015; index 176 rows, 44 per quarter, 1972-2015 (first step 81 = 1972 Q1, as documented), fleet 17, SS3 units 0, errtype 0 (lognormal, SE of log: `sd_log` correct); 1114 length samples on 39 bins 10..195 by 5 and 198 (upper = next lower, last 205); `count` = proportion x Nsamp (SS3 data vectors are not proportions: the first row sums to ~800 with Nsamp 5, so renormalising is right); 127 size samples, 14 bins (-30 -> 30, ..., 160), Nsamp column 7. **Clean** apart from the points above.
- **Regeneration**: re-running the script gives an object `identical()` to the committed `data/io_yft_obs.rda`. **Verified.**
- **Test run**: `test-io-yft-obs.R` passes (30 expectations, no warnings), R 4.6.2, opal at b0473bf.
- **Perturbation check** (each perturbation applied to the object alone, test re-run): catch +1e-9 relative: fails; catch moved one quarter: fails; CPUE +1e-10 relative: fails (1e-12 tolerance); `sd_log` +1e-6: fails (+1e-9 passes, nit 1); a nonzero length-composition count +0.1%: fails; +1e-9: fails; whole-sample count x1.01 (lf_n): fails; an index size count +0.1%: fails; a bin edge changed: fails; fleet units changed: fails; index units changed: fails. The test is a real exact comparison with `io_yft_data` and `io_yft_reference`. (A first run that perturbed a zero bin did not fail, as expected; not a defect.)
- **Validation**: `expect_silent(opal_data(io_yft_obs))` and `identical()`: pass; `summary()` prints clean; `plot(io_yft_obs, type = ...)` ran for catch, indices, compositions, availability and mean_size without error or warning.
- **Docs**: `roxygen2::roxygenise()` leaves no diff in `man/` or `NAMESPACE`; Rd matches the roxygen text; pkgdown entry present in `_pkgdown.yml`. The text's numbers (17 fleets, 176 index rows, 1114 and 127 samples, 1952-2015, 205 cm, 14 bins from 30) match the data.
- **Leaks**: the test reads package data only; no options, env vars, RNG, files or `setwd()`. No weakened assertions; no `skip_*()`.
- **Downstream**: no existing function changed (new data, doc and test only); `data-raw/` script is new; `io_yft_data` etc. untouched. Not run: full `devtools::test()` and `R CMD check` (the worker reports them; this review ran the new test and the regenerate check).
