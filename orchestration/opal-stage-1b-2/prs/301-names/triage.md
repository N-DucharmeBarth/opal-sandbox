# Rulings on the two reviews of #301 B3 (8bee2ff3), 2026-12-30

D = design and breaking review, S/N = usual review. Names, standard errors, data weights and today's engine: confirmed right by both.

| Finding | Ruling |
| --- | --- |
| D1 a bare parameter list of a new-engine fit lands in wrong rows, no message | **Fix, required.** Mark such lists; `init_from()` stops and prints `init_from(cfg, fit)`. A list of today's engine as now |
| D2 penalty "0" tested with `== 0` | Fix: the checks' `penalty_tolerance`, in both fits |
| S1 form of the constant: up to 32 units with a fish where none is predicted | The second exception of proposal 1 goes: the form counts like any other. Less code; `what = "objective"` still shows the terms |
| S2, D3 same numbers in another year, series or fleet | Fix: year, step and series or fleet are in the tables of the terms. What then is not needed (`mean_bin`, `squares`) goes |
| S2, D3 other catches, other fixed `sigma_r`, other bias adjustment | At least named, in the table and in a message. **With `delta` or NA: the project lead decides**; build it with `delta` given and named, as one switch in one place |
| S3 random effects against penalised | `delta` only between fits with the same random effects; the message says why |
| D4 stored fit without the engine's guard | Fix: the check of `opal_report()` first |
| D5 renamed vectors guessed by length | An explicit table of old names; the guess goes. Empty now, `rdev_y` with the rename |
| S4 `init_from()` replaces fixed values of `cfg` silently | One message, both engines: which fixed rows changed, from what to what, and the call that sets them back. Values as now. Correct the sentence in the help. Not for a row whose value stays the same |
| D6 fit of today's engine with names, placed by position when versions, fleets or years differ | By name whenever the fit has names and the rows of `cfg` are not the same in the same order; by position only for bare lists and equal layouts (there the result stays identical to `dev`). This changes values that were in the wrong row: say so in the draft and NEWS |
| S5 13 mistakes no test notices | A test for each; the step in the year with start values first. Few tests that cover several |
| D9 a term the model does not have shown as 0 | `NA`: missing is never 0 |
| D11 tolerance is a mean over the column | Largest relative difference of an element |
| N3, N4, N5, N7, N8 | Fix |
| N6, D8 only the order of rows differs | Refusing stays; the text says that only the order differs |
| D10 text at a bound cannot be copied | Fix if it is one line |
| N1, D7 start outside the bounds of `cfg` | Stays: `opal_setup()` stops clearly |
| N2 rows that share a value get two values | Not here; `OPEN-ITEMS.md` |
| Proposals a to c of the worker | Accepted as changed above |

## Check of the fixes at b9482067: design and breaking (2026-12-30)

| Finding | Ruling |
| --- | --- |
| A the mark on the parameter list is part of what a rebuild compares: new-engine fits stored with `dev` stop with an untrue message | **Fix, required:** the mark stays out of that comparison; a test with a list without it |
| B the mark is lost by `[`, `c()`, `lapply()` | Stays; the help says to give the fit, not a list |
| Cuts: `rows()` in `.opal_check_fit_config()`; the switch once decided | Yes. `.opal_init_same_rows()` stays (equal layouts stay identical to `dev`); `.opal_fit_bias()` and its twin go with #373 |
| Nit: "has" for several fits | Fix |
| Nit: by position no `init_from_bias_kept`; `what = "diagnostics"` stops too | Stay, as on `dev` / rightly refused |
| Rename: `opt` and `phases` can read `.opal_former_names` | Notes for the rename |

## Check of the fixes at b9482067: usual review (2026-12-30)

