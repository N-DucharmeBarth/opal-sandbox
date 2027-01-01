# #301: review of readable and internal names of parameters

Head 189eafda against 8f3582cd, R 4.6.2, report only. Findings were found by running.

**Result: no blocking finding, 3 should fix, 7 nits.** Names, places and numbers are right everywhere I tried, and today's engine is unchanged.

## Should fix

**A1. A profile that was stored before this change ignores `names = "internal"`.**
`.opal_profile_shown()` (`R/opal-sensitivity.R`) returns the result as it is when it has no element `internal`. With a file made at 8f3582cd, `opal_derived(f, "peak", names = "internal")` gives `b:peak` with 58 and 64, and the plot says "b:peak (cm)". No text. Name and number still belong together, but the user asked for the other form, and the help says "a profile has both".
Fix: make it from the stored points, whose `pinned$at` has vector, position and `engine_value` (it was there before this change), or stop with a sentence that says to run `opal_profile()` again.

**A2. The meaning of theta points the wrong way.**
"Overdispersion (theta) of the length compositions of a fleet", and the same for weight. The concentration of the Dirichlet and of the Dirichlet-multinomial is `pred * theta` (times n for the Dirichlet; `R/likelihoods.R`, help of the length likelihood): a larger theta is **less** overdispersion. Who reads the table takes it the other way round. Proposed: "Theta of the length compositions of a fleet: the larger, the less overdispersion".

**A3. "All in phase 2, one year in phase 3" has no way out in the message.**
`opal_phases(x, recruitment_deviation = 2, "recruitment_deviation[2003]" = 3)` is an error that says "Name each estimate once". For a model with 50 deviations that means 49 labels. I agree with the error (proposal 2), but it should name the short way: `parameter_values(phase = )` for all and then for one, in the configuration, where the later call counts, or the explicit list. Through the configuration it gives 2 2 3 2 2, as wanted.

## Nits

* **N1.** The nearest name is found by letters. For a year that the model does not have it is odd: `"recruitment_deviation[2003]"` in a model of years 1 to 38 gives "The nearest name is 'recruitment_deviation[20]'". When the parameter is right, give the first and last label.
* **N2.** `summary()` of a model with phases names one word in two phases: "1: + ..., selectivity" and "3: + selectivity" when only `a:l50` waits. `print()` of the list says it exactly. Use the labels there too, or "selectivity (1 of 4)".
* **N3.** Two texts for the same mistake: `opal_profile()` says "the new engine takes the names of opal_estimates(): `log_B0` is 'B0'", the other two "`log_B0` is an internal name. The readable one is 'B0'". See cut 1.
* **N4.** In the table `l50`, `l95_minus_l50` and the other slots with an own name for age have the unit "cm or yr". They are lengths only, because at age they are `a50` and so on. "cm or yr" is right for `peak`, the widths and `descending_offset`.
* **N5.** `index_creep`: say of what the increase is a share: "as a share of the first value" (the engine has `log(1 + creep * step)`).
* **N6.** "From 50% to 95% selected" holds for the double Richards only with a shape of 1, its default. With a shape of 2 it is 93% (by hand from `sel_double_richards()`). "About" would do.
* **N7.** The help says that the internal name is that of "the vector that the engine estimates". The table also gives `M`, `A1`, `lw_a` and others for the new engine, which are data there and are in none of the three functions. One sentence, or empty cells as for the bias adjustments.

## 1. The three functions, both ways

Seven models: half-year steps with cessation growth and a double normal; shared deviations with one fixed; partitions; versions over time; shared initial deviations; random deviations; selectivity at length and at age in one vector. For **every** estimate of each:
* **Profile:** the readable name with its value and the internal name with its place and value hold the same elements at the same engine value (1e-10), with the same label and unit.
* **Phases:** each label gives the vector that I made by hand from the place.
* **Jitter:** the same starts for the same seed, with `parameters` and with `scale`.

A full profile of `b:peak`, asked for in each form: the same tables, components and points in both forms, also after saving and reading; each can be shown as the other. The internal form has `par_sel`, `element` 7, values on the engine's scale and the axis `par_sel[7]`. Phases given in the configuration are those of `opal_phases()` with the same word.

## 2. `opal_parameter_names()`

* **Places by hand:** for the seven models each row was compared with the parameter list: the value at `internal` and `place` is the value of that row of the configuration, brought to the engine's scale by formulas of my own. All right. (With random deviations the list has the fitted ones.) `status` and `shared` are right.
* **`engine_name`:** the number that `opt$par` has under that name is the one at the place, for all.
* **Bundled models** (`opal_baseline`, Opakapaka, `wcpo_bet`, `io_yft`): the same table for the configuration, the setup and the object. Every estimate has the same label on both engines, and the two places hold the same value (4e-16). No label twice. An object of 0.2.0 made from a data list has internal names as labels, as the help says.
* **Points of a profile:** `held`. A stored point, a number and a model without parameters are refused with the way out.
* **Meanings:** I read all 59; A2 and N4 to N7 are what I would change. The scales agree with the conversions.
* **The page** renders without a complaint of `checkRd()`.

## 3. Today's engine

The same script at 8f3582cd and here: profile, axis, phases, summary, two jitters, and the results or texts of nine wrong or empty calls. `identical()` is TRUE. `names = "readable"` is refused with the reason. The signature of the engine is the same.

## 4. The classed list of `opal_phases()`

`[[`, `$`, a loop, `lapply()`, `unlist()`, `names()`, `length()`, `saveRDS()` work as with a plain list. `[`, `c()` and `rev()` give a plain list. An element added or removed by hand: it prints as a plain list and `opal_update()` takes it. Changed numbers: the print follows. What an object stores is the plain list, equal to the one from internal names.
Two things differ: `identical()` and `all.equal()` with a plain list are not TRUE (the draft says so for `identical()`), and `jsonlite::toJSON()` stops on the class.

