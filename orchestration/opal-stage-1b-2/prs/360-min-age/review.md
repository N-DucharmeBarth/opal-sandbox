# #360 with #435: review

Reviewed: fork `tmp-360-min-age`, 538fe5f5 (88aada51 and 538fe5f5) against `dev` 925b6f48. R 4.6.2. The notes
and the draft were read before the code, as the brief asks. "Head" is 538fe5f5.

**Result: nothing blocking. 4 to fix, 7 nits, 3 questions of design.** The rule "`min_age = 0` equals one step
with all ages shifted" holds everywhere I tried it, the numbers agree with Stock Synthesis, and existing
configurations and fits do not change.

## Should fix

### S1. The SD of length at age 0 can be negative, without a message

`R/growth.R:488` (`get_sd_at_age()`, form `"cv"`), seen through `R/engine-curves.R:66`.

With growth variability `"cv"` (the default) the CV runs on in a straight line below `L1`. With `A1 = 1` and
`min_age = 0`, class 0 lies below `L1`, so its CV can fall below 0. `biology()` checks that the mean length is
positive, but nothing checks the SD.

```r
dat <- opal_data(catch = data.frame(fleet = "a", year = 2001:2004, value = 100, units = "t"),
                 indices = data.frame(index = "cpue", fleet = "a", year = 2001:2004, value = 1, sd_log = .2))
cfg <- opal_config(dat, dt = 1, catch_method = "harvest_rate", min_age = 0, biology = biology(
  natural_mortality = .2, growth = c(L1 = 30, L2 = 80, k = .3, A1 = 1, A2 = 5), growth_cv = c(.05, .3),
  maturity = c(age_50 = 2, age_95 = 4), length_weight = c(a = 1e-5, b = 3), steepness = .8, n_age = 6))
e <- opal_setup(cfg, engine = "event_walk")$engine_inputs
b <- opal:::.opal_engine_curves(e$parameters, e)$biology[[1]]
rbind(length = c(b$length), sd = c(b$sd))
#> length  4.967 30.0 48.54 62.28 72.46 80
#> sd     -0.373  1.5  6.93 13.17 19.01 24
```

Setup, build and fit all run without a word on it. The formula is older: `A1 = 2` with one step gives the same
-0.373. But until now `A1` usually was the first class or close to it, and this change invites users to enter the
ages of Stock Synthesis as they are. Growth variability `"sd"` holds the SD outside `A1` and `A2` and is not affected.

*Fix:* setup stops (or `biology()` does, as for a mean length <= 0) when an SD at the starting values is not
positive, and names `growth_variability = "sd"`. Whether the CV should be held below `A1` is D1.

### S2. An import can still get labels and growth that disagree, on both engines, without a message

`R/engine-inputs.R:118-122`. An import with `min_age = 1` has no row `growth_first_age`. If its `min_age` is then
edited in the table, the record of the import makes growth count from one step:

```r
cfg <- <import of a 0.2.0 model with min_age 1>
cfg$settings$value[cfg$settings$setting == "min_age"] <- list(0)
opal_setup(cfg)$inputs$data[c("min_age", "A1")]                       # 0, 1: the 0.2.0 engine runs it
opal_setup(cfg, engine = "event_walk")$engine_inputs$options          # first_age 0, first_growth_age 1
```

The messages are those of any edit (`setup_legacy_recomputed`), and nothing speaks of ages. This is the half rule that the
brief wants gone. `dev` does the same, so it is not a regression.

*Fix:* the message on growth ages comes from `opal_setup()` whenever `.opal_first_growth_age()` and
`.opal_first_age()` differ. That covers the edit, a stored import and a copied table in one place; the message of
the import itself can then go or stay.

### S3. Two sentences of the draft are not true for every model

* "`min_age` edited by hand in `cfg$settings` ... now moves both, and the engine of 0.2.0 refuses the model": not for an
  import (S2).
* "So the ages of an annual Stock Synthesis model can be given as they are": true for the ages, but the fish below
  `A1` can differ. Stock Synthesis grows them in a straight line from its first length bin; opal continues the
  curve. Swordfish at the start of the year: 10.0 cm at age 0 in Stock Synthesis. With `A1 = 1` the curve can go
  to 0 or below, and then `biology()` stops ("mean length <= 0 at age 0 years"), as with `c(L1 = 20, L2 = 80, k = .3,
  A1 = 1, A2 = 5)`, the biology of opal's own tests. One sentence in the help of `min_age` and in the draft is enough.

