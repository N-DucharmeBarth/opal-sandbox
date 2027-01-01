# Rulings on the two reviews of #301 C1 (81f33004), 2026-12-31

Both: nothing blocking; results equal the 0.2.0 engine's (5e-7) where that finds the optimum; R9 holds; the stored form held against everything tried.

| Finding | Ruling |
| --- | --- |
| A1 a fit whose inputs changed: every point fails, with a text about points | Fix: the check once, before the loop |
| A2, B-D2 elements by engine vector and position; not the number that `opal_estimates()` shows | **Project lead, 2026-12-31: names of `opal_estimates()` and values in its units on the new engine** (below). In any case `pinned` stores the label too, and print, plot and `summary()` show it |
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

## Decided by the project lead, 2026-12-31: names and units of `opal_profile()`

On the new engine `opal_profile()` takes the names of `opal_estimates()` (`"B0"`, `"recruitment_deviation[2003]"`, `"a:l50"`) and values in its units. Table, plot, `summary()` and the record of what is held show the same. An engine name (`"log_B0"`, `"rdev_est"`) is an error that gives the readable one. Today's engine keeps its form.

For the build: ENGINE-SPEC (R35, profiles) and CONFIG-SPEC say so, "decided 2026-12-31"; help and NEWS; the article `assessment-tools` changes when it moves to the new engine.

## Check of the fixes at def182a8, review B (2026-12-31)

Nothing to fix before the merge. Two nits: on a point the held name should say "held by this point"; `"rdev_est[1]"` in the hint should name the first element of the vector, and say that it is fixed when it is, not the first estimated one: both small, with what review A brings.

## Check of the fixes at def182a8, review A (2026-12-31)

A1 to A5 fixed; values and units right against hand-written formulas (1e-9). F1, a value copied from the printed bound is refused: fix. Nits: yes, texts. Then one whole suite, and the head is frozen for Gemini.

## Gemini's review of 36caeebe (2026-12-31, `gemini-review.md`)

Run again by me: B1, S1 and S2 as reported (B2 with the grid's report). The rest read.

| Finding | Ruling |
| --- | --- |
| B1 a value just beyond a bound is held at the bound but reported as given; two points can be the same | **Fix, required.** A value counts as the bound only when it equals the printed one (5 digits) or the bound itself; else refused. The table shows the value that is held; two values that end at one bound are an error |
| B2 (and grid 1) `opal_estimates()` stops for a model with random effects and no fixed ones | Fix once |
| S1 a stored point in `opal_compare(point)` and in functions that do not work yet | Fix |
| S2 engine name together with `element` | Fix: the error gives the readable name. The option for internal names comes after this (`../301-parameter-names/`) |
| S3 `?opal_setup` says what does not work yet, wrongly | Fix; as the text stands after all three parts |
| S4, S5, S6, N1, N2, N3 | Fix |
| Design 1 offsets of selectivity by partition | `OPEN-ITEMS.md`, stage 11a |
| Design 2 outputs in the identity | Settled by #303: they are no part of the inputs |
| Design 3 `point$config` is that of the fit | Intended (R35) |