## 5. The proposals of the notes

1. **Vector and place apart:** agree. The refusal of `"rdev_est[3]"` with both meanings is the best text of the change.
2. **One estimate named twice is an error:** agree, with A3.
3. **Meanings beside the table, not in it:** agree. The signature stays, and the test finds a missing one.
4. **Points print the readable name:** agree. `pinned$at` has both.
5. **A configuration is set up for the new engine:** agree; for 0.2.0's names the setup works too, not only the object.

## 6. Tests and cuts

21 mistakes made on purpose, 19 noticed. Not noticed:
* the axis of a plot in the internal form without the place (`par_sel` in place of `par_sel[7]`): add an expectation;
* the line in `.opal_phases_readable()` that gives a vector its dimensions: see cut 3.

**Cuts:**
1. `.opal_profile_no_name()` and `.opal_no_name_text()` do the same for readable names. One function, with the part on held and random estimates, removes about 20 lines and N3.
2. The class of `opal_phases()`: `print.opal_phases()`, `.opal_phases_plain()` and the two attributes, about 30 lines. If `summary()` says what `print()` says (N2), the user sees it after `opal_update()`, and section 4 has nothing left. A question of taste; it works as it is.
3. `for (name in names(out)) dim(out[[name]]) <- ...`: no vector of the new engine has dimensions in the five models that I looked at.

**Without a mistake all pass:** `test-parameter-names.R` 282, and ten related files with 1,889 expectations, none skipped. The example of the help page and the calls of the help of `opal_phases()` run. Draft and NEWS are true, except "A stored profile can be shown either way" for older ones (A1).

## Not checked

Full profiles on the bundled models and with partitions; a merge with #361; the whole suite and `R CMD check`; how the pages look on the site.

---

# Last check before the pull request: 3cfe2db9 against 93e6e44e (what came with 441 is left out)

**Result: ready. Nothing blocking, no should fix, 3 nits.** My findings A1 to A3 and N1 to N7 are fixed.

## Nits

* **P1. The nearest name can still be one that is refused** (the rest of Gemini's 5). In a model with random deviations, 2001 fixed:
  * `opal_profile(R, "recruitment_deviation[1990]", 0)`: "The nearest name is 'recruitment_deviation[2001]'", which is fixed;
  * `opal_profile(R, "recruitment_dev", 0)`: "The nearest name is 'sigma_r'", fixed;
  * `opal_jitter(R, 1, parameters = "recruitment_dev")`: "The nearest name is 'recruitment_deviation'", random.

  The list before it ("There are 'B0' and 'catchability'") is right, and so is the next error. `every` in `.opal_no_readable_text()` should take only rows that are `estimated`. The test for these names looks at the list, not at the nearest name.
* **P2.** `opal_profile(R, "recruitment_deviation", 0)`, a parameter whose estimates are all random, says "no estimate has the name", not that they are random, as `opal_jitter()` does.
* **P3.** The draft says that a wrong name is answered "with the nearest right one". That holds but for P1.

## Gemini's points, each on its input and one step beside

| Point | Checked |
|---|---|
| 1 `print()` of edited phases | its edit, a renamed, reordered, longer, list, logical, text or empty element: the plain list. Changed numbers, also for a fixed element, and a list made again with the same vectors and lengths: right readable names |
| 2 no generated calls | its first two cases, two labels of a shared estimate: words only, and true. The same number twice is taken. The last example of the help, copied from the page, puts deviation 3 in phase 3 and the other 74 in phase 2 |
| 3 two internal values, one natural | its values with a third between them: three values, 7 components each, and the sum at each point is its objective (6e-14). Also an ordinary profile in unsorted order |
| 4 fixed beside random | fixed in all three functions, by either name |
| 5 hints of `opal_jitter()` | right but for P1 |
| 6 internal names in `opal_phases()` | fixed, held, former, numbered, readable and unknown names have their own text, as in `opal_jitter()`; the order of what was given is kept |
| 7 meanings | below |
| 8, 9 | the range has estimates only, also in a point where its first one is held; a shared one is held under each of its names |
| 10, 11 | read; the tests are there |

## Selectivity against the curves

Evaluated on lengths of 1 to 199:
* **Logistic:** the words are the formula.
* **Double normal:** the plateau begins at the peak and ends where the share of the room says (fractions 0, 0.25, 0.5, 0.9). The half-widths are at 0.5 of each normal curve. With a start of 0.2 the selectivity there is 0.6, and "of the normal curve" is then the right wording. `start` and `end` are the values at the first and the last length.
* **Double Richards:** half at both 50% points for shapes of 0.5, 1, 2 and 5. 95% and 5% hold at a shape of 1 (at 5 they are 81% and 18%), as the table says.
* `selectivity_at_age` has no internal name on the new engine. Units "cm", "yr" and "cm or yr" are right.

An assessment scientist can read all of them without the code.

## The three functions, and today's engine

* The comparison of the first review for every estimate of the seven models (shared, fixed, random, partitions, versions, half years, length and age): no difference in profile, phases or jitter.
* Points of a profile: held, shared and held, and held beside random ones, by both names: right.
* A profile stored at 8f3582cd is now shown in both forms.
* Today's engine: `identical()` to 8f3582cd and to 93e6e44e for the script of the first review. The signature is the same.

## Tests

11 mistakes made on purpose, all noticed by `test-parameter-names.R` (386 expectations). Six related files pass with 1,182 expectations. Draft and NEWS are true, but for P3.

**Not checked:** the whole suite, `R CMD check`, and what came with 441.
