# Notes: #297, one form registry

Branch `297-form-registry` (fork). On `upstream/dev` b2fa93c0. Fixes of the second review: `tmp-297-gemini-fixes`, on 81f25afe. Design: `design.md`, with its section 9.

## Different from the design

* **`equal_grid`**, a field that is not in the design. The double normal's unequal-grid error skips all later checks of that version, the width findings too. With the field, `check()` needs no return value.
* **`width_checks` stays.** `opal_estimates()` reports the width findings without the form's other checks (`.opal_estimates_width_guard()`). The comment at `.opal_sel_width_findings()` says so.
* `.opal_sel_slot_kinds()` is gone; its users and tests read `.opal_form_slots(quantity, form)$kind`.
* The setup message for an unequal grid builds the form's name from the registry (`double normal` as before).
* `R/` is 182 lines longer (code without comments and blank lines: 93). The reason is in the PR text.

## For the reviewer

* `.opal_growth_curve()` still switches on the form: it calls 0.2.0's `get_growth()`. #299 removes it, and its entry in the test's list of exceptions.
* `.opal_form_defaults()` still branches on the quantity (selectivity, catchability, growth). Within a quantity it reads the registry.
* Two tests were removed: they compared the lists that this change removes. `test-form-registry.R` compares the registry with the contents written out instead.

## For other issues

* **#357 (merged):** its length-grid check read `.opal_selectivity_slots`; the fix is in the first commit. No other reader of a removed list came in with #356, #307, #357 or #359 (`R/`, `tests/`, `dev/`, the reference harness).

## Review fixes

* Findings 1 to 4 and nits 1 to 7 of `review.md` are done; nit 8 needs nothing. The reviewer's design questions are the open points of the PR text.
* **Finding 2, different from the reviewer's lines:** the check is 0.2.0's own `.is_growth_model()`. A factor therefore gets the error too (as in 0.2.0), where the reviewer's lines would accept it.
* `dev/CONFIG-SPEC.md` 9 (`legacy_argument`) is unchanged: its general text covers the new message ("`{argument}` must be {what}").
* `_test-times.csv` has no row for `test-form-registry.R`. CONTRIBUTING takes rows from the `test-times` artifact, the report works without one, and other test files on `dev` have none either.

## Fixes of the second review (`gemini-triage.md`)

All of B1, B2, S1 to S6, N1 to N4, the header points and question 3. Where a choice was made:

* **B1, which rows setup reports.** Optional parameters that belong to another form: today only `growth_k_multiplier`. A leftover `growth_richards_b` on von Bertalanffy growth stays accepted, because the engine ignores it and a 0.2.0 parameter list that holds it imports and runs today; an error would stop that import.
* **B1, other parameters listed on a form that does not use them.** `growth_age_offset` on von Bertalanffy and Richards: the engine ignores it, and `form()` uses it for the start of `growth_t50` when the form becomes cessation. `growth_L1`, `growth_L2` and `growth_k` on cessation, and the CVs on the SD form: kept for the way back, always in 0.2.0's lists. None stops the engine; all unchanged.
* **B1, message.** `form()` was silent about the rows it drops when the form changes, because going back restores them. The multipliers have no default, so their removal is announced (`verb_form_reset`).
* **`.opal_setup_message_grid_short()` hides other errors.** Setup passes and `opal_obj()` stops with an unclassed error for: `growth_plus_group = "ss3_approximation"` with Richards or cessation (so `form()` on `io_yft` still needs `setting(cfg, "growth_plus_group", "none")` first); a reference age that is no model age with cessation; the same for A1 with K multipliers. Same on `dev`; not changed here.
* **S6:** `.opal_option_codes()` is a function, so `opal_globals()` also hands `.opal_form_codes` and `.opal_forms` to MCMC workers. `.opal_legacy_distributions` went too, as it was also built at load.
* A new **growth variability**, stock-recruit or vector form has no check in the adapter; no such form is planned before the adapter goes (#309).

## Sources: what was confirmed, and what not

Confirmed:

* End gradients: `SizeSel_Spline_GradLo` and `GradHi` in the blue shark case study's Stock Synthesis files, whose pattern list calls 27 "cubic spline"; also the study behind reservation R6 (`orchestration/opal-milestone-1/prototypes/reservations/report.md`).
* Non-decreasing (fish flag 16 = 1) and zero for the first ages (fish flag 75): comments in the south Pacific albacore `doitall_from_phase0.alb`.
* Zero above an age (fish flag 16 = 2 with flag 3) and constant above an age (fish flag 3): comments in the WCPO bigeye `doitall.condor`.

For the user, not confirmed:

* The original paper or manual section for each of these. Neither the MULTIFAN-CL user's guide nor the Stock Synthesis manual was available here, so the entry names the platforms and flags only.
* The monotone interpolant (Fritsch and Carlson) that #305's draft names is not in the code, so it is not credited yet; #305 should.

## Comparison with `dev`

`compare/capture.R` runs on an installed library and writes what the package gives; `compare/compare.R` requires `identical()`:

```
Rscript --no-init-file capture.R <library> <source tree of the base> <out.rds>
Rscript --no-init-file compare.R before.rds after.rds
```

9,966 captures (5,046 end in an error, so its class and text are compared), against `dev` b2fa93c0; the library was built from it and the helpers come from its source tree. 36 of them are new: K multipliers with each growth form, through `form()`, removed, and by hand. The 8 that differ are the intended ones, Richards and cessation: the tables, setup and objective after `form()`, and setup with rows by hand. Without the multipliers both versions give the same objective and gradient.

## Checks at e52c3cc4, base b2fa93c0

Results are in `pr-draft.md`. e52c3cc4 is 8d8f52a2, which the reviewer checked, plus the nits 11 to 15 of `review.md` ("Fix check, second review"), fixed by the orchestrator in the same commit: the quantities are read once in setup's check of parameter rows (Opakapaka setup as fast as `dev` again); `form()` announces leftover K multipliers whatever the old form was (`.opal_form_own_optional()`, which setup uses too); tests for the accepted `growth_richards_b`, the request for knots on a reset and the start of a fixed slot; a wrapped comment. Each new test fails when the behaviour it covers is broken. Everything was run again except the repeats of `io_yft_config`'s peak and the ten runs in a plain process, which are 8d8f52a2's.

At 8d8f52a2: the first full run found that `opal_globals()` lacked the functions `.opal_option_codes()` now calls; this is fixed in the same commit, and everything was run again. `io_yft_config`'s peak memory: 246, 246, 248, 268 MiB on `dev` and 330, 330, 331, 331 here in the benchmark; 136 to 154 and 131 to 163 MiB in a plain process with 0 to 200,000 small vectors allocated first.

