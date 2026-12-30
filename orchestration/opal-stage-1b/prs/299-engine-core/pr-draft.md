# The new engine: population model, with a cap on the harvest rate

## What this changes

This adds the population model of the new engine: growth and the other curves, the unfished and initial states, and a walk through the events of each step (catch, natural mortality, ageing, spawning, recruitment). It reads only the tables that `opal_setup()` already makes (#298). **Nothing uses it yet:** `opal_obj()` stays on the 0.2.0 engine until #301, so no result changes. `opal_setup()` refuses three kinds of natural mortality that it accepted before (see "Fixes of the reviews" and "Natural mortality by length").

Under the legacy preset it reproduces 0.2.0 on the four bundled models, apart from rounding. New compared with 0.2.0:

* **The catch can no longer remove more fish than there are** (#351). One factor per removal event keeps the largest harvest rate at age, summed over fleets, below 1. It is exactly 1 in the bundled models and starts to act at a rate of about 0.97.
* **The penalty on catch that cannot be taken** reads that same rate. 0.2.0 reads the sum of the fleets' rates, which can pass 1 although every age has fish left. The legacy preset keeps the 0.2.0 rule.
* **The youngest age class does not count in spawning output** under the default preset, neither in B0 nor later (decided 2026-12-24). This is a change of rule. 0.2.0 counts it in B0 but takes later spawning output before recruits arrive, so an unfished stock whose youngest class spawns settles below B0. If the bundled models used the default preset, numbers at age would change by 1.2e-7 at most and spawning output by 4e-8. The legacy preset keeps the 0.2.0 rule. From #301 on, `opal_setup()` will say when more than 0.1% of the spawning output is left out, and stop when no other class spawns.
* **Catch not taken** is reported by fleet and step: the catch in the data minus the catch that the model takes, whether the cap cuts it or the fleet finds almost no fish that it selects. The message to the user comes with #301.
* **A new form** of growth, natural mortality or recruitment needs a function and an entry in the form registry; the engine has no list of forms (#384). A user's own script cannot make that entry yet (#305, #384): until then the registry is inside the package. The engine stops, and names the form, when its function returns a curve of the wrong length, a matrix or a list or, for growth and stock-recruit, lacks a value that the engine uses. A stock-recruit form may leave out B0, alpha and beta, which are only reported.

To review, read the commits in order:

1. Columns and options that the engine needs and the tables lacked.
2. Two tests of #298's tables follow the first commit, see below.
3. Curves (`R/engine-curves.R`) and the registry.
4. Catch and the cap (`R/engine-removal.R`).
5. Initial state and walk (`R/engine-walk.R`).
6. Equality with 0.2.0.
7. The youngest age class and spawning output.
8. Tests written from the specification (`test-spec-299-*.R`), first written before the engine was seen, then adapted to its names and extended.
9. Catch not taken in those tests, see below.
10. The fixes of the reviews, the penalty on catch that finds no fish, and natural mortality by length, each with its tests.

**Models whose partitions differ in biology** have correct tables, but the engine runs one biology for all partitions until stage 11a. A check stops such a model; `opal_setup()` calls it from #301 on, and does not accept partitions today.

**Tests of #298 that changed.** Under the legacy preset a fleet without an initial F has the 1e-8 of 0.2.0, held as a constant. In `test-spec-298-tables.R`, "initial_removals: fleet, position of its F and selectivity at step 1" now expects a third row, for the survey, and "without initial rows both tables are empty" expects no rows under the default preset only.

**Expected values changed in the specification tests.** Only for catch not taken, which now includes the catch lost to the 1e-6 in the denominator of the harvest rate (at most 1e-6 x the harvest rate while the fleet has fish). Changed in `test-spec-299-cap.R`:

* "a catch below 0.96 is taken in full": 266e-6 / 280 instead of 0;
* "many small rates with sum(u) near 1 are not capped": 0.21e-6 per fleet instead of 0;
* "a cap on two overlapping fleets": catch x (1 - cap x V / (V + 1e-6)), with V the fish that the fleet can take, instead of catch x (1 - cap); twice, for the walk and for the table;
* "an infeasible catch leaves positive numbers": the same formula;
* "the factor and the catch not taken are reported per event and fleet": the same formula; twice.

The first two and the last compare to 1e-6 instead of 1e-10, because the difference of two nearly equal catches has fewer digits. The reference walk in `helper-spec-299.R` follows the same rule. No other expected value changed.

Please check this in particular:

* **The gradient where the cap acts** has a kink if a second fleet catches only some of the ages that tie for the largest rate. There the tests ask only for finite values.

## Fixes of the reviews

* **`opal_setup()` checks natural mortality at every age.** It must be above 0 at the last age, for every form, and finite and not below 0 at the others. Two cases passed before: a single value of 0 without a `basis`, which on `dev` stops later when the model is built, and a negative value at a younger age, which runs on `dev`. No bundled model is affected.
* A step without a recruitment deviation has a deviation of 0; its recruitment was NA.
* Maturity and fecundity with no age in common have their own message (given from #301 on).
* What a catch method or a form returns is checked at every event, with its dimensions and types.
* A walk over some of the steps gives NA for what it did not reach.
* Each curve is calculated once per version, also when biology changes by step.
* Biology that changes by step no longer stops the tables of a model without compositions.

**Memory of `opal_setup()`.** The check of parameters that share a value copied the rows for every label, also for labels with one element, which have nothing to agree with. It now looks only at labels that several elements share, with the same checks and messages. This is not part of the engine; it is here because the memory gate measures `opal_setup()` (numbers below). It saves more than the new tables cost, so the gate would not show later growth of up to about 3 MB until its baseline is refreshed.

**Tests that changed with these fixes:**

* `test-engine-records.R`, the deviation map: rows for steps 2 to 5 instead of an entry with NA;
* `test-spec-299-cap.R`, "R29: one term per removal event": catches of 60, 30, 30 and 4 instead of 20, 20, 8 and 8, with rates and penalties by hand;
* `test-spec-299-cap.R`, "R53: the factor and the catch not taken": the fish that a fleet can take and the cap by hand;
* `test-spec-299-gemini.R`: one comment said which values place a logistic curve, and was wrong. No expected value changed.

On the four bundled models value, gradient and every reported value are bit-identical to before these fixes, and building the walk's tape takes 3% to 5% longer.

## Penalty on catch that finds no fish

**Under the default preset, the infeasible-catch penalty now also covers catch that is lost because a fleet's selectivity finds almost no fish** (#351, decided 2026-12-24). Before, an optimiser could move a selectivity off all fish at no cost. Each fleet with catch adds a term on the logarithm of the share of its catch that is found (ENGINE-SPEC R29). It is exactly 0 when the fleet can take one unit or more. A small number, 1e-24, keeps it finite when a curve rounds to exactly 0; with 1e-30, 4 of 150 such starts of a small model with a double Richards curve did not converge in `nlminb()`, with 1e-24 all did. The numeric pass reports it per removal event and fleet as `lost_catch_penalty`, beside `catch_not_taken`. The legacy preset has no such term.

**The rate that the first part of the penalty reads now counts that lost catch too.** The model loses catch / V - catch / (V + 1e-6) of a fleet's rate to the 1e-6, so a fleet that finds almost no fish looked as if its catch were easy to take. The penalty adds, per fleet, the lost part times the largest value of its curve. This is a bound on the largest rate at age without the 1e-6: equal to it with one fleet, never below it, and above it only when a fleet that finds almost no fish is off the ages with the largest rate. The exact rate would add 6.5% to 27.7% to the tape, the bound 0.4% to 1.8%. The cap and the catch taken do not change.

* **Models that take their catch:** on the four test models (`opakapaka`, `io_yft`, `opal_baseline`, `wcpo_bet`), at the start values and with every parameter changed, the objective and every reported value are bit-identical under both presets. The term's own value and gradient are exactly 0. Gradients are bit-identical under the legacy preset. Under the default preset they differ by up to 4e-14 relative in a few elements (at most 36 per model). They come from the order of a sum on the tape: unrelated operations added to the tape of the old code change gradients by up to 1.5e-14.
* **The way back:** the gradient agrees with central differences at selectivities of 1e-6, 1e-9, 1e-12 and 1e-20. In a small model with a logistic curve, `nlminb()` from 173 starts that find almost no fish took the catch in none before and in all now.
* **Starts that still fail:** of 150 double Richards starts with a very small but non-zero amount to take, 6 converge without taking the catch (146 did before). They end on curves with one or two ages and a height of about 1e-8 (the descending limb starts right behind the ascending one, and this form is not scaled to a maximum of 1) and take 79% to 81% of the catch. A wider curve takes all of it, but fits the composition much worse on the way, and the optimiser does not cross that. They are 500 to 810 units worse than the best fit, and R53 names the fleet.
* **Cost on the tape of the whole objective:**

  | | Cap alone | Both parts of the penalty add | Cap and penalty together |
  |---|---|---|---|
  | Opakapaka | 13.9% | 2.7% | 17.0% |
  | `io_yft` | 4.9% | 5.4% | 10.6% |
  | `opal_baseline` | 2.3% | 1.2% | 3.6% |
  | `wcpo_bet` | 3.8% | 5.1% | 9.1% |

  The first and last columns are relative to no cap, the second to the cap alone. The limit of 5% in R28 was set for the cap alone.
* **Four expected values changed** in `test-spec-299-cap.R`, because the rate in the penalty has 1e-24 where it had 1e-6. The rate itself changes by about 1e-8:
  * "R29: the engine takes each eps from the options";
  * "R26/R53: a cap on two overlapping fleets" (63.0010000000 to 63.0010010335);
  * "R26: the largest rate is over ages, with the numbers over partitions";
  * "#351: an infeasible catch leaves positive numbers, under both demands".
* **One expectation changed** in `test-engine-walk.R`, "catch that a fleet finds no fish for is not taken, with a factor of 1": the penalty was 0 there and now has the new terms.

* **Where the penalty ends.** For one fleet with a catch of more than about 14 times what its curve can reach at full height, the penalty falls again once the curve finds less than about 1e-24 of a unit; from about 42 times, a selectivity of exactly 0 is cheaper than the fish. With several fleets the demands add, so it comes at a smaller catch of each. R29 gives the numbers, and the table of catch not taken names the fleet.
* **Why 1e-24 and not less.** With 1e-40 the first of these limits goes away, but fewer fits find the way back at the likelier catches. Of 600 starts each that find almost no fish, this many end on the fish (small model, double Richards curve):

  | Catch over the fish within reach | 0.01 | 2 | 5 | 15 | 30 |
  |---|---|---|---|---|---|
  | 1e-24 (kept) | 591 | 442 | 344 | 253 | 214 |
  | 1e-40 | 591 | 378 | 332 | 269 | 237 |

  200 other starts by the reviewer show the same, also with a second fleet.

## Natural mortality by length

**`opal_setup()` stops when natural mortality is given by length and an age class has almost no fish on the length bins** (new message `setup_mortality_length_bins`). Such a class got a mortality near 0 instead of the one given, without a message. **Under the legacy preset it warns** and names each class with the mortality it gets, and the model runs, because opal 0.2.0 does the same: a test imports the Opakapaka example with mortality by length and bins from 30 cm and gets the objective of 0.2.0 exactly. Where such a class gets a mortality below 0 (possible when the SD of length is negative), setup stops under both presets, although 0.2.0 runs it. No bundled model has mortality by length. Weight and selectivity by length have the same limit; they are left as they are (#304).

Messages about a catch method now say which type is wrong, and a function is no longer accepted as a number. Three message texts in `test-engine-walk.R` changed with this.

## Checks and sources

**Checked** on Linux with R 4.6.2, on the final code (38afc87e, on `dev` 62620643): the full test suite, R CMD check, the captures and the memory case `opaka_setup`. The comparisons with 0.2.0 by hand, the gradients, the other memory cases and the table of times below are from before the fixes of the reviews; the tests of equality with 0.2.0 ran again, on the final code too.

* **Against 0.2.0**, at the start values and with every parameter changed: numbers at age, spawning output, harvest rates, catch, index quantities and compositions differ by 5e-14 at most, relative. Unfished numbers, R0 and the stock-recruit values are identical on the bundled models. Quarterly steps, two catches in a step and the other growth forms are covered too.
* **Gradients** of every parameter agree with 0.2.0: the largest absolute difference is 9e-13, beside a largest element of 1,311. Relative to the element itself the worst is 1.8e-10, in one that is nearly 0.
* **Hand calculations** for each part, and central differences where the cap acts. Errors were put into the engine one at a time, in four separate rounds, to see whether a hand calculation notices them:
  * 23 by the author of the engine: 21 noticed, two checks added.
  * 52 by the author of the specification tests: 46 noticed, six checks added. All 52 are noticed.
  * 34 by the reviewer: 29 noticed, five checks added, and a sixth for the ages of growth. Each fails on its error.
  * 23 that a later review found unnoticed: a check for each; all are noticed.
* **Full test suite with the extended tests** (`OPAL_EXTENDED_TESTS=true`): 0 failures, 44,914 checks. Four tests were skipped: the benchmark (its memory cases ran separately, below), the two Opakapaka simulation self-tests, which have their own switch, and one that runs only in R CMD check. The tests against opal 0.2.1 are included and pass.
* **R CMD check** (no vignettes, no manual): 0 errors, 0 warnings, 2 NOTEs (`.renvignore`, and `head` and `tail` without their package), as before.
* **Same output as before:** all 9,966 captures of tables, messages, engine inputs and objectives are identical to those of `dev`.
* **Memory, the 8 cases that build data, configuration, import, setup or model inputs:** all pass. `opaka_setup`, baseline 14.60 MB, gate 1.10:

  | | MB | Relative to the baseline |
  |---|---|---|
  | `dev` (c4926d37) | 15.51 | 1.062 |
  | with #298, part 2 | 15.77 | 1.080 |
  | with this engine, with or without the penalty on lost catch | 15.84 | 1.085 |
  | with the check of shared elements | 12.60 | 0.863 |
  | final code | 12.61 | 0.864 |

Whole objective with the likelihoods of 0.2.0:

| | Cap adds to the tape | Gradient, ms: 0.2.0 / new | First build, s: 0.2.0 / new | Peak memory, MB: 0.2.0 / new |
|---|---|---|---|---|
| Opakapaka | 13.9% | 0.59 / 0.72 | 0.7 / 0.5 | 72 / 87 |
| `io_yft` | 4.9% | 9.4 / 10.6 | 35 / 1.4 | 267 / 218 |
| `opal_baseline` | 2.3% | 60.8 / 59.8 | 36 to 43 / 5.3 to 6.1 | 625 / 534 |
| `wcpo_bet` | 3.8% | 9.4 / 9.1 | 30 / 1.2 | 260 / 247 |

The specification allows about 5%, waived for Opakapaka. Gradient times were taken on a busy machine and their ranges overlap; Opakapaka and `io_yft` look somewhat slower with the new engine.

**Not run:** Windows, macOS, the timing cases, the instruction counts, the vignettes and the PDF manual.

**Sources.** The population model is that of opal 0.2.0, which Darcy Webber ported from their package `sbt`; the walk over a table of events is opal's own. Stock-recruit curve: Beverton and Holt (1957), with steepness after Mace and Doonan (1988). Bias adjustment: Methot and Taylor (2011). Growth: Schnute (1981), Richards (1959), Maunder et al. (2018), and Stock Synthesis (Methot and Wetzel 2013) for K at age, the plus group and the SD of length. The cap is opal's own; the idea of a smooth hinge on the harvest rate is Kim's (2026). The penalty is `posfun` of AD Model Builder in the smooth form of kaskr/adcomp issue 7. A test uses the catch equation of Baranov (1918). Each file names its sources at the top.

**NEWS** (for the version after 0.2.9001; the new engine itself gets its entry with #301):

> * `opal_setup()` checks natural mortality at every age. It stops when it is 0 at the oldest age, which the plus group cannot be calculated with, or below 0 or not finite at any age. A negative value at a younger age ran before (#299).
> * `opal_setup()` stops when natural mortality is given by length and an age has almost no fish on the length bins. Such an age got a mortality near 0 instead of the one given, without a message. Extend the length bins, or give natural mortality by age. A model imported from opal 0.2.0 runs as before, with a warning that names the ages and the mortality they get (#299).

Closes #299. Part of #351, whose message and MCMC test are still to come.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [x] `devtools::check()` passes locally (run as `R CMD check`, without vignettes and manual)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (none changed)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HxAj7oAisPXT19tb8
