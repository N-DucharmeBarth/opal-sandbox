# Part B3 of #301 (names, data weights, comparisons, start values): design, and trying to break it

Head 8bee2ff3 of `tmp-301-names` against `dev` c8b95748. Libraries of my own, built from
the head, from the base and from a copy with the rename. Everything below was run unless
marked "read". The worktree `/home/user/opal-301f` is unchanged; nothing was committed or
pushed. I did not read the other reviewer's report.

## Verdict

**Blocking: none in what the pull request sets out to do.** The names are right in every
model I could make, and the default engine is unchanged. One fault gives wrong start
values without a word (1) and I would not merge without it; the project lead may rank it
as blocking. Four more should be fixed (2 to 5), one needs a ruling (6).

## Should fix

**1. `init_from(cfg, fit$fit$parameters)` with the list of a new-engine fit puts wrong
values into the configuration, silently.** The help allows "a named parameter list", and
the error for an old fit even advises `fit$parameters`. The list of the new engine has
the same names and shapes as 0.2.0's but other scales and another order, and it is placed
by position as 0.2.0's.
*Reproduce* (two fleets with data of their own, fit on `event_walk`): the fit has
`a:l50` 30.480, `a:l95_minus_l50` 21.398, `b:l50` 33.712, `b:l95_minus_l50` 24.553.
`init_from(cfg, fit)` gives these. `init_from(cfg, fit$fit$parameters)`, into the fit's
own configuration, gives 30.480, 27.386, 48.243, 27.386, with no message.
*Effect*: a fit started from them is another start, at best; nothing says so.
*Fix*: a bare list cannot say which engine it is of. Mark the parameter lists of a
new-engine object (an attribute or a class) and stop in `init_from()` with the call
`init_from(cfg, fit)`; or refuse a list whenever only the object can be right.

**2. The exception "two rules for a penalty of 0" tests `== 0`, and the penalty is
almost never exactly 0.** `.opal_compare_terms()`, `R/opal-compare-engines.R`. In my small
model, with harvest rates far from the cap, the penalty is 6.35e-266 on the new engine
and 1.40e-208 on 0.2.0.
*Reproduce*: the same default-preset configuration fitted on both engines,
`opal_compare(new, old)`: `delta` is `NA` "(penalty)", though that term adds nothing.
*Effect*: proposal 1 wanted the default preset comparable with the legacy one; as
written it is only where the penalty underflows. The test passes because its model's
penalty does.
*Fix*: "0" as the checks have it, `penalty_tolerance` (1e-10), in both fits.

**3. Differences that change the objective and are not named, with a `delta`.** All on
the new engine, each against the same base fit (584.8210):

| Second fit differs in | `delta` given | Named |
|---|---|---|
| `sigma_r` fixed at 0.3 instead of 0.6 | 12.20 | no |
| bias adjustment 0 instead of 1 | 5.04 | no |
| all catches 5% larger | 0.067 | no |
| two index values exchanged between years | 0.148 | no |
| the samples of two years of a fleet exchanged | 0.591 | no |
| start of B0 (so its default prior) | `NA`, "prior" | yes |
| one index value 1e-5 or 5% larger, a weight of 0.5, other years, one fleet less | `NA` | yes |

A fixed `sigma_r` and the bias adjustment are to the recruitment term what `par2` is to
a prior, which does count; a prior that moves makes `delta` `NA` and a `sigma_r` that
halves does not. Catches are data too. The exchanged observations pass because a term's
table is sorted and has no time or series in it.
*Fix*: put fixed `sigma_r` and the bias adjustments into the table of the two deviation
terms; give the index and sample tables year and step; and either name a difference of
catch in "Differ in" or say in the help that catches and fixed biology are not looked at.

**4. `opal_compare()` reads the terms of a stored fit without the engine's guard.**
`.opal_term_values()` calls `.opal_object_pass()` directly. In the copy with the rename
(below), a fit stored before it gives `opal_estimates()` and `init_from()` rightly, and
`opal_report()`, `opal_diagnose()` and `opal_data_weights()` stop with
`opal_engine_inputs_changed` and its call. `opal_compare(stored, new)` stops with
"missing value where TRUE/FALSE needed" (the penalty is `NA`).
*Effect*: after any change of the engine a comparison with a stored fit computes with new
code on old inputs: here a crash, elsewhere perhaps a number.
*Fix*: the same check as `opal_report()` before the pass.

