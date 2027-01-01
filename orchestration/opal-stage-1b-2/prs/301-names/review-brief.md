# Review of part B3 of #301: estimates by name, data weights, comparisons, start values

Code: fork branch `tmp-301-names`, frozen at 8bee2ff3, against `dev` c8b95748; worktree `/home/user/opal-301f` (read only: copy or clone it into your scratch folder to change anything). Texts: `prs/301-names/{brief,notes,pr-draft}.md`, `prs/301-object-workflow/design.md`, opal's `dev/ENGINE-SPEC.md` (R5, R33, R49, R51, R59 to R61, section 12), `dev/CONFIG-SPEC.md` 5.12a and 9 with the new rows, `dev/DESIGN.md` sections 5 to 8. Report only: change no opal code, push nothing.

Two reviews run side by side on the same head and do not read each other's report. Take `notes.md` as claims to test, not as facts. Run what you conclude; mark what you only read.

## Both
1. **Does every estimate have the right name?** A wrong name is worse than none. By a calculation of your own on small models: several fleets, indices, versions of a curve, partitions, shared and fixed values, random effects, selectivity at age and at length, reference ages, initial deviations; rows in another order; names of fleets and versions that contain each other or `:` and `[`. Values and standard errors on the table's scale; bounds, flags and the names at bounds in checks and warnings.
2. **`opal_compare()`**: `delta` where it should be NA, or NA where it should be a number; a missing quantity shown as 0; a difference of data, weights, priors, constants or rules that is not named. The two exceptions of proposal 1 (penalty rule at penalty 0; form of a constant of at most 1e-7, up to 6e-5): are they right, and is the user told?
3. **`init_from()`** between both engines and both ways: a value in the wrong row, on the wrong scale or outside its bounds; something not carried over and not said; years, fleets or versions that differ; bias adjustment left alone and said.
4. **Default engine unchanged**: results, messages, errors, stored fits read back.
5. **Changed tests** (`test-object-v7.R` made faster, `test-opal-gate.R`, `test-values-v7.R`, the specification tests): does each still catch what it was written for?
6. **Messages** in plain words, with a call that works when it is copied.

## Usual reviewer (report `review.md`)
Every changed line; brief, design and specification point by point; help, CONFIG-SPEC, NEWS, draft; tests, with mistakes on purpose of your own (at least 20); `opal_data_weights()` against a calculation of your own for each distribution; `opal_config_mismatch`; time of the four functions on `io_yft`.

## Fable reviewer (report `review-design-and-break.md`)
* **Break it**: fits changed by hand, a stored fit whose vectors are renamed or in another order, two vectors of one length, a configuration that differs only in row order, labels or a setting; a fit that has not converged or has no standard errors; fits of today's engine without a configuration; comparisons of three or more fits, of a fit with itself, of models with other years or fleets; nothing estimated; tibbles and factors.
* **Design**: is there one list of quantities, and one place for the engine's names? The project lead has decided that `rdev_y` becomes `rdev_est` on the new engine, in the next pull request (`../../OPEN-ITEMS.md`): try that rename in a copy and say what it takes and what breaks, stored fits included. Does this block or make harder part C (profiles, grids, MCMC), D, #302 (unit of q), #303, #310, #311 (names `get_recruitment()`, `get_selectivity()` go to tables), #360 (first age 0: labels by age), #361 (shared and yearly deviations), #398 (parameter table), areas and sexes? Say where a second engine path was made that should be one, and what could be simpler (R51): 1,966 lines were added.

## Report
Blocking, should fix, nits; each with how to reproduce it, what it does to a result, and a suggested fix. Then what you confirmed, and what you did not check. Heavy R runs: at most one at a time each. Commands near a minute, longer ones in the background and split.

# Check of the fixes: b9482067 against 8bee2ff3

The worktree `/home/user/opal-301f` is at b9482067. Rulings: `triage.md`; what the worker says: `notes.md`. Report only.

Both: your own findings again with your own inputs; the last commit (b9482067: years of samples in steps without catch; a fit without bias rows); anything the fixes broke; and **cuts**: the fixes added 237 lines to `R/`, where several rulings should have removed some. Name what can go or be one function, with its size, and no result changed.

* **Usual reviewer:** S1 to S5 and the nits; the terms table (year, step, series, fleet) with seasons, steps without catch, weight compositions; false alarms: two fits of the same data that now get no `delta` or a needless message (rows in another order, integer or double, 0.2.0 against the new engine, imports); `init_from_fixed` in ordinary use (its own fit back, versions added, bias adjustments, tuned sigma_r); help, CONFIG-SPEC, NEWS, draft.
* **Design and breaking:** D1 to D6, D9, D11; `init_from()` by name from a fit of today's engine: every value in its row for fleets, years, order and length grid that differ, scale and bias adjustment right, and identical to `dev` where the layouts are the same; the table of old names with the trial rename: a stored fit, and what the next pull request still has to do.

Add "Check of the fixes" to your own report; at most 20 lines back.
