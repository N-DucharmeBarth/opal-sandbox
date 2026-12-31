# Rulings on the reviews of #301 C3 (91f34d61), 2026-12-31

## Review B (design, breaking): nothing blocking

| Finding | Ruling |
| --- | --- |
| S1 a chain process that fails gives a misleading text, and draws of the others are lost late | Own error with an id that says a process failed and what to try (`cores = 1`, `.Rprofile`, memory); draws of whole chains are kept if SparseNUTS returns them, else said |
| S2 names and columns of `opal_posterior()` against those of #303 | The names of the `outputs` table and the columns of R44, with depletion, through #303's `.opal_output_value()`: one form for estimates and draws. So C3 takes #303 in before its pull request; `.opal_report_times()` goes |
| S3 odd `cores` | Fix |
| S4 `num_samples = 1e5` fails after sampling, `seed = 1e5` is read as 1 (both engines, older) | Fix, `as.integer()`; NEWS |
| S5 grid functions do not name the scenario | As in C2: one line for each |
| Nit: help and code for Laplace with other metrics that SparseNUTS always refuses | Out, with a clear error before sampling |
| Nit: unknown quantity | List the names |
| Laplace draws always "failed" | A text that says why the deviations cannot be checked; status "not checked" for that part, not "failed", if the structure of the checks has it |
| #406 | Not here. Chains are back within 150 warm-up iterations and the posterior is the same; the repair rests on a fault of StanEstimators 0.4.0. Numbers to `OPEN-ITEMS.md` |
