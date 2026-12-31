# Rulings on the two reviews of #301 C1 (81f33004), 2026-12-31

Both: nothing blocking; results equal the 0.2.0 engine's (5e-7) where that finds the optimum; R9 holds; the stored form held against everything tried.

| Finding | Ruling |
| --- | --- |
| A1 a fit whose inputs changed: every point fails, with a text about points | Fix: the check once, before the loop |
| A2, B-D2 elements by engine vector and position; not the number that `opal_estimates()` shows | **Project lead decides** the interface (asked 2026-12-31): names of `opal_estimates()` and values in its units on the new engine (recommended). In any case `pinned` stores the label too, and print, plot and `summary()` show it |
| A3 a point with nothing free: `opal_check()`, `opal_compare(parameters = TRUE)` | Fix both |
| A4 migration skips stored points | Fix: rename and renew the identity there too, with a made-up name in the test |
| A5 draft: "the same objective at each value" | Correct; the new engine finds the optimum where 0.2.0 stops |
| B-S1 `outputs_id` with #303 | Whoever is second (told to #303's worker too); state about the configuration comes from the fit |
| B-S2, A-N1 a stored point given to a function; print | One sentence that names `opal_derived()`, and a short print method |
| B-D3 | `opal_grid()` refuses a point (C2); one helper for the inputs with the pin, for #310 and C3; `init_from(cfg, point)` names what was held |
| B-D4 partial matching | Fix |
| Tests: five mistakes not noticed | A test each |
| A-question: `opal_compare(fit, point)` | `delta` without a note (one model is nested in the other), but the printed list says what is held |
| A-N2, N3, N4, N5; B nits | N2 falls away with the names; N3: texts that keep what is held; N4: the shared element once; N5: say at once. A negative `delta` and an empty plot get a line; the help says that `fit_args = list(newton_steps = 5)` lets points pass the check, if that is so: try it on `opal_baseline` |
| B, four cuts | Yes |
