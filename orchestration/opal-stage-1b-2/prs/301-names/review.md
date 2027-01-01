# Review of #301 B3 (`tmp-301-names` at 8bee2ff3, against `dev` c8b95748)

Usual reviewer. R 4.6.2, libraries of my own of both commits, one R run at a time. No code changed. All that follows was run unless marked *(read)*.

**Blocking**: none for the default engine and none for names and start values. S1 to S3 give a `delta` that means nothing, without a word;
I would correct them before the pull request is opened.

## Should fix

**S1. The form of a constant of 1e-8 is not a small difference in general (proposal 1, second exception).** The constant is added to the numbers
(legacy) or to the proportions (default). In a bin where almost nothing is predicted, the first is in effect 1e-8 divided by the predicted catch,
so each fish observed there costs the log of that catch more. `io_yft` and the test model have no such fish.

| Converged fits, both presets, penalty 0, multinomial, one sample changed | The other form changes the length term by | `delta` | Message |
|---|---|---|---|
| no fish in the smallest bin | 0.0005 | 181.4 | none |
| 1 fish there | **10.6** | 183.6 | none |
| 3 fish there | **31.9** | 172.4 | none |

With the Dirichlet-multinomial: 6e-5 at three converged fits, but 34 and 115 at starts with steep curves. The help ("nor whether a constant of at most
1e-7 ...") and the comment "by as little in either form" are not true then. Input: `engine_config()`, `B0` fixed at 5e4, catches / 5, counts from a curve
with 50% at 65 cm, bin 10-20 cm of fleet a in 2003 set to 1 or 3.
*Suggestion*: calculate the term of the new-engine fit with both forms at its estimates (one numeric pass), and leave the form out only when they
differ by less than, say, 0.001. Else `NA` and the message, as for any other term.

**S2. Data moved to another year or fleet, and other catches, are not noticed.** `.opal_term_data()` sorts the observations by value and keeps no
year, series or fleet, so only the set of numbers is compared. `delta` is given and nothing is said for:
an index one year late (`d$indices$year + 1`), two index values exchanged between years, the years of an index reversed, the length samples of fleets a and b
exchanged *(read: in my model both have the same samples)*, catches doubled or moved between years. The help says "the same observations", and the message that nothing was found
is what a user relies on.
*Suggestion*: keep the model year and step in the tables of index and compositions, and the name of the series or fleet where both fits have names (a fit of 0.2.0
has them in its record). Catches belong to no term. They need a line of their own ("the catches differ"); whether `delta` is then `NA` needs a ruling.

**S3. A fit with random effects gets a `delta` against one without.** The first objective is the Laplace marginal, the second the penalised one.
Example: `s301_config(rec_lambda = 1, preset = "legacy")`, deviations random on 0.2.0 and penalised on the new engine, both fitted: `delta` 0.25 and 0, no message.
Two objects of the new engine get a number too. The seven terms are made of the same data, so `not_comparable` is `NA` too.
*Suggestion*: `delta` only between fits with the same set of random effects; name the reason.

**S4. `init_from()` writes over fixed values of `cfg` and does not say so.** `cfg` with steepness fixed at 0.6, fit with it fixed at 0.8: the result has 0.8. This is what one
does for a sensitivity run. 0.2.0's engine does the same today, so it is not new, but the help says "Rows the fit does not estimate keep their values",
which is not true on either engine. A dispersion fixed in `cfg` and estimated in the fit is replaced too.
*Suggestion (ruling)*: on the new engine at least a message with the fixed rows that changed; correct the sentence in the help.

**S5. Mistakes that no test notices.** 42 of my own, one at a time in the loaded package, against `names-v7`, `compare-v7`, `spec-301-estimates` and, for the
weights, `config-biology` and the Opakapaka part of `names-models-v7`. 22 noticed, 20 not. Of the 20, seven change nothing that I could find.
These 13 do *(effect read from the code)*:

| Where | Mistake | Effect |
|---|---|---|
| `.opal_element_key()` | step in the year left out | with two steps a year both deviations of a year start at the value of the first |
| `.opal_bias_by_time()` | initial ages shifted by one | wrong or missing message |
| `.opal_init_inform_clamped()` | never says anything | value changed in silence |
| `.opal_init_inform_lost()` | deviations of 0 are listed | needless message |
| `.opal_term_data_v7()` | number of initial deviations 0 | a `delta` that should be `NA`, or the reverse |
| `.opal_sample_data()` | no sum of squares | samples with the same mean and another spread count as equal |
| `.opal_on_reference_scale()` | `dt` ignored | wrong difference between models of other steps |
| `.opal_compare_estimates()` | labels counted, not estimates | `n_compared` too high with shared values |
| `.opal_form_label()` | "selectivity_length" for the only curve | name of a rule |
| `.opal_match_vectors()` | lengths not compared | names given to a vector of another length (or none) |
| `.opal_row_units()` | length unit always metres | wrong unit of growth parameters |
| `.opal_weights_table()` | mean for the median of `n` | wrong `input_n` |
| `.opal_weigh_v6()` | weight samples called length | wrong rows on today's engine (the extended `opal_baseline` test may notice; not run) |

The first is the most important: the only test with two steps a year reads labels and no start values.

## Nits

* N1. `init_from()` can write a value outside the bounds of `cfg` (`B0` 900 with an upper bound of 850) and says nothing; `opal_setup()` then stops with a clear error. As on 0.2.0.
* N2. Rows that share a value in `cfg` get two values when the fit has two (dispersions 2 and 5), and setup accepts them. As on 0.2.0.
* N3. The message on lost values shows names of 0.2.0's vectors for a fit of the new engine: "(init_rdev_a)", "(log_init_F_f)", "(log_lf_tau)". Its printed call runs, and the second
  `init_from()` then brings the values over.
* N4. CONFIG-SPEC: the rows `init_from_no_rows` and `init_from_bias_kept` have only the old texts; the new ones ("`cfg` has no row of the same version, ...", "the bias adjustment is not
  taken from the fit, and {n} of its values ...") are missing.
* N5. Something that is no configuration is `opal_estimates_argument` in one function and `opal_config_mismatch` in the other.
* N6. A `cfg` with only its rows or tables in another order, or `index` stored as double, is refused as another configuration. Consistent with the identity of an object; the
  message "they differ in `parameters`" does not help the reader find that only the order differs.
* N7. `what = "objective"` for fits of 0.2.0 alone fills `not_comparable`, while `delta` is given as before. The help does not say so *(read)*.
* N8. The help of `opal_setup()` ("Two engines") does not list the four functions that now work *(read)*.

## Confirmed

1. **Names.** 17 models, five of them the same as another with the rows of its tables shuffled: partitions, two versions of catchability and selectivity, double normal and mirror, reference ages and initial
   deviations, selectivity at age, four indices named `cpue`, `cpue_2`, `cpue[1]` and `z:q`, two steps a year, K multipliers, growth, steepness, extra SD and creep free, shared and fixed
   values, random effects. For each estimated row I moved its `init`, saw which engine element moved, and compared that element with the table of `opal_estimates()`: keys, label, year, value, bounds, and the slope that
   scales the standard error. No wrong name, no label twice. The only rows that move nothing are versions that no partition uses.
2. **`opal_compare()`** sees changed values, SDs, counts (one fish), weights, distributions, priors (also moved to another parameter), and the number of deviations, also between the engines. A fit
   that cannot be compared does not set the lowest objective. The first exception (rule of the penalty where it is 0) is right.
   `io_yft`, default against legacy preset: `NA` because of `prior`, named, and the three rules are printed. So there the exceptions do not help.
3. **`init_from()`** both ways: other years, other fleets, multinomial fit into a Dirichlet-multinomial `cfg`, random effects, bias adjustments: right rows and scale, and said. By name it is better than 0.2.0, which puts the curve
   of fleet b into fleet c by position.
4. **Default engine unchanged.** 92 calls on 7 fitted models (Opakapaka, small models with each distribution, swordfish, albacore, an estimate at its bound), one with random effects and wrong arguments, on both
   commits: values, messages, errors and prints identical but for elapsed times and the text on a wrong `what`.
5. **`opal_data_weights()`** against my own calculation (the change of the objective when a series or fleet gets weight 0; sizes and effective sizes from the counts by hand): multinomial, Dirichlet and
   Dirichlet-multinomial, with weights and `n_cap`, all equal. With `var_adjust` I had divided and multiplied the wrong way round at first; compared with 0.2.0 instead: equal under
   legacy. Under the default preset the size of a Dirichlet-multinomial is not rounded (300.3 against 300), as the engine rule says.
6. **`opal_config_mismatch`**: every change of a table is refused and the table named; tibbles, outputs, origin and phases are accepted. A saved and read fit gives the same tables.
7. **Changed tests.** `test-object-v7.R`, `test-opal-gate.R`, `test-values-v7.R`: expectations kept or stronger *(read)*, all pass. The spec test on two indices is the original.
8. **Time on `io_yft`**, new engine (0.2.0): `opal_estimates()` 12.5 s (32.3), without standard errors 0.0 (0.1), `opal_data_weights()` 0.4 (0.2), `init_from()` 0.1 (0.0), `opal_compare()` 0.7 (0.0).

Test files run: `object-v7`, `names-v7`, `compare-v7`, `opal-compare`, `spec-301-order` 820 checks, 0 failures; `spec-301-estimates`, `opal-gate`, `values-v7` without a failure.

## Not checked

Whole suite, `R CMD check`, extended tests, R 4.5.3, the 0.2.1 references, `wcpo_bet` and `opal_baseline`; the notes' numbers for them are the worker's. Weight compositions in `opal_data_weights()`. Files stored by an older opal.
The rename of `rdev_y` and hand-changed fits: the other review.

# Check of the fixes: b9482067 against 8bee2ff3

Own library from `git archive b9482067`, own inputs. **Nothing blocking. Ready after F1 and F2; F3 is a small addition.** S1 to S5 and the nits N3 to N8 are fixed.

## Should fix

**F1. An index added to the configuration still gets the q of another index, silently (default engine).** `R/opal-legacy.R`, `n %in% c(1L, .opal_legacy_size(name, ctx))`: a fit with one index has one q, which counts
as "the same rows" and is then recycled over all indices of `cfg`. Fit with `cpue`; `cfg` with a second index 1000 times as large (own q 989.9): `new` starts at 1.01, the objective at the start is 3256 instead of 263, no message. A
fit of the new engine into the same `cfg` keeps 989.9 and says so. This is `dev`'s behaviour, but D6, the help and NEWS now say the opposite. With `n == .opal_legacy_size(name, ctx)` the start is 263 with the message; `spec-379*`,
`spec-348*`, `opal-compare`, `spec-301-estimates`, `names-v7`, `compare-v7` pass with it (1,162 checks). It needs a test: none covers this.

**F2. NEWS, draft and notes do not name what else changes in `init_from()` on the default engine.** They say "other fleets, years or length bins", and that values went to the wrong row or stopped before. Also changed:

* A version of catchability added *before* the call: `dev` starts both versions at the fitted q (1.01), a useful start; now both keep their `init`, with `init_from_no_rows` and `init_from_no_values`. This follows from D6, and the help
  says to call `init_from()` first, but the first paragraph of the help names just this use. Name it in NEWS and the draft; the message could add "call `init_from()` before `vary()`".
* Another form of selectivity (logistic to double normal): `dev` wrote the l50 into the peak and so on; now the rows keep their `init`. Better, but not named.

**F3. A prior on another parameter is not noticed.** The table `prior` has no parameter, version or target. The same lognormal prior on the dispersion of fleet a or of fleet b, both fitted: `delta` 5.34, no message, `not_comparable` `NA`. It is S2
for priors. Both readers have the names; without a configuration `NA`, as for the others.

## Nits

* `init_from()` by name into a `cfg` without rows of bias adjustment (the engine then takes 1) from a fit with 0.5: nothing is said, because `.opal_bias_by_time(cfg)` reads rows only.
* A growth version added: "not carried over: growth_L1, growth_L2 and growth_k", although these are fixed inputs with the same values in the new versions.
* By name, one call can give two messages `init_from_no_rows`; CONFIG-SPEC says once per call.
* `.opal_other_data()` looks for `sigma_r` under today's name only: with a trial rename and a line in `.opal_former_names` a stored fit gives `NA`, and another `sigma_r` (0.3 against 0.6) is no longer named.
* The mark of the bare list is lost by `lapply()`, and the list is then accepted. `readRDS()`, `parList()` and `modifyList()` keep it.
* `opal_compare()` of two new-engine fits of `opal_baseline` takes 3.4 s (0.1 s on 0.2.0): 54,000 rows are ordered, also for the reference against itself. `io_yft` 0.7 s.

## Cuts

About 30 lines without a changed value, and up to 20 more after the project lead's decision. The rest pays for the rulings. *(Read and counted, not tried.)*

1. `.opal_init_inform_lost()`: the part that sorts out rows a verb can make and prints its call (22 lines, with `by_name` in `R/opal-silent-changes.R`). One message with the labels says the same, and once per call.
2. `.opal_check_fit_config()`: `rows()` and `only_order` (about 8 lines) serve half a sentence. A fixed text does: "(the order of rows and the type of columns count)".
3. `.opal_other_data_comparable`: once decided, the branch not taken goes: about 8 lines if `delta` stays, about 20 (column `other_data`, second message) if it becomes `NA`.

## Confirmed

* **S1**: converged multinomial fits with 0, 1 and 3 fish where none is predicted (0.0005, 10.6, 31.9 units): `delta` `NA`, term named. **S2**: index values exchanged between years, an index one year late, one fish moved, the same mean bin with another
  spread: all noticed; catches, `sigma_r`, bias adjustment named with `delta`. **S3**: `NA`, "random effects". **S4**: steepness, `sigma_r`, dispersion and fixed deviations named on both engines.
* **S5**: the mistakes of the 13 that still have code (11), and two on counts and bins of samples, are all noticed. Of 15 on the new code 5 are not: the recycled q of `also`, bias rows counted as fixed values, both messages for one fit, and two about columns
  that are partly `NA`.
* **Table of terms**: half-year steps with samples and catches in two months, steps without catch, weight compositions (`opal_baseline`), swordfish: both engines give the same tables. A sample, index or catch in the other half of the year is noticed, also in a
  year without catch. Swordfish under the legacy preset has no `delta` between the engines, rightly: 0.2.0 counts the priors of a shared curve twice (44.45 against 34.78).
* **No false alarm**: rows of data, fleets or parameters in another order, integer or double, a year of zero catch, no bias rows, a data list without configuration, 0.2.0 against the new engine: Opakapaka, `opal_baseline`, `io_yft`, small models.
* **`init_from_fixed`**: silent for a fit into its own configuration on both engines, for added versions and for bias adjustments; a tuned `sigma_r` in `cfg` is named, as it should be.
* **Names** of 17 models as before. **Default engine**: 92 calls against c8b95748 are identical but for times and `init_from()` into the configuration of another model.
* Help of `opal_compare()`, CONFIG-SPEC and the draft agree with the code, except F1 to F3.

Test files run on b9482067: `spec-379*`, `spec-348*`, `opal-compare`, `spec-301-estimates`, `names-v7`, `compare-v7`: 1,162 checks, 0 failures. `opal-gate` and `opal-legacy` were cut off by my time limit, without a failure until then.

Not checked: whole suite, extended tests, `R CMD check`, `wcpo_bet`; `opal_baseline` and `io_yft` only at their start values, not refitted.

# Last look: ae689056 against b9482067

**Ready for Gemini, after a decision on T1.** Own library, own inputs.

* **T1. The tolerance for whole fish does hide small real changes, with an untrue reason.** Dirichlet-multinomial, legacy preset, 0.2.0 against the new engine; a change of the data *and* of the sample size gives a note in place of `NA`: one or two fish moved in samples of 50 to 200 with sizes halved or divided by 1.5; up to 5 of 100 with sizes divided by 4; 10 of 100 or 200 with sizes divided by 10, where two similar years exchanged also pass (3 of 3 with 50 and with 100 fish, 1 of 3 with 200). It is never silent, but the note says that weights or sizes differ, not data. Exchanged years are `NA` down to a quarter of the size. A smaller factor helps little: true rounding reached 0.75/n against the 1/n allowed. Two new-engine fits could compare the counts in their configurations, which are exact; otherwise the note should say "or the observations, within the rounding to whole fish".
* **F1 to F3 fixed.** Added index 1000 times as large: starts at 989.9, objective 263, named. Prior on the other fleet's dispersion: note `prior`. NEWS, help and draft say the order `init_from()`, then `vary()` or `form()`. `sigma_r` after a trial rename is found.
* **A fixed.** Two new-engine fits (legacy and default preset) made and saved with c8b95748: `opal_report()` identical, `opal_rtmb()` gives the stored objective, `opal_data_weights()`, `opal_estimates()`, `opal_compare()`, `opal_read(rebuild = TRUE)` and `init_from()` work; changed parameters are still refused. The bare list of such a stored fit has no mark and is accepted by `init_from()` (as ruled for B).
* **Groups right**, for the three distributions, fits of both engines and both orders (never two of 0.2.0, which always have `delta`). Note: catch, `sigma_r`, bias adjustment, prior and its lambda, lambda of index, recruitment and compositions (one fleet or all, also 0), `var_adjust`, `n_cap`, counts times 2, SDs, number of deviations, rule of the penalty. `NA`: index value, exchanged years or fleets, one fish moved at the same size, a sample gone, another constant, random effects; also together with another SD, weight or doubled size. Four fits with different differences: each in its group, all named.
* **The note** is true and plain but for one gap: for `penalty` none of the listed kinds fits; add "rules" to "weights, sample sizes, SDs, priors, deviations or fixed inputs".
* No false alarm in the checks of the last round (rows in another order, half years, data lists, both engines on Opakapaka, `opal_baseline`, `io_yft`). Swordfish between the engines has a note `prior`, rightly. `opal_compare()` on `io_yft` now 1.7 s (0.7 before), `opal_baseline` 5 s.
* Tests: `compare-v7`, `names-v7`, `spec-379-init-from`, `object-v7`, `opal-compare`: 1,123 checks, 0 failures. Not run: whole suite, extended tests, `R CMD check`.

# Check of the fixes after Gemini's review: efc3bc4b against 07e09f3d

**Nothing blocking. Ready after G1 and G2 (both small).** Own inputs; what came from `dev` left out.

## Should fix

* **G1. False NA: two fits with the same data and the same `tails = "truncate"` have no `delta` when only the model decides whether fish are cut off.** `truncated` holds the outcome for this model, not the rule. (a) Same data and weights, model length bins to 100, 130 or 160 cm, all fitted: `delta` is NA for the second and third ("the observations, their distribution ... are not those of"), although all three use the likelihood of a fish in the sample's bins; 130 against 160 is compared. (b) Weight samples, default preset, another `length_weight` (a x 0.8): the heaviest fish no longer pass the last bin, so NA. Growth, length-weight and grid are what a comparison is for.
  Proposal *(not tried)*: a difference only where the rules differ **and** one of the fits cuts something off. The rule is in `schemes[[ ]]$tails` and `lf_tails`/`wf_tails`; the legacy preset's finite weight grid is a rule of its own.
* **G2. The advice of `init_from_units` cannot be followed.** "give `cfg` the units of the fit in opal_config()": `opal_config()` has no argument for units. `setting(cfg, "length_units", ...)` changes them. Same text in CONFIG-SPEC.

## Nits

* `opal_compare(parameters = TRUE)`: B0 in biomass (`t x 1000s`) against B0 as spawning output (no unit) is still compared and is then the "largest difference" (1.49), without a word. As ruled ("both have the unit"), but the same fault as B3.2; a unit in only one of the fits could count as another unit.
* `init_from()` from age to length selectivity, both double normal: `a:peak` is named as "not carried over" and as "the fit has no value", without the quantity that would explain it.
* `init_from()` stops for another `length_units` also where the model has no lengths (everything at age).
* The draft does not say that `opal_compare(parameters = TRUE)` leaves out estimates in other units.

## Cuts (counted, not tried)

1. `.opal_init_bias_rows_text()`, 20 lines and its comment: the message by position (`.opal_init_kept_bias_message()`) says the same with one call, "add them first with parameter_values(cfg, "recruitment_deviation", estimate = FALSE)". With "and estimate them again" about 5 lines are enough: -15. The exact `index` is lost; it matters only where some deviations are fixed.
2. `.opal_inform_objectives()`: two wordings, with and without `delta`. "The objective of 'b' cannot be compared with that of 'a'" and "a difference in the objective is not only a difference in fit" are true in both cases: -5.
3. `.opal_init_inform_lost()`: the distribution of a fleet by one `match()` on type and fleet in both tables bound together, in place of `mapply()` over a list of tables: -4.
4. Defaults of `named` and `to` in `.opal_init_by_name()` serve only the tests: -1, and one way less to call it.
5. `.opal_print_rules()`: `gsub()` on the quantity in `.opal_form_label()` in place of `sub()` with `\r` and `strsplit()`: -2.

## Confirmed

* **Bins.** Length: 5 model grids (same, wider, finer, both, shifted), both rules, both presets, both engines: the same bins and the same `truncated`; `delta` within 1e-12 between the engines. Limits that cut nothing (10, 90, 0, 140) give none; a pooled end gives NA. Weight: bins of their own, the model's, uneven bins and bins off by 2e-7, both rules: the engines agree wherever 0.2.0 runs. Legacy against default is NA only where the legacy weight grid does cut fish off. Imports and data lists of Opakapaka, `opal_baseline` and `io_yft` (lists without schemes too): `delta` below 1e-10, no note.
* **Units.** Imports, a data-list fit, an old stored 0.2.0 fit without units and a `cfg` without unit rows go in; mm, t and "n" are refused on both engines.
* **B2** also with `n_cap`, `var_adjust` 1.3 and fractional counts; three fish moved is NA. **B4** quantity only where two quantities share the name (own table; the `richards` case itself read, not run). **B5** both engines. **B6** fleets reversed or only the second index left: 1.25 is carried; unnamed selectivity is said, and never for ordinary fits of four models. **S1** the printed calls run and restore what was estimated, also with two deviations fixed. **S2** only the fleet with an initial F of 0.012 is named, not those with 1e-8. **S3** eight combinations of weights 0 and 1. **S4, S5** as ruled.
* **Unchanged:** 92 outputs (estimates with SEs, weights, start values by position and by name, comparisons) of ten models, both engines where they run, are identical to 07e09f3d to the last bit; 4 messages lost "See opal_compare(...)", as meant.
* Draft and NEWS are true, except as above.

Tests: `compare-v7`, `names-v7`, `spec-301-order`, `spec-379-init-from`: 905 checks, 0 failures. Not run: whole suite, extended tests, `R CMD check`, `wcpo_bet`.
