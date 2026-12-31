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
