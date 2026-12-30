# Review of part B2 of #301 (fits), usual reviewer

Head a857378b against 103bd2cf. Own installs of both commits. "Run" unless marked "read".

**Result: nothing blocking, one should-fix (a test), six nits. I found no wrong number.**

## Blocking

None.

## Should fix

**S1. No test notices when `opal_check()` judges the start and not the fit.** In
`.opal_model_diagnosis()` (R/opal-validation.R) I changed `.opal_numeric_pass(parameters, inputs)` to
`.opal_numeric_pass(x$parameters, inputs)`, so the population is that of the start. `test-values-v7.R` and
`test-spec-301-{check,fit,order,phases-profile,settings}.R` all pass.
*Effect*: the code is right today. With the mistake, a model that starts at a B0 of 120 (`engine_config()`), where
the catches cannot be taken, and ends in a sound fit fails its check; the reverse, a bad fit from a good start,
would pass.
*Fix*: one test with that model: `opal_diagnose()` of the unfitted object fails, the check of the fit passes and its
`max_harvest` is that of `opal_report(fit)$largest_harvest_rate`.

## Nits

* **N1. `scale = 1` does nothing in the spec tests.** Under testthat edition 3 (DESCRIPTION) `expect_equal()` ignores it
  and warns "Unused arguments (scale = 1)", 53 times over `-fit`, `-order`, `-phases-profile` and `-save`. The
  tolerances are relative, not absolute as written. I ran the 53 comparisons with absolute differences: all are
  within the written tolerance. Fix: `expect_lt(abs(a - b), tol)` through a small helper.