**5. Guessing a renamed vector by its length is not needed and can be wrong.**
`.opal_match_vectors()`. With two vectors of one length under new names and in another
order in the table (mocked: `log_B0` and `log_cpue_q`), a stored fit gets
`cpue:catchability` = 198.77 and `B0` = 1.0076, silently. The notes name this limit. The
rename itself knows the old name: a list `c(rdev_y = "rdev_est")` beside the table is
simpler, cannot guess wrong, and is what `opal_from_legacy()` and a stored `opt` need as
well (see the rename).

## For a ruling

**6. A fit of 0.2.0 that has names is still placed by position, so the same call does
two things by engine.** Not a regression: identical at the base, and the help warns.
* Fleets `(a, b)` in the fit, `(b, a)` in `cfg`: from the new-engine fit each value goes
  to its fleet; from the 0.2.0 fit fleet a's selectivity goes to fleet b (33.569, 22.078
  into `b`), no message.
* Fit of 2001 to 2012 into a configuration of 2003 to 2014: from the new engine by year,
  with two messages; from 0.2.0 the deviation of 2001 becomes that of 2003, no message.
* One fleet less: by name from the new engine, `opal_legacy_shape` from 0.2.0.
B3 made the code that would place both by name (it is used for a 0.2.0 fit only when
0.2.0 cannot run `cfg`). "Everything on 0.2.0 as today" forbids the change; a message
when names and positions disagree would not change a value.

## Nits

7. `init_from()` puts a value outside the bounds of `cfg` without a word (B0 198.77 with
   an upper bound of 159.02); `opal_setup()` then stops clearly. Same from both engines.
8. `cfg` with rows in another order, or with factor columns, is refused as "they differ
   in `parameters`" (a tibble is accepted). Right to refuse; the text could say order.
9. A term that a model does not have is shown as 0 in `what = "objective"` (weight
   compositions, initial recruitment), not as missing.
10. The message on estimates at a bound still says `parameter_values(..., init = <the
    bound>, estimate = FALSE)`, which cannot be copied (text of the base).
11. `.opal_terms_that_differ()` uses `all.equal(tolerance = 1e-6)`, a mean relative
    difference over a column: one observation among many can change by more than 1e-6
    and pass (read; with 12 observations a change of 1e-5 was noticed).

## What I confirmed

**Names, by a calculation of my own.** Every estimated row of a configuration got a
start value of its own; a "fit" at the start was attached; each row of
`opal_estimates()` must then show the `init` of the row with its keys. The comparison
can fail (one changed `init`: 1 wrong).

| Model | Estimates | Wrong | Labels unique |
|---|---|---|---|
| small model, two fleets, one index | 20 | 0 | yes |
| the same, rows of `parameters` shuffled (same labels and values) | 20 | 0 | yes |
| partitions with late versions (the tests' model), also shuffled | 23 | 0 | yes |
| late versions of catchability and selectivity, shuffled | 16 | 0 | yes |
| initial deviations by age, shuffled | 20 | 0 | yes |
| two sexes: growth, M, selectivity by sex, shuffled | 22 | 0 | yes |
| fleets `a`/`a:b`, `x[1]`/`x`, `cpue`/`cpue:catchability`, `b (selectivity_length)`/`b`, `a`/`a_2004` | 20 each | 0 | yes |

* Standard errors on the table's scale: 20 of a real fit against mine (Hessian by
  differences, the factor from setup alone by moving each `init`): within 0.16%.
* At a bound (catchability and `b:l50`): the same label in `metrics$at_bounds`, the
  warning, `summary()` and the table, on both engines, each with its own engine name
  (`par_sel[3]` and `par_sel[2]`).
* `init_from(cfg, fit)` of the new engine: all 20 values in their rows, also with
  shuffled rows, a tibble and factors; the start then has the fit's objective to the last
  digit (584.821035674), so no default prior moves. Other years, fleets: by name, said.
