# The new engine: population model, with a cap on the harvest rate

## What this changes

This adds the population model of the new engine: growth and the other curves, the unfished and initial states, and a walk through the events of each step (catch, natural mortality, ageing, spawning, recruitment). It reads only the tables that `opal_setup()` already makes (#298). **Nothing uses it yet:** `opal_obj()` stays on the 0.2.0 engine until #301, so no model, message or result changes.

Under the legacy preset it reproduces 0.2.0 on the four bundled models, apart from rounding. New compared with 0.2.0:

* **The catch can no longer remove more fish than there are** (#351). One factor per removal event keeps the largest harvest rate at age, summed over fleets, below 1. It is exactly 1 in the bundled models and starts to act at a rate of about 0.97.
* **The penalty on catch that cannot be taken** reads that same rate. 0.2.0 reads the sum of the fleets' rates, which can pass 1 although every age has fish left. The legacy preset keeps the 0.2.0 rule.
* **The youngest age class does not count in spawning output** under the default preset, neither in B0 nor later (decided 2026-12-24). This is a change of rule. 0.2.0 counts it in B0 but takes later spawning output before recruits arrive, so an unfished stock whose youngest class spawns settles below B0. If the bundled models used the default preset, numbers at age would change by 1.2e-7 at most and spawning output by 4e-8. The legacy preset keeps the 0.2.0 rule. From #301 on, `opal_setup()` will say when more than 0.1% of the spawning output is left out, and stop when no other class spawns.
* **Catch not taken** is reported by fleet and step. The message to the user comes with #301.
* **A new form** of growth, natural mortality or recruitment needs a function and an entry in the form registry; the engine has no list of forms (#384).

To review, read the eight commits in order:

1. Columns and options that the engine needs and the tables lacked. This also fixes a table without rows, which could get a column of length 1.
2. Curves (`R/engine-curves.R`) and the registry.
3. Catch and the cap (`R/engine-removal.R`).
4. Initial state and walk (`R/engine-walk.R`).
5. Equality with 0.2.0.
6. Biology that differs by partition has a table with a row for each set of partitions that shares it. The engine still runs one biology for all, and stops where an event asks for another.
7. The first age is a whole number of steps where `min_age / dt` is one but for rounding (5 months are not exactly 5 steps of a month).
8. The youngest age class and spawning output.

Please check these in particular:

* **The gradient where the cap acts** has a kink if a second fleet catches only some of the ages that tie for the largest rate. There the tests ask only for finite values.

## Checks and sources

**Checked** on Linux with R 4.6.2, at e619e168 on 9d7311a5 (part 2 of #298).

* **Against 0.2.0**, at the start values and with every parameter changed: numbers at age, spawning output, harvest rates, catch, index quantities and compositions differ by 5e-14 at most, relative. Unfished numbers, R0 and the stock-recruit values are identical on the bundled models. Quarterly steps, two catches in a step and the other growth forms are covered too.
* **Gradients** of every parameter agree with 0.2.0: the largest absolute difference is 9e-13, beside a largest element of 1,311. Relative to the element itself the worst is 1.8e-10, in one that is nearly 0.
* **Hand calculations** for each part, and central differences where the cap acts. Of 23 errors put into the walk and the removal one at a time, the hand calculations found 21; the two missing checks were added.
* **Full test suite with the extended tests** (`OPAL_EXTENDED_TESTS=true`): 0 failures, 22,984 checks passed. Four tests were skipped: the benchmark (its memory cases ran separately, below), the two Opakapaka simulation self-tests, which have their own switch, and one that runs only in R CMD check. The tests against opal 0.2.1 are included and pass.
* **R CMD check** (no vignettes, no manual): 0 errors, 0 warnings, 2 NOTEs (`.renvignore`, and `head` and `tail` without their package), as before.
* **Same output as before:** all 9,966 captures of tables, messages, engine inputs and objectives are identical to those of the base.
* **Memory, the 8 cases that build data, configuration, import, setup or model inputs:** all pass. `opaka_setup` allocates 15.78 MB (gate 16.06 MB).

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

NEWS: none, as nothing changes for users before #301.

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
