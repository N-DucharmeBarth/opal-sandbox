# #307 design: clarifications (orchestrator, 2026-12-22)

Binding for the implementation and for the specification tests. `design.md` holds otherwise.

1. **Invalid arguments** are errors that name the argument: an unknown `model` (also in `reference_stored()`, `reference_inputs()`), `quantities` that is not character, an unknown quantity name in neither record (this one is a failing row, "missing in reference"), and a `tolerance` that is negative, NA or not numeric. The exact text is free; tests match the argument's name only. `reference_stored(model)` returns NULL for a known model without stored values.
2. **Unusable `OPAL_REFERENCE_LIBRARY`**: `reference_library()` itself raises the error, so every caller does.
3. **`max_rel`** is `max|current - reference| / max|reference|` over the quantity, the measure section 5 tests. It is 0 when both are 0 and Inf when only the reference is. NA, NaN and infinite values must match in kind and position at any tolerance.
4. **Different `par_names`**: an error, as for different `par`.
5. **Precedence**: CRAN skip; unusable library (error); required library missing (error); heavy model without `OPAL_EXTENDED_TESTS` (skip); then live, stored or skip.
6. **Tolerance in messages** is printed with `format(x, digits = 3)`; for the default it reads `1e-06`.
7. **Input hash**: must be the same in every R session. `rlang::hash()` of the raw inputs is not, for `opal_baseline` and `wcpo_bet`: `data$cpue_data` carries readr's `problems` pointer. Hash a normalised copy (plain data frames; no attributes but names, dim, dimnames, levels and class). A test computes the hash in two processes.
8. **A child that loads another opal** is detected inside `reference_run()` after loading, whatever `library` it was given.
9. **Named-vector `tolerance`** on the stored-values path applies per quantity: `pmax(tolerance[q], reference_tolerance())`, unnamed quantities at `reference_tolerance()`. The skip message prints the largest tolerance used.