* `opal_compare()`: a fit with itself (0, 20 compared); three and four fits with another
  reference; a fit that cannot be compared never sets the lowest objective; a 0.2.0 fit
  without a configuration is said to have no names (`NA`, 0 compared), never 0.
* By hand: a renamed element of `opt$par`, a reversed parameter list, reversed deviations,
  a changed configuration inside the object: all refused.
* Not converged (20 estimates, all SE `NA`, said); nothing estimated (attachment now
  refused with the classed error); an unfitted object (clear errors of each function).
* **Default engine**, base against head: `opal_estimates()` (with and without `cfg`, a
  wrong `cfg`), `opal_data_weights()`, `opal_compare()` (with parameters, phases),
  `init_from()` (object, other years, list, wrong type), `summary()`, at-bounds, errors of
  unfitted objects, and the same four on a fit saved by the base and read by both: 20 of
  21 results `identical()` with messages and warnings. The one difference is the error
  text of a wrong `what`, which names the new option.
* **Changed tests** (read): the gate tests moved to functions still refused and keep
  every expectation; `test-spec-301-order.R` is the specification's original again; the
  two slow tests keep their expectations on four years of samples. I ran no mistakes on
  purpose on them.

## The rename of `rdev_y` to `rdev_est`, tried in a copy

Five lines: the table (`R/config-parameters.R:36`), `R/engine-objective.R:175` and `:177`,
`R/engine-walk.R:145`, `R/bias-adjustment.R:733`.

* **New engine, objects made after it**: setup, fit (584.821035674, as before), estimates
  (labels identical, `engine_name` `rdev_est[...]`), data weights, check, diagnose,
  report, summary, phases by the new name, save and read, random effects, `simulate()`:
  all work. `phases = list(rdev_y = )` stops with "unknown parameters: rdev_y", which
  should name `rdev_est`.
* **A fit stored before it**: valid; `opal_estimates()` and `init_from()` identical;
  everything that needs the runtime stops with `opal_engine_inputs_changed`, as after any
  change of the engine; `opal_compare()` crashes (4). Its `opt` does not attach to a new
  object ("does not match the active parameter layout"): translate the names there.
* **Silent**: the message `opal_setup_bias_adjustment` no longer comes on the new engine.
  `.opal_bias_blocks` (`R/bias-adjustment.R:14`) has `"rdev_y"` for both engines, and
  finds no deviations. `R/lambdas.R:154` to `158` has `"init_rdev_a"` the same way.
* **0.2.0's engine breaks**, as the notes say: the table has one column of engine names
  for both engines. Setup then makes a parameter list without the deviations, the fit
  stops with "object 'rdev_y' not found", and stored 0.2.0 fits, `init_from()` and
  `opal_from_legacy()` stop with "No parameter for 0.2.0 field 'rdev_y'". With that copy
  6 of 13, 11 of 17, 11 of 24 and 14 of 44 tests of `test-names-v7.R`,
  `test-compare-v7.R`, `test-engine-objective.R` and `test-values-v7.R` fail.

So the rename needs first a second column (or a list of old names) in the table, then
the five lines, the two message tables, the phases error and the attachment. B3's own
code needs nothing, as claimed. "The engine's names are only in `.opal_parameter_spec`"
is true of B3's files, not of the engine.

## Design

* **One list of quantities: yes.** The table of elements of `R/opal-names.R` is filled
  from the configuration for the new engine and read by estimates, labels at bounds,
  comparison and start values. One list of terms likewise. Eleven branches on the engine
  were added in nine files, each at a reader; none inside the shared code.
* **Second paths that should be one**: `init_from()` by position and by name (6, and the
  cause of 1); `opal_compare(parameters = TRUE)` by position for 0.2.0 alone and by label
  otherwise; `delta` over all fits for 0.2.0 alone and over comparable ones otherwise (two
  0.2.0 fits of other data get a `delta` while `what = "objective"` says "index" beside
  it). All three are kept apart by "0.2.0 as today"; they should fall together at #309.
* **Simpler (R51)**: `.opal_match_vectors()` by an explicit list (5); the three functions
  that name a sample (`mean_bin`, `squares`) could go when the tables carry year and
  fleet (3); `.opal_bias_by_time_v6()` and its twin exist only for one message.
