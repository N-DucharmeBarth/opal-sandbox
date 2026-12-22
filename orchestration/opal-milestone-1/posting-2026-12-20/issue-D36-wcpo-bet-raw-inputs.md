# get_data("wcpo_bet") is documented as "ready for opal_model" but cannot be built: `object 'len_lower' not found`

`get_data()`'s `@return` says it returns "A data list ready for `opal_model`" for all three models. For `"wcpo_bet"` this is not true. The list holds the raw MFCL inputs, without the compositions (`wcpo_bet_lf` and `wcpo_bet_wf` are separate). Building it fails inside the tape with an error that names no data field the user supplied:

```r
library(opal)
wc <- get_data("wcpo_bet", include_parameters = TRUE)
opal_build(opal_obj(wc$data, wc$parameters))
#> Error: object 'len_lower' not found
```

The traceback ends in `opal_model()` -> `get_pla(len_lower, len_upper, mu_a, sd_a)` (`R/model.R:161`). The engine uses `len_lower`, `len_upper` and `len_mid` with or without compositions. They are written only by `prep_lf_data()` (`R/composition-schemes.R:334`) and by the #242 adapter (`R/opal-legacy.R:1520`). `opal_from_legacy(wc$data, list(first_year = 1952, dt = 0.25), wc$parameters, get_map(wc$parameters))` -> `opal_setup()` -> `opal_obj()` -> `opal_build()` fails with the same error, because the unchanged legacy record is used as stored. On `dev` `b69f483b` the result is identical.

Following the documented route (`dev/vignettes/bet.qmd`, `prep_lf_data()` on `wcpo_bet_lf`) supplies the bins. The bundled start is then still not finite:

```r
lf_wide <- wcpo_bet_lf |>
  tidyr::pivot_wider(id_cols = c(fishery, year, month, ts), names_from = bin,
                     values_from = value, values_fill = 0) |>
  dplyr::arrange(fishery, ts)
d <- prep_lf_data(wcpo_bet_data, lf_wide, lf_keep_fisheries = c(8, 9))
opal_build(opal_obj(d, wcpo_bet_parameters))
#> Error: Initial objective or gradient is not finite.
#> Not finite at the start: lp_cpue (268 of 268 values), lp_lf (188 of 210 values).
#> The catches first exceed the vulnerable biomass in step 132: the fleets' harvest rates sum to 2.07 (fleet 8 1.2, ...).
#> B0 starts at 162755.
```

(The message is from #347's branch; on `dev` it is the bare first line.) `bet.qmd` already works around this: "LF likelihoods are invalid from the bundled log_B0 = 12 start ...", and it uses `log_B0 = 15`.

This is intended, not a data bug: `wcpo_bet_*` are the raw inputs from which #321 builds `opal_baseline_*`. Two things still mislead users:

1. Documentation. In `get_data()`, say that `"wcpo_bet"` returns the raw MFCL inputs. To build them, add compositions with `prep_lf_data()` / `prep_wf_data()` and use another `log_B0` start than the bundled one (see the `bet` article). Fitted examples should use `"opal_baseline"`. Then qualify "ready for `opal_model`" in `@return` to the other two models, and add a matching line to `wcpo_bet_data`'s and `wcpo_bet_parameters`' Rd.
2. The error. A data list without `len_lower` / `len_upper` / `len_mid` should either have them filled from `len_bin_start`, `len_bin_width` and `n_len`, as the #242 adapter does, or be refused by `opal_obj()` with a classed error that names the missing fields and `prep_lf_data()`. The first changes no objective: the adapter already fills the same grid.

Who is affected: users who call `get_data("wcpo_bet")` directly. The test suite is not affected. `tests/testthat/helper-opal-setup.R`'s `setup_legacy_sources()$wcpo_bet` is used for import and setup tests and is never built. The bundled models that are meant to be built (`opal_baseline`, `opakapaka`) are fine. Found while A/B-checking objectives for #347.