### S4. A mistake that no test notices: K multipliers in the default fecundity with `min_age = 0`

`R/config-defaults.R:421`. With `.opal_k_multiplier_ages(k$index, 1)` in place of `.opal_first_age(cfg)`, both new
test files pass, and so do `test-opal-legacy.R` and `test-engine-inputs.R`. The fecundity is then wrong. For `min_age = 0`, 6 ages, 6 bins and
multipliers 0.9, 1.1, 1.2 at index 2 to 4, fecundity / weight is 1, 1, 1.046, 1.007, 0.942, 0.958 instead of 1. The code
as it stands gives 1. *Fix:* one more entry in "it follows what else changes the weight at age", with `min_age = 0` and multipliers.

## Nits

* **N1.** A `min_age` of 0.5, 3 or -1 written in the table runs on the new engine without a message, although
  `opal_config()` refuses it and CONFIG-SPEC says "0 or `dt`" (`dev` accepts it too, and opal's tests use 3 and 5).
  The same for `growth_first_age` 0.5 or 3, which CONFIG-SPEC calls read-only. There the message of the 0.2.0 engine blames
  the wrong setting: "cannot build it: the setting min_age = 0" (`R/opal-legacy.R:1134`).
* **N2.** For an import with `min_age = 0`, `.opal_setup_check_growth_ages()` names "an age class (1, 2, ..., 6 years)",
  while the classes shown everywhere else are 0 to 5. Say "an age of growth".
* **N3.** A class that lies wholly below the first length bin gets weight 0 and selectivity 0 under
  `"renormalise"`: mean 5 cm, SD 0.45, bins from 10 cm, key sum 0. Setup warns only about the upper end of the grid.
  Older, but age 0 makes it common, because the default bins start at the smallest fish in the samples.
* **N4.** With as many bins as ages and *estimated* growth, `print()`, `summary()` and `setup_defaults` say that fecundity is
  the weight of the fish, and B0 has the unit t. It is the weight at the starting growth. Only `?biology` and the message of
  `opal_config()` say so; "at the starting growth" fits in `.opal_fecundity_text()`.
* **N5.** Bounds of a fecundity without a value are not checked (`lower = 5, upper = 1e9` passes), because of
  `next` in `R/opal-setup.R:1484`. Harmless, as nothing uses them.
* **N6.** `print(cfg)` does not show a first age of 0; only `summary()` does.
* **N7.** Long lines: `R/config-biology.R:91` (help) and `R/opal-legacy.R:848`.

## Questions of design

* **D1.** Hold the CV below `A1` and above `A2`, as the form `"sd"` does and as Stock Synthesis does? It is the
  right end of S1, but it changes results of existing models whose `A1` is above the first class. Not for this pull request.
* **D2.** `init_from()` from a fit of an import with `min_age = 0` into a configuration of one's own with
  `min_age = 0` copies `growth_L1` and `growth_L2`. The reference ages have the same numbers in both, but in the
  import they are one step off, so growth moves by a step. No message speaks of ages. This is a case of an older gap: `init_from()` never
  compares reference ages (a fit with `A2 = 5` into a configuration with `A2 = 6` is silent too). It matters
  for #433, where users will move from the old Opakapaka example to a corrected one.
* **D3.** Is `NA` clear? I think so: `print()`, `summary()` and `opal_setup()` all say what it stands for. What I miss
  is a way back by verb. `parameter_values(cfg, "fecundity", init = NA)` is refused, so only a table edit restores the default.

## Simpler (at most five)

1. `R/opal-legacy.R:848`: `"growth_first_age"` in the hash of the import. The 0.2.0 engine refuses every value but one step, and
   the new engine does not use the hash. Without it both new test files, `test-opal-legacy.R` and `test-spec-348-legacy.R` pass.
2. `R/opal-setup.R:2459-2472` and `R/opal-names.R:63-73` test nearly the same conditions (one version, not an import, no spawning
   potential, origin, equal to the weight). One helper with three answers (default, still the weight, no longer the weight) serves both.
3. `R/config-biology.R:577-588`: the three sources in `.opal_fecundity_text()`; "from length-weight and growth, or the weight vector" would do.
4. `R/config-biology.R:604-613`: one text for both bases in `.opal_default_fecundity_error()`.
5. With S2 at setup, the message of the import (`R/opal-legacy.R:206-216`) needs no copy of its own.

## What I checked and found right

* **By hand, in plain R.**

  | Model | Checked | Result |
  | --- | --- | --- |
  | Opakapaka, annual, ages 0-43 as in Stock Synthesis | length, SD, weight | equal to 1e-12 (relative for weight) |
  | | youngest class | 6.0 cm |
  | | spawning biomass per recruit | 16.389 (Stock Synthesis 16.40) |
  | Quarterly, SD linear in length | length, SD, weight | equal to 1e-10 |
  | | spawning per recruit | 61.915, equal |
  | Half-year steps | length, M at age | equal |
  | Swordfish B7, ages 0-15, `A1` 1, `A2` 15 | spawning per recruit | 104.2192; Stock Synthesis 81740.2 / 784.31 = 104.2192 |

  The start of B0 (`.opal_per_recruit()`) counts the spawning of the youngest class, which the engine does not (61.916 against
  61.915 in the quarterly model). It is older and only a starting value.
* **Swordfish:** the study script of the worker gives identical inputs and curves for the import, own ages and one step higher.
* **Fits on the new engine** (merged with 36caeebe and with a2588be9): age 0 and the shifted model agree in objective (3e-12),
  in all 19 estimates and in their standard errors; names differ by one year where they should. Neither fit of this small model
  passes the fit check (largest gradient 0.038), the same for both. `obj$simulate()` with one seed gives equal data (1e-5).
* `init_from()` between `min_age = 0` and one step matches initial deviations by age and names the ages left over.
* **Merges:** no conflict with a2588be9, 36caeebe (which contains `tmp-301-rdev-est`) or ec643924 itself. Tests passed on
  the merged code: with a2588be9 `test-opal-setup-catalogue`, `-min-age`, `-default-fecundity`; with 36caeebe `test-engine-inputs`,
  `-engine-walk`, `-min-age`, `-default-fecundity`. Profiles of `growth_L2` and `initial_deviation[age 0]` work by name; `age_lower` and
  `age_upper` take age 0 and refuse it in a model from age 1. **The two open branches conflict with each other** in
  `R/opal-lifecycle.R` and `dev/ENGINE-SPEC.md`; that is not caused here.
* **Nothing else changes:** the comparison of the worker, run again: 47 models identical but for `b0_unit` (12, legacy preset) and the
  new row of Opakapaka. Nine configurations saved by `dev`, edited ones and an import among them, give identical inputs on both engines;
  the one new message is `setup_fecundity_not_weight`, where it belongs. Three fits saved by `dev` are read, compared and used by
  `init_from()`, with equal estimates.
* **0.2.0 engine:** refuses `min_age = 0`; the printed call works through to a fit.
* **Default fecundity:** NaN, Inf, missing rows, NA in what it is made from, other numbers of bins, `form()`, `vary()`, weight
  vectors and partial values all give the right value or a clear error. The two printed calls of `setup_fecundity_not_weight` work.
* **Tests of the head** run by me: `test-length-grid-tails`, `-config-biology`, `-outputs-by-name`, `-engine-curves`,
  `-spec-299-gemini`, `-selectivity-units`: 0 failures. The changed expectations are right; the three removed tests belonged to code that is gone.

## Mistakes on purpose

20 in all, each run against `test-min-age.R` and `test-default-fecundity.R`. 18 were noticed. Not noticed: S4, and
`growth_first_age` out of the hash (cut 1). Noticed: first growth age fixed at 1; SD without the shift; cessation start (ages, and
reference classes); start of `growth_t50`; reference lengths of `form()`; the import's setting not written; the import's record not read;
the limit of the 0.2.0 engine; `adjusted` left out; imports counted as default; origin `"preset"` left out; index ignored; origin set to
`"user"` by verbs; tolerance of `min_age`; plus group's adjustment; `length_grid_tails` ignored; NA stopped by setup.

## Not checked

* The whole suite, extended tests, `R CMD check`, articles, and the first commit alone.
* The plots tried refuse objects of the new engine, and the tables that
  `opal_report()` gives there have no age in them. On the 0.2.0 engine `plot_natural_mortality()` stops for configured models ("argument of length 0"), in `dev` too.
* MCMC, random effects, projections, monthly steps beyond the comparison of inputs, weight compositions.
* `test-opal-verbs.R`, whose one changed line I only read.

# Check of the fixes, e78e57ae (one commit on 538fe5f5)

**Result: S1 to S4, D2, D3, the nits (N5 left, agreed) and the cuts are done. Two new points to fix, both in the advice of
new messages; 5 nits.** Nothing blocking.

## To fix

### F1. Following the advice of `setup_growth_ages` twice breaks the model

The message comes whenever labels and growth differ, as ruled. Its advice changes the reference ages, not that difference, so the
same message and the same advice come again after it was followed. With the bundled Opakapaka example:

| Advice followed | Mean length of the youngest class | Message |
| --- | --- | --- |
| never | 19.22 cm | yes |
| once (right) | 6.00 cm | yes |
| twice | -10.84 cm | yes |

The corrected example of #433 will show it at every setup. *Fix:* the message says what a user can check ("the
youngest class, shown as age 0, has a mean length of 19.2 cm") and that the lines are run once, because the message stays.

### F2. `setup_growth_sd` hides a mean length below 0, and its advice lets it through

```r
cfg <- opal_config(..., min_age = 0)            # L1 30, L2 80, k 0.3, A1 1, A2 5, CVs 0.1 and 0.12
cfg <- parameter_values(cfg, "growth_L1", init = 20)
opal_setup(cfg, engine = "event_walk")          # "The SD ... age 0 years (SD -0.903) ... form = \"sd\""
cfg <- form(cfg, "growth_variability", form = "sd")
opal_setup(cfg, engine = "event_walk")          # no message; mean length at age 0 is -10.04 cm
```

`biology()` refuses such a mean, setup does not (`dev` neither). The blue shark case study is the same case (mean -3.97 cm, SD
-1.23): its warning speaks of the CV, but the mean is the cause. *Fix:* the same check looks at the mean length
first and names it, with the reference values as advice (a warning under the legacy preset).

## Nits

* `setup_bins_grid_start` also comes when weight, fecundity and selectivity are all given at age. "Start the grid lower" is then needless:
  weight at age 0 was 1 and selectivity 0.019.
* A CV that falls below 0 *during* a fit still says nothing: with estimated CVs (start 0.09 and 0.17) and `growth_cv_2` at 0.35 the
  objective and gradient are finite. D1 would remove this for classes outside the reference ages.
* `parameter_values(cfg, "fecundity", init = rep(NA, 6))` is refused with "one, or one per matched row: 6"; only a single `NA` works.
  A single `NaN` restores the default too.
* `init_from()` can advise a negative reference age (`init = -1`, from the bundled Opakapaka fit into a model of one's own from age 0).
  It is right and it runs, but `biology()` asks for `A1 >= 0`.
* Two conditions have no test in the two new files: `on_bins$length < start` in the message on the start of the grid (without it a class
  above the grid is named too), and `is.null(cfg$legacy)` in `.opal_setup_check_first_ages()` (without it an import saved before there was
  `growth_first_age`, with another `min_age`, is refused).

## Checked and right

* **S1:** the case of the review is an error, a warning under the legacy preset, and the advice works. **No sound model is refused:**
  the four bundled models as imports and the three configurations of the IO yellowfin article, on both engines, have no message on the
  SD. From the stored inputs of the case studies the smallest SD is above 0 in epo-bet, io-yft, npo-swo and swpo-alb; only blue shark is
  below, and as an import it gets the warning. wcpo-bet has no stored inputs here; its bundled model was run.
* **S2:** the message comes for an import edited from 1 to 0 (both engines), imported with 0 or 3, and stored without the setting; not
  for an import with one step, one edited from 0 to 1, or models of one's own. `min_age` -1, text, or no row are errors.
* **S3:** draft, NEWS and CONFIG-SPEC say what the code does, but for F1: "gives the lines that correct the reference ages" needs "once".
* **S4:** the mistake is noticed now.
* **D2:** no message for a fit into its own configuration: annual, quarterly and monthly, both engines, cessation, and the
  Opakapaka import. It comes for shifted ages and from the old to the corrected Opakapaka, with the right ages.
* **D3:** `parameter_values()` is the only verb that writes `init` of fecundity. Restored values equal the weight at age (ratio 1), under
  a spawning potential nothing breaks, and imports and other parameters refuse `NA`.
* **The three changed tests keep their claim.** `test-spec-298-tables.R` reads the engine inputs without setup, since setup refuses first
  ages like 5/12. `test-spec-299-m-grid.R` (f) keeps the grid of (a) and shows that only the SD stops the old CVs. `test-engine-inputs.R`
  keeps the numbers and expects the stop for one of its CVs.
* **Run at e78e57ae, 0 failures:** these three, `test-opal-setup-catalogue.R` and `test-opal-legacy.R`.
* **Merges:** still no conflict with a2588be9, 36caeebe and ec643924; the merged code was not run again.
* **Mistakes on purpose:** 12 new ones, run against the two new test files; 10 noticed, the other two are the last nit.
* **Not run:** the whole suite, extended tests, `R CMD check`.

# Third look, 3913e371 (against e78e57ae): F1, F2 and the CV outside the reference ages

**Result: F1 and F2 are right in the cases of the last check, and the rule is right on the new engine. Four points to fix, one of
them in numbers (G1); 4 nits.** `init_from()` needs a message, see G3.

## To fix

### G1. With K multipliers the two engines give different SDs when `A2` is the oldest class

`R/engine-inputs.R:133`, `.opal_growth_has_outside()`. It takes "no class outside" as "the rule makes no difference", because the length
at `A2` is L2. With K multipliers it is not. The adapter then leaves out `growth_cv_hold`, so the 0.2.0 engine keeps the line, while
the new engine holds the CV from `A2` on. L1 30, L2 80, k 0.3, `A1` 1, `A2` 8, 8 ages, CVs 0.05 and 0.3, multipliers 0.9, 1.1, 1.2:

| Multipliers at index | Mean length at `A2` | SD, 0.2.0 engine | SD, new engine |
| --- | --- | --- | --- |
| 3 to 5 | 78.67 | 23.08 | 23.60 (= 0.3 x length) |
| 2 to 4 | 78.99 | 23.30 | 23.70 |
| 7 and 8 | 79.94 | 23.95 | 23.98 |

`opal_compare()` names no rule there either, as it asks the same function. *Fix:* K multipliers count as a reason in that function, as
the plus group's adjustment does; one test entry with `A = c(1, 9)` and multipliers.

### G2. The growth ages message can end although nobody confirmed the ages

`R/opal-setup.R`, `.opal_setup_message_growth_ages()`: it ends when both reference ages have origin `"user"`. Verbs that keep the
values set that origin too. With the bundled Opakapaka example, whose youngest class stays at 19.2 cm:

* `form(cfg, "growth", form = "richards")`: no message any more;
* `parameter_values(cfg, "growth_ref_age_1", lower = 0)` and the same for age 2: no message any more;
* `vary(cfg, "growth", by = by_blocks(1980))` also sets the origin to `"user"` (setup refuses that model until stage 8).

*Fix:* `parameter_values()` with `init` is what confirms. For instance, `form()` and `vary()` keep the origin of rows whose value they
do not change, or only a call with `init` sets it. If that is too much for this pull request, at least `form()`.

### G3. `opal_compare()` does not show the rule for two fits of the 0.2.0 engine, so `init_from()` should speak

`R/opal-compare.R:348` makes the rules only when a fit of the new engine is among them. An import and a default-preset model, both
fitted on 0.2.0 with CVs 0.2 and 0.1 and four classes outside, are compared without a word on the CV; so are a fit saved by `dev` under the
default preset and the same model fitted now (objective 17.4754 and 17.4768). With one or two fits of the new engine the line is there.

**On the open point:** yes, a message in `init_from()`. It is where a user moves from an import to a model of their own, the
comparison is silent on the engine that is still the default, and the values carried over then give another objective than the fit had. Only
when the rules differ, the form is `"cv"`, a class lies outside and the two CVs differ. And `opal_compare()` should
show this one rule for two 0.2.0 fits as well: it is the first that can differ between them.

### G4. `get_sd_at_age()` changed for users, and NEWS does not say so

| | `dev` | now |
| --- | --- | --- |
| Result with `A1`, `A2` under `"cv"` | the **SD** held at `L1 * CV1` and `L2 * CV2` | the **CV** held |
| Help of `A1`, `A2` | "the SD ... is held" | the CV or the SD |
| Help, details | Stock Synthesis holds the CV (or SD); give `A1` and `A2` "to do the same" | the same |

The new result is the right one, and equals Stock Synthesis. But the function is exported and an old call gives other numbers. NEWS needs a line, and
the draft's "as its help said" is half true: the help of the arguments said SD. Callers: `opal_model()`, the new engine and setup, all
right; in this sandbox `ss3-biology.R` and the albacore scripts call it without `A1` and `A2` under `"cv"`, so nothing changes there.

## Nits

* `setup_growth_sd` can still come under the default preset, and that is right: between `A1` and `A2` the CV follows length, also in Stock
  Synthesis, and K multipliers can make a fish there longer than L2. My case: L2 60 at age 9, multipliers 6 and 0.03, length 120 cm at age 3,
  SD -65 cm. Its advice does not help there: with `form = "sd"` the SD is -14.5 cm and the same text comes again. Between the reference
  ages the advice should be the K multipliers or the CVs.
* A mean length or SD that is NaN passes `.opal_setup_check_length_at_age()` (`which(!(x > 0))` drops NA). Found with cessation growth, L1 30, L2 80,
  k 0.3, `A1` 2, `A2` 5, 8 ages: the start that `opal_config()` finds has lengths of 1.7e-44 cm (as on `dev`), every SD is NaN, and
  setup says nothing. The start itself is an older fault and belongs in an issue of its own.
* In the draft, the bullet on `opal_setup()` (line 10) still says that the CV "runs on in a straight line outside the reference ages"; that is now
  the legacy preset only.
* No test notices a wrong checksum `lf_356` in `.opal_equivalent_signatures`. The value itself is right (below).

## Checked and right

* **F1:** 19.2 cm in the message; the two calls give 6.0 cm; run again, still 6.0 cm; the message ends. **F2:** the mean length is
  named first and stops the default preset, also after `form = "sd"`; the legacy preset warns. Everything at age: no message on the grid.
* **The rule by hand**, SD of the new engine and of setup within 1e-13: von Bertalanffy, Richards and cessation, each annual, quarterly and with
  `min_age = 0`; reference ages between classes (1.6, 5.4); `A2` beyond the oldest class; K multipliers; plus group's adjustment. Two versions of
  growth with other reference ages, and two of variability, each by its own ages.
* **0.2.0 engine:** the field is written in every case where a class lies outside; the test with the weight at age compares its
  numbers for the three forms and both steps. Estimated CVs: gradient equal to finite differences on both engines.
* **Legacy preset and imports are identical to `dev`:** the 47 models are identical on both engines without the new option and the
  new field, in all of them (`growth_cv_hold` in 6, default preset).
* **Nothing gets the rule by accident.** The field comes only from the adapter under the default preset. A default-preset fit saved by
  `dev` (0.2.0 engine) reads without a warning, keeps the line and gives its objective, also when it is fitted again. Data with the
  field are refused by `opal_from_legacy()`; the field is kept by `opal_save()` and `opal_read()`. Objects of the new engine saved by `dev`
  are refused with the call that makes them again, also under the legacy preset, as after any change of its inputs.
* **Checksums:** calculated again from the text of `opal_model()` in both versions, LF and CRLF: all four values are right.
* **Changed tests keep their claim.** The hand calculations follow the rule at the one class beyond `A2`; the two pinned objectives keep their number
  with the line put back. `test-spec-299-m-grid.R` (f) is again as on `dev`, since its model has no negative SD any more. In
  `test-engine-inputs.R` both rules are tried.
* **Run at 3913e371, 0 failures:** `test-min-age`, `-default-fecundity`, `-growth`, `-engine-curves`, `-length-grid-tails`, `-spec-299-engine`,
  `-spec-299-gemini`, `-spec-299-m-grid`, `-model-signature`, `-opal-setup-catalogue`.
* **Mistakes on purpose:** 8 new ones; 7 noticed, the other is the last nit.
* **Not run:** the whole suite, extended tests, `R CMD check`, and merges with the open branches. The blue shark and swordfish numbers of
  the draft were not calculated again.

# Last check, b6127ebe (Gemini's ten points, against 991d1649)

**Result: all ten are fixed, on Gemini's inputs and beside them. One new point should be fixed or decided before the pull request (H1);
4 nits.** Valid models keep value and gradient to the last bit.

## H1. An import saved by `dev` with `min_age` other than 1 and K multipliers changes its growth without a message

Point 1 gives `index` of a K multiplier a new meaning: the age class, where it was `k_mult_ages - min_age + 1`. Rows saved earlier have the old
numbers and are now read by the new meaning. Import saved by `dev` (925b6f48), `min_age` 0, multipliers at 2 to 4, saved `index` 3 to 5:

| | Mean length at class 3 | `k_mult_ages` |
| --- | --- | --- |
| `dev`, either engine | 54.32 | 2 3 4 |
| b6127ebe, 0.2.0 engine, import not edited | 54.32 (from the record) | 2 3 4 |
| b6127ebe, new engine | **55.64** | |
| b6127ebe, 0.2.0 engine, after any edit of a value | **55.64** | **3 4 5** |

`dev` was right for such a model, where it did not refuse it. No bundled model or case study is one, so few users can have it. *Fix:* such imports can
be told apart: they have the record of the import, a `min_age` other than one step, and no row `growth_first_age`. Setup can shift
their `index` by `min_age - 1`, or stop and ask for a new import. At the least, one line in "What could go wrong".

## Nits

* `opal_setup()` now refuses an import with `A1` after `A2`, which 0.2.0 and `dev` run. With L1 and L2 exchanged as well it is the same curve to the last
  digit shown (20, 42.25, ..., 86.70), so it was a valid model. Under the legacy preset with `"cv"` nothing needs the order.
  Acceptable, but then the draft should say that it holds for imports too.
* One condition has no test: `.opal_config_sd_at_age()` reads the rows in use (`R/config-defaults.R:563`). With all rows in its place the
  two new test files, `test-engine-inputs.R` and `test-config-biology.R` pass.
* When the fit's first reference age lies between two classes of `cfg` (0.5 in an annual model with K multipliers), "Build `cfg` with the first age
  class of the fit" does not help; the second half of the sentence does.
* Draft and NEWS: the draft says "One exception" for `min_age = 0` against one step; ENGINE-SPEC has two now (age-based double normal). The help of
  `opal_config()` names one too. In NEWS the sentences on `init_from()` and on the order of the reference ages stand in the entry of
  `get_sd_at_age()`, with `(#360)` twice. In the checklist "(no output changed)" contradicts the ticked "Changes model output".

## The ten points

1. **Imports with K multipliers:** `min_age` 0, 1 and 3, multipliers at 2 3 4, 2 4 6, 1 3 5 and 6 alone, each with the record and from the tables
   alone: value and gradient of the 0.2.0 engine identical to those of the data without opal's tables; the new engine has the same curve; `index` is the
   class and the ages shown are `min_age + class - 1`. The draft names the old fault, plainly and rightly.
2. **Default fecundity and CV rule:** 150 models: `dt` 1/12, 1/6, 1/4, 1/3; 7 and 10 classes; `A2` at every class from the second, written as `k / 12` and as
   `k * (1 / 12)`; with and without the plus group's adjustment. Fecundity equals weight at age within 1e-9, and `.opal_init_cv_rule()` and `growth_cv_hold`
   are right in all. **No other raw division by `dt` decides a class.** I read all of them: what is left is rounded, has a tolerance, or is
   a value (rates, `growth_age_offset`).
3. **`init_from()`:** by 1/12, 1/6, 1/4 and 1/3 the calls end the message, also against a fit of the 0.2.0 engine; none for cessation on
   either side; one for Richards; no call that setup refuses.
4. and 5. **Order of the ages, equal lengths:** the error comes, the function wants both ages. `.hold_outside()` is identical to the old formula on
   2,000 random cases. Value and gradient are identical to the last bit for the four bundled models against `dev` on both engines, and for 20 small
   models against 3913e371 (both forms, both engines; growth only, variability only, all or nothing estimated).
6. **Rule by version:** the test of the commit has Gemini's input; a count over all versions is noticed.
7. **Start of the grid:** the second growth is named, and once when two rows share it.
8. **`init` with `NA` in part:** numbers and `NA` mixed, in whole numbers, by `index`, over values of the user: values and origins right.
   `NaN`, text, wrong lengths are refused.
9. **Rows in use:** same rows as before for every parameter of seven configurations, imports among them.
10. Done. `init_from()` into incomplete configurations (no biology, a missing row, a missing value, several growths) still runs, though it now builds
    tables of the engine.

* **Mistakes on purpose:** 10 new ones; 9 noticed, the other is the second nit.
* **Run at b6127ebe, 0 failures:** `test-min-age`, `-min-age-imports`, `-growth-cv-outside`, `-default-fecundity`, `-engine-curves`, `-engine-inputs`,
  `-opal-legacy`.
* **Merges:** no conflict with the fork's `dev` (23ffc0f1), a2588be9, 36caeebe or 978853a8; the merged code was not run.
* **Not run:** the whole suite, extended tests, `R CMD check`.
