# Prototype 03: catch pulses and observations inside a step, with the biology of their time

**A sketch, not code for opal.** For the author of stages 5 and 6 (biology timing and
data-driven timing; DESIGN 8.1, 5.2). opal `001a894f` (`dev` with #417 and part B1 of #301).
Run: `Rscript --no-init-file run.R`, 5 s.

## Question

An annual model: fleet a fishes at 0.25 of the year, fleet b at 0.75, each sampled when it
fishes, an index at 0.5. What does the new engine need so that each event reads the lengths
and weights of its own time, and what does that cost?

## What it shows

1. **Events at any fraction are already there.** `timing()` writes them and
   `.opal_engine_inputs()` makes the removals, snapshots, index and the survival intervals
   between them, in the right order. A fleet with two pulses in a step and one sample for
   both is written too (a catch-weighted accumulator from the first pulse to the last).
   `opal_setup()` refuses these configurations only because of the next point.
2. **Biology at the time of the event is six expressions in one file**, plus setup's part.
   The table `biology` has a `fraction` column, always 0 today; events and records already
   name a biology row. With one row per fraction, the engine needs only to read growth at
   `age + fraction` and to keep its stored curves apart by fraction (`edits.txt`). The walk,
   the removal, the likelihood and the objective are unchanged.
3. **It matters.** In this model the expected mean length of fleet b's sample moved from
   71.7 to 72.9 cm, the fish taken for 100 t from 22.2 to 21.6 thousand, the final spawning
   output from 463.5 to 472.7 and the objective at the starting values from 923 to 1135.
4. **One thing is wrong as built: a sample over several pulses has one key.** The
   accumulator sums catch at age over its pulses and the record names one biology row, so the
   lengths of the first pulse are used for all (check 4.7: the sample covers events 6 to 8
   and names row 2). Summing at age is only right while all pulses share a biology. The
   accumulator should turn each pulse into lengths before it adds, or setup should give a
   pulse of another biology its own accumulator and the record a list of them.
5. **The builder ignores a spawning time.** `timing(cfg, "spawning", fraction = 0.5)` is
   accepted and `.opal_engine_events()` still puts spawning at the end of the step
   (`R/engine-records.R:491`, by its own comment until stage 7), without a message at that
   level.
6. **Cost** (operations on the tape, same model): biology at the start only 13,126; at three
   times 15,910 (1.2 times); at twelve times, each year's index and samples in their own
   month, 22,270 (1.7 times). Each further time is one more key and one more selectivity at
   age per fleet that fishes then. Snapping times to months, or to the middle of a season,
   keeps this bounded: a configuration choice for stage 6.

## What of opal it uses unchanged

`timing()`, `.opal_engine_inputs()` (events, removals, accumulators, survival intervals),
`.opal_engine()`, `.opal_walk()`, the removal, `get_pla()`, the densities and the objective.

## What it had to copy or change

1. **Setup's part** (`biology_by_fraction()` in `run.R`, 15 lines): one row of `biology` per
   fraction at which an index, snapshot or removal happens; the row of each such event and of
   each composition record. In opal: `.opal_engine_biology()` (`R/engine-inputs.R:230`, writes
   `fraction = rep(0, n)`) and `.opal_engine_biology_at()` (`:262`, by step only).
2. **Six edits in `R/engine-curves.R`** (exact text in `edits.txt`):
   * `.opal_engine_growth_curve()` (`:188`): the ages are `... - 1 + row$fraction`, and the
     name under which the curve is kept gets the fraction;
   * `.opal_engine_growth_at_age()` (`:196`): the same ages for the SD;
   * `.opal_engine_mean_at_age()` (`:220`): the kept name gets the fraction;
   * `.opal_engine_curves()` (`:343`): rows share a key only at the same fraction, and the
     kept name of the selected weight gets the fraction.
   The four kept names are the risk: a curve stored under a name that lacks the fraction is
   silently reused for another time. A test with two rows that differ only in fraction
   catches it.

## Checks and their numbers (`results.csv`)

| Check | Result |
|---|---|
| Rows at fraction 0 only: the edited engine against opal's objective terms | difference 0 |
| Mean length at age of each row against von Bertalanffy at age + fraction, by hand | 6e-16 |
| A row at fraction 1 against the next age class at fraction 0 (length and SD) | 0 |
| Numbers of year 2 against the events of year 1 by hand (M in quarters, two catches) | 2e-16 |
| Index quantity at 0.5 and catch in weight of fleet b at 0.75, by hand with the lengths of those times | 1e-16; 7e-16 |
| Gradient on the tape against central differences, 25 parameters, growth free | 5e-9 |

## Advice to the author of stages 5 and 6

* Fill `biology$fraction` in the builder and make the six edits; do not add a second way of
  timing biology.
* Decide what "age + fraction" means for quantities given as vectors at age (weight,
  maturity, M at age): here they stay those of the class for the whole step. Weight from
  the length-weight relationship follows the lengths by itself.
* Fix the accumulator over pulses (point 4) before catch over an interval (stage 10), which
  has the same question: which lengths does a catch taken over half a year have?
* Ages are counted in steps in the growth call; a fraction of a step is therefore the right
  unit whatever `dt` is.

## What it does not show

* Spawning or settlement inside a step (stage 7): the builder has no place for it yet, and
  the survival to the time of spawning and the initial state must agree with it.
* Seasons (several steps per year) together with fractions: nothing here depends on `dt`,
  but it was not run. Growth forms other than von Bertalanffy; the plus-group adjustment.
* The batched composition product with keys of several fractions.