* **Later parts**: nothing blocks. Part C: draws are stored under engine names, so the
  rename before C is right; profiles and grids can address a parameter by label through
  `.opal_named_rows()`. #302: the unit of q is one entry of the rules list and one unit
  function. #303, #311: the comparison reads only `objective_terms`. #360: ages in labels
  and keys come from `min_age`, so age 0 needs nothing. #361: a shared deviation is one
  row that names its steps; the count of deviations in the recruitment term is by
  element and should be looked at again there. #398: the same table of elements. Areas
  and sexes: labels carry version and group and stayed unique with partitions.

## Not checked

`opal_data_weights()` against a calculation of my own, `opal_config_mismatch` in detail,
times, help, CONFIG-SPEC and NEWS (the other reviewer's). The four large models. Two
steps a year in `init_from()`. Mistakes on purpose in the changed tests. R 4.5.

## Files

Scripts and outputs: `/tmp/claude-0/s/001378285473/scratchpad/design-check/names/`
(`common.R`, `n1.R` names, `n2a.R` to `n2d.R` fits, comparisons and start values, `n3.R`
breaking, `n4.R` default engine, `n5.R` bounds, `r1.R` to `r3.R` and `t1.R` the rename;
`fits.rds`, `d-base.rds`, `d-head.rds`). The copy with the rename:
`/tmp/claude-0/s/001378285473/scratchpad/design-check/src-r`.

## Check of the fixes

Head b9482067 against 8bee2ff3, rulings in `triage.md`. Libraries of my own: the head, and
a copy of it with the rename. Everything was run unless marked "read". The worktree is
unchanged.

**Result: my findings are fixed. One thing that the fixes broke has to be said or changed
(A); one gap is left in D1 (B); three nits.**

### What the fixes broke

**A. Every fit of the new engine stored with `dev` as it is now stops working with this
branch.** A new-engine fit made and saved with c8b95748 and read with b9482067:
`opal_report()`, `opal_diagnose()`, `opal_rtmb()`, `opal_data_weights()` and
`opal_read(rebuild = TRUE)` stop with `opal_engine_inputs_changed` ("made with another
version of opal's new engine"); `opal_check()` and `opal_estimates()` still work. With
8bee2ff3 all of them worked on the same file. The cause is the mark of D1 (read): the
attribute `engine` on the parameter list is part of what the object is compared with when
it is rebuilt (`.opal_model_from_inputs()`, `R/opal-object-v7.R`). The engine itself did
not change, so the message is not true here. Neither `notes.md` nor `pr-draft.md` says
it. *Fix*: leave the attribute out of that comparison, or put the mark where the
comparison does not read; if stored fits may be lost at this stage, say so in the draft.

### Left open

**B. D1 holds only while the list keeps its attribute.** `fit$fit$parameters`,
`x$parameters`, the list after save and read, after `modifyList()`, and the runtime's
`parList()` are refused with the call `init_from(cfg, fit)`. The same list after
`[names(.)]`, `c()` or `lapply(., identity)` has lost the attribute and is placed as
before (30.71, 27.386, 48.322, 27.386 for a fit of 30.71, 21.46, 30.447, 21.093), with
no message. A fit stored before this branch has no mark either. Enough for the ordinary
call; a user who edits the list first is not protected. A cheap second net: such a list
has no element of 0.2.0's that the new engine never has, or the reverse (read: not
looked for).

### My findings

| Finding | Found |
|---|---|
| D1 | Fixed for the list as it comes; see B |
| D2 | Fixed: the penalty (6e-266, 1e-208) is no longer named. The same default-preset model on both engines still has `delta` `NA`, now for "length composition": the form of the constant, as ruled (S1) |
| D3 | Fixed. Index values or samples exchanged between years: `NA`, named. Other catches (0.067), fixed `sigma_r` (12.20), bias adjustment (5.04): `delta` given, named in `other_data` and in `opal_compare_other_data`; one switch, `.opal_other_data_comparable`. Steepness: `delta`, not named, as designed. Two fits of 0.2.0 with other catches: `delta` as always, `other_data` says "catch" with `what = "objective"` |
| D4 | Fixed: in the copy with the rename, a comparison with a stored fit stops with `opal_engine_inputs_changed` and its call, in either order of the fits |
| D5 | Fixed: `.opal_former_names`, empty now. With `c(rdev_est = "rdev_y")` in the copy a stored fit has identical labels and values and keeps `rdev_y[...]` as `engine_name`; `init_from()` works |
| D6 | Fixed. From a fit of 0.2.0 and from one of the new engine alike: into fleets `(b, a)`, years 2003 to 2014, fleet `a` only, fleets `(c, a, b)` and a length grid of 5 cm, every value is in the row of its name (0 wrong of 20 each), what has no row or no value is said, and the values on the other grid give the same estimates back. Into the same layout the result is identical to `dev` |
| D9 | Fixed: `NA` for weight compositions and initial recruitment |
| D11 | Fixed: one index value of twelve changed by 3e-6 is noticed |
| Random effects (S3) | A fit with random deviations against the penalised one: `NA`, "random effects" |
| `init_from_fixed` (S4) | A fixed steepness of `cfg` replaced by the fit's: said, on both paths; the three statements of the message, copied, give 0.7 back |

**Default engine against `dev`**: the 21 results of before, 19 `identical()`. The two that
differ: the error text of a wrong `what`, and `init_from()` into other years, which is
the ruled change of D6 (by year, two messages).

### The rename, with the table of old names

In the copy: the table row, `.opal_former_names`, and four lines of the engine
(`R/engine-objective.R` 175 and 177, `R/engine-walk.R` 145, `R/bias-adjustment.R` 733).
New objects fit to the same objective (584.821035674). Still for the next pull request:
* a name per engine in `.opal_parameter_spec`: with one column 0.2.0's setup drops the
  deviations, its fit stops with "object 'rdev_y' not found", and its stored fits with
  "No parameter for 0.2.0 field 'rdev_y'";
* `.opal_bias_blocks` (`R/bias-adjustment.R:14`): the message `opal_setup_bias_adjustment`
  is still lost on the new engine without a word;
* a stored `opt` does not attach ("does not match the active parameter layout"), and
  `phases = list(rdev_y = )` says "unknown parameters: rdev_y": both can read
  `.opal_former_names`;
* stored fits need the runtime made again in any case (the guard), so only names, start
  values and checks survive the rename.

### Cuts

The fixes changed `R/` by +403 and -166 lines. What can go with no result changed (read):
* `.opal_other_data_comparable` and its branch in `.opal_compare_objectives()` (about 6
  lines) once the project lead has decided; until then it is the one switch asked for.
* `init_from()` has two ways and now a third function that decides between them
  (`.opal_init_same_rows()`, 18 lines, plus `place()` in `init_from()`). By name gives
  the same rows wherever a fit has names, so the position path is needed only for bare
  lists and fits without a configuration: the decision could be "has names", and
  `.opal_init_same_rows()` go, if identity with `dev` to the last digit is given up for
  equal layouts (I did not measure how far the two ways differ there).
* `.opal_fit_bias()` and `.opal_named_bias()` (about 30 lines) serve the one message
  `init_from_bias_kept`; they go with #373.
* `rows()` inside `.opal_check_fit_config()` (9 lines) exists for the half sentence "only
  in the order of rows"; the message without it is still right.

### Nits

* "'catch' (catch) and 'sig' (sigma r) has other values": "have" for several fits.
* By position (same layout) a fit with a bias adjustment of 0.5 into a `cfg` with 1 gives
  no `init_from_bias_kept`; by name it does. As on `dev`.
* `opal_compare(new, stored, what = "diagnostics")` also stops at a stored fit that cannot
  be evaluated, though it needs no term.

### Not checked

The last commit's two cases (a sample in a step without catch; a fit without bias rows),
seasons and weight compositions in the term tables, the 13 new tests and the suite: the
other reviewer's part, and not run here.

Scripts: `/tmp/claude-0/s/001378285473/scratchpad/design-check/names/` (`g1.R` to `g5.R`;
the copy with the rename is `../src-r2`).
