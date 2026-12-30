# Prototype 05: continuous fishing mortality behind the removal's interface

**A sketch, not code for opal.** For the author of stage 10 (continuous F; DESIGN 8.1, 5.3)
and of stage 6 (the second catch method). opal `001a894f` (`dev` with #417 and part B1 of
#301). Run: `Rscript --no-init-file run.R`, 6 s.

## Question

Is the interface of a catch method enough for catch over an interval with fishing and
natural mortality acting together (the Baranov catch equation), F solved from the known
catch: on the tape, with samples of the catch under selectivity at length (R58), with a cap,
and with the report of catch not taken?

## What it shows

1. **Yes: one new function and one line.** `opal_config(catch_method = "continuous")` and
   `.opal_engine_inputs()` already write the model: a removal that owns the step from 0 to
   1, natural mortality over the interval left to it for the fished numbers and applied by
   the walk to the unfished ones, and samples that are catch-weighted. The method
   (`continuous_removal()`, 45 lines) has the arguments and the value of opal's harvest-rate
   method. The walk, the likelihood, the objective and the report of catch not taken run
   unchanged.
2. **R58 carries over.** The method returns `available`, the catch at age before
   selectivity; opal's likelihood applies the curve at length within the age. The fish at
   length add up to the catch at age. (Mortality is then the same for all lengths of an age,
   the usual approximation of age-structured models with selectivity at length.)
3. **The solve is the cost.** Newton's method on log F with a fixed number of steps: the
   error of the catch was 6e-5 after one step, 9e-11 after two and 1e-14 after three in this
   model (F about 0.03 to 0.05). Each step of each removal event adds about 640 operations
   to the tape (8 ages, 2 fleets): the whole objective is 11,194 operations with the harvest
   rate, 37,738 with three steps and 60,778 with six; one gradient takes 0.08, 0.12 and
   0.18 ms. The number of steps should be a setting, three the default, with the error of
   the catch reported after the fit.
4. **An impossible catch is safe but one cap per event bites here too.** With a catch of
   50,000 t in one year the numbers and the gradient stayed finite, the largest F at age
   stopped at the limit (4), and `.opal_catch_not_taken()` named the year; the other fleet of
   the event lost 94% of its catch with it (same question as in prototype 02).
5. **An observation inside the interval is refused** by the builder ("Move it to 0 or 1").
   An index at mid-year under continuous F, the common case, therefore needs either the
   interval split at the observation (two removals with one F: not what the interface
   offers) or a method that also returns the numbers at given fractions of its interval.
   This is the one place where the interface is too narrow.

## What of opal it uses unchanged

`opal_config()`, `.opal_engine_inputs()` (events, `fished`, catch-weighted accumulators),
`.opal_engine()`, `.opal_walk()`, `.opal_check_removal()`, `.opal_composition_expected()` and
the densities, `.opal_engine_objective()`, `.opal_catch_not_taken()`.

## What it had to copy or change

1. **New:** `continuous_removal()` in `run.R`, with the interface of
   `R/engine-removal.R:14-29`. Its cap has the smooth form of `.opal_harvest_cap()`
   (`R/engine-removal.R:116`), on F instead of the harvest rate; its penalty is its own
   (the squared log of the catch left), because `.opal_catch_penalty()` reads harvest rates.
2. **One line of opal:** `.opal_removal_method()` (`R/engine-removal.R:30-34`) gets
   `continuous = ...`. The catch methods are a `switch`, not a registry as the forms are.
3. **Two options** read from `inputs$options` with defaults: `f_newton_steps`, `f_limit`.
4. `opal_setup()` refuses the configuration by its stage message; the prototype calls the
   builder directly.

## Checks and their numbers (`results.csv`)

| Check | Result |
|---|---|
| Catch of every fleet and year taken, six Newton steps: largest relative error | 1e-14 |
| F of both fleets in year 1 against the two catch equations solved apart in base R | 9e-15 |
| Year 1 by age: numbers at the start = survivors + catch + natural deaths | 2e-16 |
| Unfished numbers against the harvest-rate model | 0 |
| Catch at length of a fleet with a kept curve, summed, against its catch at age | 0 |
| Expected proportions at length of opal's likelihood against those by hand | 4e-17 |
| Gradient on the tape through the solve against central differences (20 parameters) | 4e-9 |
| `nlminb()` runs and lowers the objective | yes |
| Impossible catch: numbers and gradient finite, largest F at the limit, year reported | yes |

Spawning output at the end of this model: 464 with continuous F, 488 with the catch taken
at the start of the year. The catch method is a model choice with an effect of this size.

## Advice to the author of stage 10

* Write the method behind the interface as it is; do not touch the walk.
* Settle the observation inside the interval first (point 5). The cheapest form: the method
  takes the fractions at which records fall and returns the numbers there
  (`N exp(-Z f)`), and the walk runs the index and snapshot events from them. That is a change
  to the interface and to `.opal_engine_check_intervals()` (`R/engine-records.R:542`), small
  now and awkward once three methods exist.
* Consider F as parameters with a likelihood for the catch (DESIGN 8.2, catch with
  observation error) as the second form of this method: no solve, a tape as small as the
  harvest rate's, and the same interface with `catch` as an output only. On the tape a catch
  must be above 0 today (`R/engine-removal.R:15`); that rule goes with it.
* With selectivity at length, mortality within an age is the same for all lengths. If that
  is not wanted, the state needs length (DESIGN non-goal); say so in the documentation.

## What it does not show

* Several partitions (the method works on `[age, partition]` by construction; not run),
  seasons, an interval shorter than the step, initial F with continuous mortality.
* The hybrid method of Stock Synthesis, which uses fewer and cheaper iterations for an
  approximate F; a comparison of accuracy and tape size would decide between them.
* Reference points under continuous F.

Methods: the Baranov catch equation (Baranov 1918); F solved from the catch with a fixed
number of iterations on the tape follows the "hybrid" F method of Stock Synthesis (Methot
and Wetzel 2013), here with Newton steps on log F; the smooth cap follows opal's own.