* **N2. Two more mistakes that these files do not notice.** (a) `of_biology()` in `.opal_check_values_v7()` reading only
  the *last* version (the first only is noticed, by the author's mutation; I did not repeat it): put the bad value in version 1
  once. (b) `settled` in `.opal_bias_engine_inputs()` in reverse order: use unequal bias values where one of them is
  named by its deviation. A third, a steepness limit of 0 instead of 0.2, was not noticed in these files either.
* **N3. Stale name.** The comment above `.opal_check_values_v7()` (R/opal-values-v7.R:64) names
  `.opal_biology_checks()`, which does not exist; it is `.opal_diagnosis()`.
* **N4. A fleet that finds little stock warns although its fit is sound.** All catches and B0 of `engine_config()` times 0.001
  (vulnerable stock below 1 unit, largest rate 0.21): the fit passes and warns "0.0001% of the catch"; times 0.0001 it fails
  `harvest_penalty`, where 0.2.0 passes. This is the 1e-6 in the denominator and is as decided (R29, R53). But
  the message then gives advice that does not help (units, lower bound of B0), and the help of `opal_diagnose()` only
  says "a fleet with almost no fish". Suggest a phrase in the help: less than about 1 unit of vulnerable stock.
* **N5. Attaching a wrong point** says "`obj` does not reproduce `opt$objective`": `obj` is not an argument of
  `opal_attach_fit(x, opt)`. The same on 0.2.0, so only if the texts are touched anyway.
* **N6. The warning on a weight of 0** ends "fix the corresponding parameters with parameter_values(estimate =
  FALSE)", which does not run as copied. It could name the parameter, e.g. `parameter_values(cfg,
  "length_comp_theta", estimate = FALSE, ...)`.

## Confirmed

* **The fit is right.** Own plain-loop model with index, compositions, priors, recruitment density and own Laplace
  approximation (Newton for the modes, half the log determinant), on the made-up `engine_config()`:

  | Case | Objective, own minus opal | Gradient | Estimates (own optimiser) | Standard errors |
  |---|---|---|---|---|
  | default preset, Dirichlet-multinomial | 0 | 6e-9 relative, away from the optimum | 1e-5 SE | all but two within 1e-3 relative (*) |
  | legacy preset, Dirichlet-multinomial | 5e-6 | 3e-6 | 2e-5 SE | within 3% by a coarser finite difference, not looked into further |
  | default, recruitment random | 3e-9; modes 1e-10 | 1e-5 relative | not run | opal's own Hessian of the marginal, 3e-12 |

  (*) My standard errors come from finite differences. The two are q (0.6%) and the last deviation (7%), whose exact value
  is 0.6, the prior's SD, because no data inform it; opal gives 0.6. The first version of my model had the
  concentration as n x theta; opal's is theta (the saturating form, as its source says). I corrected mine.
  Multinomial fits of this model end where the cap acts and fail their check, as they should; there my model has
  no cap, and I draw nothing from the comparison. Legacy preset with random effects: started, stopped, not compared.
* **Phases.** Two phases with B0 and the deviations held, `prior_mapped_only` on and off, penalised and random, legacy preset:
  each phase's objective equals that of 0.2.0 to the 9 decimals printed (one last digit apart). So the corrected sentence
  on R9 and #281 is true of 0.2.0.
* **Default engine unchanged.** 30 calls on base and head (fit, no check, check, report, diagnosis, start diagnosis,
  random effects, weight 0, catches times 8, 13 attachments, of which 11 are refused): identical values, messages, warnings,
  errors and printed output; only times and record ids differ. Files saved by one commit are read and checked by the other.
  The base reads a fitted file of the new engine with a warning and refuses to check it.
* **Checks.** B0 fixed at 400 to 40 on both engines: verdicts agree while the catch can be taken. At 165 0.2.0 fails (rates
  summed over fleets just above 1) and the new engine passes (largest rate at age 0.976), as decided. Below that the new
  engine fits, warns and fails where 0.2.0 stops at the start. No bad fit passed. A catch below 1 cannot slip through
  the `pmax(1, catch)` of `catch_reconstruction`: where the cap cuts it, the penalty fails first (read, by its formula).
* **Attachment.** Wrong objective, parameter, length, names, NA, bound and a foreign fit are refused with the text of 0.2.0.
* **Compression and settings.** User's compression 0 and 1: identical estimates and objective. All 12 settings of TMB are
  back after a fit, a failed set-up and an error inside; I did not interrupt a fit by signal.
* **R 4.5.3 and 4.6.2.** Fits (penalised and random) saved on each are read on the other: same report (1e-12), same checks,
  refit within 4e-10, attachment works.
* **Messages.** The advice on `initial_bias_adjustment` and on `recruitment_bias_adjustment` works when copied. Two indices
  that share one q, one with weight 0: rightly no warning.
* **The four corrected spec tests.** All four corrections are right (3.29e-7 recomputed; the other three read against
  code and ENGINE-SPEC), and `-fit` and `-check` still notice my mistakes in what they test.
* **Tests.** The files on objects, fits, phases, bias, bounds, lambdas, starts, `spec-301-*` and `values-v7`: 5,901 checks,
  0 failures, 2 skipped.
* **Mistakes on purpose.** 21 applied, 17 noticed; not noticed: S1, and the three of N2. Two more did not match the
  code text and were not applied.
* Help, NEWS text, ENGINE-SPEC and CONFIG-SPEC changes read against the code: they agree, apart from N4.

## Not checked

The large models and all times and memory in the PR text (Opakapaka, `io_yft`, `wcpo_bet`, case studies); extended
tests and those against 0.2.1; the whole suite; `R CMD check`; fits with partitions; interruption by signal; own
calculation of catch in numbers or `initial_f` in a fit.

Scratch: `/tmp/claude-0/s/001378285473/scratchpad/r301-or/b2*` (not deleted).

# Check of the fixes, head f85e1f80 (on a857378b)

All below was run on my own install, unless marked "read". **No number is wrong and the default engine is unchanged but for
the two announced texts. Two things have to change (C1, C2), both small.**

## Has to change

**C1. "With random effects and no fixed effect there is no runtime" is not true.** It is in ENGINE-SPEC R53 (l. 965-970), in the
comment above `.opal_check_estimates_any()`, in CONFIG-SPEC's row `fit_nothing_estimated`, in `notes.md` ("For part C") and in
the error, which then leaves out `opal_report()` and `opal_diagnose()`.
*Reproduce*: `estimate` TRUE for `recruitment_deviation` only, `random` TRUE, new engine.

| Model | Fixed effects | Runtime |
|---|---|---|
| `engine_config()` | 0 | works, Laplace value 379.9757; `opal_report()` and `opal_diagnose()` (passes) work |
| the same, weight 0 on compositions | 0 | works, 18.9502 |
| Opakapaka | 0 | works, 67414.99 |
| `s301_config()` | 0 | "Newton failed to find minimum" |
| `s301_config()` with B0, or with q, estimated | 1 | the same failure |
| `s301_config()` with recruitment weight 1 | 0 | works, -1.5462 |
| `engine_config()` with recruitment weight 0 | 0 | the failure of `s301_config()` |

So what fails is `s301_config()`, whose recruitment weight is 0 (the deviations have no density), not a model without fixed effects.
*Effect*: no wrong result, but part C would be built on it: a grid or profile point with only random effects free does have a
Laplace value.
*Fix*: correct the four texts; let the error name the two functions in both cases; use a model with recruitment weight 1 in the
test. That such a point is evaluated by `opal_profile()` and `opal_grid()` can stay.

**C2. The warning on a weight of 0 is false for a shared parameter, and its new call then breaks the configuration.** Should have
been in my first report: I saw the warning there and passed over it, because 0.2.0 has it too.
*Reproduce*: `engine_config()`, `share = "th"` on both rows of `length_comp_theta`, weights 1 and 0. The two are one parameter
(one map level), which fleet a informs. The warning says fleet b's is unidentified and to run
`cfg <- parameter_values(cfg, "length_comp_theta", target = "b", estimate = FALSE)`; `opal_setup()` then stops:
"elements sharing 'th' differ in estimate".
*Fix*: in `.opal_warn_unidentified()` compare parameter and map level, not parameter and position. On 0.2.0 the warning is as false
as before; its text may stay. With both weights 0 the two calls work.

## Nits

* **C3.** The list in the phases error can fail when copied: with B0 and the deviations free only, `phases = list(log_B0 = 2)` gives
  "Use phases = list(log_B0 = 2, rdev_y = c(2, NA, 2, 2, 2))", which stops with "Phase numbers must be contiguous". Leave the
  list out when no phase 1 remains.
* **C4.** Mistakes in the new code that the tests do not notice: the version left out of the call (it then fixes every
  catchability; test two indices, one with weight 0); "and n more" never said; on 0.2.0 the last parameter named instead of the
  first; a phase number given to a fixed element (the NA). And the test for N2(b) uses the deviations in reverse
  order, so `rev(seq_along())`, my mistake of last time, gives the right answer there. Use an order such as 2, 3, 1.

## My points and the Fable reviewer's

| Point | Result |
|---|---|
| S1 | Fixed; my mistake (the start judged) is noticed |
| N1 | Fixed; `expect_within()` is absolute, checks names and length, and fails on NaN |
| N2 | Last version only: noticed. Steepness from 0: noticed. Bias adjustment: by row noticed, reversed not (C4) |
| N3, N4, F7 | Fixed (read) |
| N6, F6 | The calls work as copied for: two indices (one or both at weight 0), an additional SD, two versions of q in time, compositions, everything at weight 0 (five calls and "1 more"; the rest is named the next time). Exceptions C2, C3 |
| F1 | Fixed. `opal_fit(x, start = )` from log_B0 + 0.5 ends within 4e-13 of the first fit; `parameter_values("B0", init = 1500)` ends 1.02 higher: another model, as the text says |
| F2 | Stops in plain words, also with Newton steps; report and diagnosis work. Random effects: C1 |
| F3 | One path. 60 cases on 0.2.0 at 103bd2cf and here: right and wrong `opt` (class, text, order of refusals), non-portable content, diagnostics, check arguments, a random start, a cache of one, a fit attached again; without and with random effects. All identical: conditions, stored values to the last bit, number of runtimes in the cache. The new engine gives the same conditions in all of them |
| `.opal_cache_suspended()` | Nothing refers to it any more. The attach no longer calls the constructor that stored a second runtime, and the counts above confirm it |
| Test of the attach | As strict as before: 7 mistakes (retry from the wrong start, any error retried, noisy `gc()`, record without the error, start not checked, full text kept, first try from the fitted effects) are noticed on the old and the new version, by the same number of tests with the same titles |

**Mistakes on purpose**: 22 on the changed code and what it calls, beside the 7 above, each with the test files of its topic. 16 noticed;
not noticed: the five of C4, and one in a line that this branch did not change (`value.best <- Inf` left out of the attach). One more, the catch warning left out,
is among the noticed; it had not been applied last time, because `opal_attach_fit()` is a wrapper of `.opal_attach_fit()`.

## Claims of `pr-draft.md`

* Opakapaka, 127 parameters, both engines: objective 2e-12, estimates 2e-14 SE, SEs 6e-13. As in the table.
* `wcpo_bet`, bundled inputs: 92360.151990096 on both from `log_B0` = 15, both pass; from the bundled 12 the new engine ends at the
  same value and 0.2.0 stops at the start (rates sum to 2.07 in step 132). As stated.
* Default engine: my 30 calls of the first review again, identical to 103bd2cf but for the text on a weight of 0.
* Not repeated: the other rows, EPO bigeye, times and memory, whole suite, extended tests, `R CMD check`, R 4.5.3 at this head.
  I ran `values-v7`, `object-v7`, `opal-phases`, `lambdas`, `attach-random-start` and five `spec-301` files: no failure.

# Second round

Only the difference f85e1f80..0d27ad28, on my own install. Run unless marked "read".

## Blocking

None.

## Should fix

**D1. One clause of ENGINE-SPEC R53 is not true as written** (l. 970): the inner optimisation "fails when the deviations have no
density, at a recruitment weight of 0". It *can* fail. `engine_config()`, only the deviations free and random, recruitment weight 0:
all five free fails; with the last one fixed (no data inform it) the runtime gives 373.3445, with the last two fixed 377.4543.
What matters is a deviation that neither a density nor data inform. Suggested: "(it fails when a deviation has neither a density
nor data that inform it, as the last one at a recruitment weight of 0)". The row "F2" of `notes.md` says the same. No code changes.

## Nits

* **D2.** In the case where the runtime fails, `opal_report()` and `opal_diagnose()` stop too ("Newton failed ..."), though the
  sentence before says that they "give its values" and the error of `opal_fit()` names them. Their message says why, so a half sentence in
  the specification is enough.
* **D3.** The five-call limit can cut a shared set in two. With indices and fleets at weight 0 and one label `share` over several rows
  (4 of my 220 random configurations), the five printed calls fix some of the rows and the last is hidden in "and 1 more";
  `opal_setup()` then stops with "elements sharing ... differ in estimate". Print all the calls of a shared set, or do not cut.
* **D4.** On 0.2.0 with `lf_switch = 1` (multinomial, which reads no dispersion), an estimated `log_lf_tau` shared by a fleet of weight 0
  and one of weight 1 is no longer named, though nothing informs it. The old warning was right there by luck: with weights 1 and 1
  neither version warns. This is the only warning lost.
* **D5.** Mistakes that `test-lambdas.R` and `test-values-v7.R` do not notice in the new function of 0.2.0: `log_cpue_tau` ignored, the
  weight compositions judged by the fleets of the length compositions, `cpue_switch` ignored. And one in the phases advice that
  has no effect I could find (a wholly fixed parameter listed too).

## The five questions

1. **Warning on a weight of 0.**
   * *0.2.0's path*: old and new code on 29,920 combinations: every pattern of weights 0 and 1 for two indices and two fleets; free,
     shared, partly and wholly fixed maps of q, extra SD and dispersion; one value for all indices; and 11 data sets (CPUE switch 0 or
     absent, LF switch 0, 1, 2, 3 or absent, an index without rows, a fleet without samples or with sizes of 0, a third index).
     Compared with the truth, whether the objective moves when the estimate is moved. The new code is right in all but the 272 of D4.
     It differs from the old in 6,420, only where a value is shared by the map or is the only one, and never names more than
     the old. The advice names another parameter than before in 1,241 with the same list; the new one is an estimate in question.
     Weight compositions were not in these data (read: the same code).
   * *New engine*: 220 random configurations, 3 indices and 2 fleets, one in five without samples of a fleet: the names given are exactly the uses of
     the estimates that do not move the objective. The printed calls work in all but the 4 of D3.
2. **Printed `phases`.** 20,000 random requests to `.opal_phase_sets()` (2 to 5 parameters, vectors, partly and wholly fixed and shared
   elements, one or two random effects, 2 to 4 phases): 3,876 gave advice. All 3,876 lists run as copied, keep the order in which the fixed effects are
   freed and which are freed together, and have the random effects in the last phase. Phases that the move empties are closed up.
3. **Specification.** CONFIG-SPEC is true. ENGINE-SPEC is true but for D1 and D2.
4. **`opal_attach_fit()`.** An empty `opt`, a non-empty one and a wrong type are refused with `opal_fit_nothing_estimated` when nothing
   is free. Own fits attach, on both engines, without and with random effects, and with B0 as the only estimate. An empty `opt` on a
   model with estimates is refused by its layout, as before. A model saved and read again gives the same error.
5. **New tests.** 23 mistakes, 19 noticed by the files of their topic or by `test-informing-checks.R`: position instead of map level on each engine, a sharing fleet without
   data counted, the single value, fixed elements, the first name, version left out, the count of further calls, phases not renumbered, a fixed deviation given
   a phase, the user's list dropped, the bias adjustment reversed or by row, no check at the attach, the error without its advice.
   The other four are D5.

Default engine: the 30 calls of the first review again, identical to 103bd2cf but for the text on a weight of 0.
`pr-draft.md` and the NEWS entry on the warning agree with what I ran. Whole suite and `R CMD check` not repeated.

**Ready for Gemini**, once the clause of D1 is corrected; that needs no further check by me. The nits can wait.

# After Gemini's review

Checked: 42470ee1..5611a1d2 (the merge has the files of aad96fff). R 4.6.2, own libraries of the tip, 42470ee1 and 103bd2cf.
No code changed.

**Blocking**: none.

**Should fix**

* **E1. An index with two catchability versions, one without observations: a weight of 0 leaves that version free, and nobody is told**
  (new engine; finding 5 is corrected only for an index without any record). `.opal_uses_without_records()` skips an index as soon as it has
  one record, and `.opal_weighted_uses()` knows only the versions of records. Input: `vary(cfg, "catchability", "cpue", by = by_blocks(2003))`,
  observations of 2001-2002 only, weight 0.

  | Estimated | 0.2.0 names | New engine names |
  |---|---|---|
  | second version | CPUE index 2 | nothing |
  | both | CPUE index 1, CPUE index 2 | index 'cpue'; its call fixes the first version only, and the next run says nothing |

  Same at 42470ee1. Proposal: compare pairs of index and version with the records, not indices; and a test with this input.
  It does not change a result: the free version has no information on either engine.

**Nits**

* E2. A `length_comp_theta` row whose `target` is NA is accepted by `opal_setup()`. When it shares with a named fleet, the printed call leaves the NA row
  out and `opal_setup()` then refuses the result (`setup_share_conflict`). Such a model is not sound (the fleet has no dispersion; with the
  Dirichlet-multinomial the new engine cannot be built, "Not compatible with requested type"), so the check belongs in `opal_setup()`, for an issue.
  For catchability the question does not arise: a version of NA and any target are refused.
* E3. The new test of `get_bounds()` passes with the old `get_bounds()`: for a model with random effects only `obj$par` is an empty
  vector with names, which the old code handled. Only `check_bounds()` and `check_estimability()` failed. The two changed lines of `get_bounds()` are harmless.

## The questions

1. **Printed calls.** 1,200 random configurations on both presets (4 indices, 2 of them outside the model's years, 2 fleets; two versions of q; weights 0
   and 1, used or not, one or two shared sets; fleet without samples), and 300 more on an earlier set of inputs: every printed call
   runs, `opal_setup()` takes the result, no warning is left, and no estimate that moves the objective was fixed. What E1 leaves free is not named.
   Bias adjustment: 240 random models (120 per preset; rows of one or both blocks missing, shared and partly fixed deviations):
   208 warnings, all lines run and leave no warning; where deviations are shared, 1/m as the text says leaves none either. Longest text 1,219 characters, as the notes say.
   Rows for partition groups, which the calls do not name, are refused at this stage.
2. **`.opal_uses_without_records()`.** Compared with whether the objective moves: no false warning in the 1,500; 12 missing, all of the kind of E1.
   q shared with a fitted index is right.
3. **Values.** 30 calls per engine. 0.2.0 against 103bd2cf and 42470ee1, and the new engine against 42470ee1: identical but for times, time stamps and the identity made from
   them, and against 103bd2cf the known text. 0.2.0's warning on 29,920 combinations: right in all, the 272 of D4 too; never more than the old one named.
   Phases: 3,876 printed lists of 20,000 requests, all run and keep the order.
4. **Fixes taken out.** 24 mistakes over findings 1 to 12, 23 noticed; the other is E3. (Finding 13 is help; it agrees with `.opal_engine_functions`.)

Files touched, with extended tests: 995 checks, 0 failures. Whole suite, `R CMD check` and R 4.5.3 not repeated.

**Ready to open** once E1 is corrected or put on the open list. E2 and E3 can wait.
