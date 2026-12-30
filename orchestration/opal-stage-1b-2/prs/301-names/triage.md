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