| Finding | Ruling |
| --- | --- |
| F1 an added index starts at the q of the only index of the fit (today's engine) | Fix: `n == .opal_legacy_size(name, ctx)`; test with an index of another scale |
| F2 versions of catchability added before the call keep their `init` | Right (no value of another row without being asked); say it in NEWS, help and draft, with the order that carries the value: `init_from()` first, then `vary()`. The same for a changed selectivity form |
| F3 same prior on another fleet's dispersion not seen | Fix: parameter and target in the table of priors |
| Cuts: verb-call part of `.opal_init_inform_lost()` (22 lines), `rows()` and `only_order` (8) | Second yes, if the message still says that only the order differs or simply names the table. First: only if no message loses a call that works |
| Nits | Those that are one line; the 5 unnoticed mistakes: tests where a wrong value would result |

## Decided by the project lead, 2026-12-30: `delta` in `opal_compare()`

A number with a note, also when priors or weights differ. So:

* `delta` with a note naming what differs: catches, fixed `sigma_r`, bias adjustment, priors, weights (lambda, sample sizes, SDs), number of deviations, rule of the penalty;
* `delta` NA with the reason: other observations, another distribution or form of its constant, random effects against penalised.

The last group and the assignment of sample sizes, SDs, number of deviations and penalty rule are the orchestrator's reading of it.

## Last look at ae689056 (2026-12-30)

Clean. T1, the tolerance for whole fish hides a few moved fish when the sample size differs too: the note then says that the observations may differ within that rounding (a tighter factor does not help; never silent). "Rules" is added to the kinds the note lists. Then frozen for Gemini.

## Gemini's review of 07e09f3d (2026-12-31 UTC, `gemini-review.md`)

Run again by me at 07e09f3d and as reported: B1 (both), B2, B3.1, B3.2 (`init_from()`), B5, B6.1, S1 (no message without rows), S2.1, S3, S4, S5.1. By reading only: B4, B6.2, S2.2, S5.2, S6, N1 to N3.

| Finding | Ruling |
| --- | --- |
| B1 other bin edges, or `tails` "accumulate" against "truncate", give a number without a note | **Fix, required.** Lower and upper edge of each bin in the table of the samples, so other edges are other observations: NA. Truncating is another likelihood (given that a fish is in the range): counts as another distribution, NA; only where it matters (bins of the model are cut off). No false NA for the same model on both engines, or where `min_size`/`max_size` cut nothing |
| B2 whole and unrounded samples with the same `n`: NA for the same data | Fix as proposed (`rounding` equal, not `n`) |
| B3.1 `parameters = TRUE` matches length and age selectivity by label | Fix: quantity and label; what has no partner is named as now |
| B3.2 other units of length, mass or numbers | **No conversion.** `init_from()` stops when both have the unit and it differs, and names the units (new error, both engines, only fits with a configuration). `opal_compare(parameters = TRUE)`: not compared, named in the message. A conversion would also have to do length-weight, catchability and spreads; nobody needs it yet |
| B4 version missing in the label of a form's own parameter; quantity added where the group is enough | Fix both; the test's own list of names is made from the rule in CONFIG-SPEC, not from the code |
| B5 error of R without a grid | Fix as proposed |
| B6.1 one q for several indices goes to the first only when placed by name, with an untrue message | Fix |
| B6.2 selectivity of a fit without trusted versions lost | Fix: say that the fit's selectivity has no names and is not carried over, instead of "the fit has no value". No values by guess |
| S1 bias adjustment: no message without rows | Fix: 1 for recruitment and 0 for the initial deviations where there is no row; the call must work then |
| S2 false "not carried over" | Fix: the tolerances of `.opal_init_lost()`, and the distribution by fleet |
| S3 a 0.2.0 fit without names and a weight of 0 | Fix |
| S4 message on `delta` where there is none | Fix: `what = "diagnostics"` has no columns and no message of the objective (the check of stored inputs stays); with "objective" alone the note does not speak of `delta` or point at the same call |
| S5 "(none)" for an unknown curve; `_` in names | Fix: "(unknown)"; names stay as they are |
| S6 four tests that hold with broken code | Fix all four; show each fails with the code broken |
| N1 | Those that make the code shorter: rows and elements once, `setdiff()`, the early return, the name of the helper |
| N2 unused slots | Not followed: a constant of the objective at the start, no value of the model |
| N3 estimated or not as setup sees it | Fix, one line |
| Design 1 fraction of a step | Not now: another time within the step is not another observation, so it would need a note, not NA. `OPEN-ITEMS.md` |
| Design 2 `label != engine_name` | Fix: `!is.na(parameter)` |
| Design 3 several dispersions or `sigma_r` | `OPEN-ITEMS.md`, stage 11a |

## Check after Gemini at efc3bc4b (2026-12-31 UTC)

| Finding | Ruling |
| --- | --- |
| G1 `tails = "truncate"` and another grid of the model, or another length-weight: NA for the same data and rule | Fix as proposed: a difference only where the rules differ and one of the two fits cuts something off |
| G2 `init_from_units` advises `opal_config()`, which has no such argument | Fix: `setting()`, and the call is run in a test |
| B0 in biomass against B0 as spawning output compared without a word | Name it as left out, if it takes a line or two; else open items |
| Units of length refused where everything is at age | Stays |
| Cuts 2 to 5 (about 12 lines) | Yes. The first stays: the call has to be exact |
| Draft: estimates in other units are left out | Add |
