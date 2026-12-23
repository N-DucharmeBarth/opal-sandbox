# Notes: #297, one form registry

Branch `297-form-registry` (fork). Review fixes: `tmp-297-review-fixes`, on `upstream/dev` 1e212697; `297-form-registry` moves there after the fix check. Design: `design.md`, with its section 9.

## Different from the design

* **`equal_grid`**, a field that is not in the design. The double normal's unequal-grid error skips all later checks of that version, the width findings too. With the field, `check()` needs no return value.
* **`width_checks` stays.** `opal_estimates()` reports the width findings without the form's other checks (`.opal_estimates_width_guard()`). The comment at `.opal_sel_width_findings()` says so.
* `.opal_sel_slot_kinds()` is gone; its users and tests read `.opal_form_slots(quantity, form)$kind`.
* The setup message for an unequal grid builds the form's name from the registry (`double normal` as before).
* `R/` is 88 lines longer (code without comments and blank lines: 31). The reason is in the PR text.

## For the reviewer

* `.opal_growth_curve()` still switches on the form: it calls 0.2.0's `get_growth()`. #299 removes it, and its entry in the test's list of exceptions.
* `.opal_form_defaults()` still branches on the quantity (selectivity, catchability, growth). Within a quantity it reads the registry.
* Two tests were removed: they compared the lists that this change removes. `test-form-registry.R` compares the registry with the contents written out instead.

## For other issues

* **#305 (splines):** setup does not check an option row (a knot) marked `estimate = TRUE`; no form that runs has options. The spline issue adds that check and its message.
* **#357 (merged):** its length-grid check read `.opal_selectivity_slots`; the fix is the last commit of the branch. No other reader of a removed list came in with #356, #307, #357 or #359 (`R/`, `tests/`, `dev/`, the reference harness).

## Review fixes

* Findings 1 to 4 and nits 1 to 7 of `review.md` are done; nit 8 needs nothing. The reviewer's design questions are the open points of the PR text.
* **Finding 2, different from the reviewer's lines:** the check is 0.2.0's own `.is_growth_model()`. A factor therefore gets the error too (as in 0.2.0), where the reviewer's lines would accept it.
* `dev/CONFIG-SPEC.md` 9 (`legacy_argument`) is unchanged: its general text covers the new message ("`{argument}` must be {what}").
* `_test-times.csv` has no row for `test-form-registry.R`. CONTRIBUTING takes rows from the `test-times` artifact, the report works without one, and other test files on `dev` have none either.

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

The numbers for the review fixes are against 1e212697 (`<library>` built from it, helpers from its source tree). No capture has an invalid `growth_model`, the one intended difference; `test-opal-legacy.R` covers it.

9,930 captures (5,044 end in an error, so its class and text are compared). One new fit is among them. Two runs on 3c0a5322 agree with each other.

## Checks at 63aef5b0, base 1e212697

Results are in `pr-draft.md`. Runs on older bases (3c0a5322, 2156b980, 8a046d15) are replaced by these. Timing of single runs in the memory layer is not usable (for example `opaka_legacy` 1.82 times, engine cases 0.72 to 1.44 with identical tapes), so the six CI cases were repeated as paired runs. `git merge-tree` is clean against `296-engine-spec` 7169feab and `config-spec-wave-3` a12da3fa.
