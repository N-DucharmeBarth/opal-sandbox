# Readable and internal names of parameters (#301): notes

Branch `301-parameter-names` from `tmp-301-mcmc` 8f3582cd, on the fork as `tmp-301-parameter-names`. The design went to the
orchestrator first; `decisions.md` is the task.

## What was done

* **`names = c("readable", "internal")`** in `opal_profile()`, `opal_phases()` and `opal_jitter()`; read by one function
  (`.opal_names_choice()`). On 0.2.0's engine nothing changes; an explicit `"readable"` is an error there.
* **`R/parameter-names.R`** (new): the argument, the search for a name, the text for a wrong one, the table. The three functions
  share the search in the list of elements that `opal_estimates()` is made from (`.opal_fit_elements()`).
* **Profile.** Stored by readable name with an element `internal` (vector, place, members, values on the engine's scale) and
  the form that was asked for. `.opal_profile_shown()` turns it into either; `opal_derived(names = )` and `plot_opal_profile(names = )`
  use it, by default with the form that was asked for. In the internal form the result has `element` and `mapped_elements`, as on 0.2.0's engine.
* **Phases.** A parameter, a quantity (`selectivity_length`, `selectivity_age`) or a label. The list that is returned and stored has
  internal names; it prints with readable ones (class `opal_phases`, 25 lines; `opal_update()` stores the plain list), and `summary(x)` lists phases so.
  With `names = "internal"` it is a plain list as before.
* **Jitter.** The same search. `scale` and the starts stay internal in both forms.
* **`opal_parameter_names()`**: without `x` 59 rows from `.opal_parameter_spec` and the slots of the form registry; with a model
  one row for each element. The help page has the first table, made when the documentation is made; a test compares both.

## Choices to look at *(proposed)*

1. **An element of a vector.** The internal form takes `parameter = "rdev_est", element = 3`, as today's engine. `"rdev_est[3]"` in one
   text is refused with both meanings: `opal_estimates()$engine_name` counts the estimates, so where one is fixed or shared it is another
   deviation. Left out, `element` is 1, as today.
2. **One estimate named twice** with different numbers (`recruitment_deviation = 2` and one year in phase 3) is an error; the narrower name
   does not win.
3. **The meanings are not a column of `.opal_parameter_spec`** but a vector beside the rest of the names: the engine's signature
   covers that table, so a reworded meaning would have made every stored fit look like one of another engine. The signature is that of 8f3582cd.
4. **Points of a profile** print what they hold by readable name; `pinned$at` has both.
5. A configuration given to `opal_parameter_names()` is set up for the new engine. For 0.2.0's names give the object.

## #398 and `opal_par_index()`

`opal_parameter_names(x)` has no values, only names. The complete table of #398 can take the same rows and add its columns;
nothing here is a second way to them. `opal_par_index()` stays for 0.2.0's engine, whose matrices it writes as `par_sel[1, 2]`. On the new
engine `place` and `engine_name` say all that it does, so #311 can leave it out there.

## With #361 (`tmp-361-deviation-map`)

A merge conflicts in `R/opal-sensitivity.R` (`.opal_profile_estimate()`) and `dev/CONFIG-SPEC.md` (which conflicts without this
branch too). Whoever is second: `.opal_rows_named()` looks for a label in `label` only and needs `also` too (their
`.opal_named_element()`), and `.opal_shared_labels()` replaces `also` where several rows share an estimate.

## Checks (head 189eafd, base 8f3582cd)

* Whole suite, one process per file: 216 files, 55,288 passed, 0 failed, 46 skipped (a few because opal was loaded and not installed, such as chains in processes of their own). It ran on 898fa80 and found two older tests that did not know
  the new function and argument: `test-spec-301-gate.R` (list of exports) and `test-profile-points-v7.R` (a mock without `names`, a made-up
  result without `labels`). Both are adapted in 189eafd, which changes nothing else, and were run on it. No expectation was changed there.
* Extended: `test-names-models-v7.R` 59, `test-values-v7.R` 320, `test-plots-configured.R` 238 passed, 0 failed or skipped. The first
  ran on f28f99e, before the print of phases and the wording of the table; not repeated.
* `R CMD check` (898fa80, no manual, vignettes or tests; `--run-donttest`): 0 errors, 0 warnings, the 2 known notes.
* The engine's signature is that of the base, so stored fits are not affected.
* Mistakes on purpose: 24 on f28f99e and 3 in the print of phases, all noticed at first by `test-parameter-names.R`.

## The rulings on the review of 189eafda

f45de1b1 (`301-profiles-grid-mcmc`) is merged, without conflicts.

| Finding | Done |
|---|---|
| A1 | The internal form of an older stored profile is made from its points; if one of its values was not fitted, the error `profile_no_internal` says to run it again |
| A2 | "the larger, the less overdispersion" |
| A3 | `parameter_twice` of `opal_phases()` gives the two calls of `parameter_values()` for the configuration; a test runs them. Not for an estimate that several elements share, where a call for one row would be wrong |
| N1 | A year, age or number that the model does not have: the first and the last label |
| N2 | `summary()` names the labels where only a part of a parameter is freed, by the function that `print()` of the list uses |
| N3, cut 1 | One text for a name that is not readable, `.opal_no_readable_text()`; that of the profile is gone |
| N4 to N7 | Units of slots, creep as a share of the first value, "about 95%", a sentence on what no engine estimates |
| Cut 3 | The line on dimensions is gone |
| Tests | The axis `rdev_est[4]`; 8 more mistakes on purpose, 6 noticed at first, 2 after additions to the tests |

**Checks on 93e6e44e** (frozen for Gemini): whole suite with opal installed, one process per file, 216 files, 55,342 passed, 0 failed, 42 skipped;
the chains in processes of their own ran. Extended `test-names-models-v7.R` 59 passed, 0 skipped. `R CMD check` (no manual, vignettes or tests;
all examples) 0 errors, 0 warnings, the 2 known notes. The engine's signature is that of 8f3582cd.

## Gemini's review of 93e6e44e (2027-01-01)

`301-profiles-grid-mcmc` 0d78cec3 is merged; one conflict, in the table of messages of `dev/CONFIG-SPEC.md`.

| Finding | Done |
|---|---|
| 1 | `print()` uses the readable names only while the list has the vectors and lengths it was made with; else it prints the plain list |
| 2 | No generated calls: words in the error, and a last example in the help of `opal_phases()` that a test takes from the page and runs |
| 3 | The values of the components go by place |
| 4, 5 | A fixed element beside random ones is fixed, in all three functions; what `opal_jitter()` proposes leaves random effects out, and the other form of names is not proposed where it is refused too |
| 6 | One way for both kinds of names on the new engine (`.opal_phases_named()`); internal names get the same errors. 0.2.0's engine keeps its code |
| 7 | The widths are half-widths at half height of each normal curve; "length or age" for slots with one name; 95% and 5% for a shape of 1; no internal name on the new engine for what only a later form has (`selectivity_at_age`). A test compares the words with the curves |
| 8, 9 | The range has estimates only, also with a version before the name; "held" where one element of several is |
| 10 | Every key against `opal_estimates()` in a model with half years, slots, fleets, initial ages; the scale of every slot |
| 11 | Small letters; the help says how `label` counts where an element has no name |
| Question 2 | One sentence in the help of `opal_phases()` |

10 more mistakes on purpose, all noticed at first. `test-rdev-est.R` and `test-profile-points-v7.R` ask for the text with a small letter now.

**Checks on 3cfe2db9**: whole suite with opal installed, one process per file, counted from testthat's results: 216 files, 55,471 passed, 0 failed,
42 skipped. Extended `test-names-models-v7.R` 59 passed, 0 skipped. `R CMD check` (no manual, vignettes or tests; all examples) 0 errors,
0 warnings, the 2 known notes. The engine's signature is that of 8f3582cd.

## The last check (three nits), head 0464cfb6

The nearest name is taken from the estimates that the function takes; `opal_profile()` says when all estimates of a name are random; a model without
such an estimate has a text of its own; the sentence in the draft. Two more mistakes on purpose, both noticed. Ten files concerned run again
(names, profiles, phases, starts, gate, rename): 2,042 passed, 0 failed or skipped. The whole suite and `R CMD check` were not repeated. Pushed as
`tmp-301-parameter-names` and as `301-parameter-names`, the branch of the pull request.
