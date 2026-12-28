# Prototype 04: a projection one step at a time from a supplied state

**A sketch, not code for opal.** For the author of projections (#310) and of closed-loop
simulation (DESIGN 8.1 stage 9, 8.2). opal `001a894f` (`dev` with #417 and part B1 of #301).
Run: `Rscript --no-init-file run.R`, 7 s.

## Question

Closed-loop simulation needs the model as a function "state, this step's catch and
recruitment deviation -> next state, and what would be observed". Does the new engine give
that as it is, inside the years of the model and past its last year, with the same numbers as
a run in one go? What must the state hold, and what does a call cost?

## What it shows

1. **Yes, with no change to the engine.** `.opal_walk()` starts from a state, runs any rows
   of `events`, and returns the state (ENGINE-SPEC R22 holds in the code). Twelve calls of
   one step gave the numbers, spawning output, index quantity, catch and recruits of one run
   to the last digit, also with the catch of each year set from the index of the year before.
2. **The state is small and plain**: numbers at age by partition, fished and unfished, and
   the spawning records that a later settlement reads. With no delay between spawning and
   settlement (every model today) numbers alone are enough, so a state made by another
   program can be handed in.
3. **A year past the end is rows in four tables**, not new code: the last year's `events`,
   `removals` and `settlement` rows again, and one more value in `deviation_map$r0`, the
   constant part of the deviation map, so a projected recruitment deviation is a number and no
   parameter is added. One projected year equalled the model set up with a 13th year exactly.
4. **Each call pays for the whole model.** `.opal_walk()` prepares its tables at every call
   (splits of all removals and settlement rows, the share of every settlement row, survival
   factors, the records by number), so one step costs 2.0 ms in a 12-year model, 4.2 ms in a
   48-year one and 6.2 ms in a 96-year one, against 0.5 to 0.9 ms per year for a run in one
   go (`cost.csv`). For 1,000 replicates of 30 years that is 1 to 3 minutes of overhead:
   bearable, and removable.
5. **Versions and curves are made once.** The curves are those of the parameters at the
   start; a projected year copies the versions of the last year. A projection that changes
   selectivity or growth in the future needs rows in `versions` for it, as a model year does.

## What of opal it uses unchanged

Everything: `.opal_engine_inputs()`, `.opal_engine_curves()`, `.opal_initial_state()`,
`.opal_walk()`, `.opal_recruitment_multiplier()`, the removal.

## What it had to copy or change

Nothing was copied from opal. New, in `run.R`:

1. `step_events()` and `one_step()` (20 lines): the rows of `events` of a step, the catches
   of its removals replaced, one call of the walk (`R/engine-walk.R:187`), and the picking of
   that step's records from vectors that have one element per record of the whole model (the
   rest are NA).
2. `add_step()` (30 lines): a year added to `events`, `removals`, `settlement` and
   `deviation_map$r0`, with new event numbers, a new spawning record and the terminal event
   moved to the end. It writes no observations. Because rows find each other by number
   (`event`, `ref`, `spawning_record`, `deviation`), a copy must renumber five columns; a
   helper in opal that does this once would save every later author the same care.

## Checks and their numbers (`results.csv`)

| Check | Result |
|---|---|
| 12 calls of one step against one run: numbers at the end, fished and unfished | difference 0 |
| Spawning output, index quantity, catch and recruits of every step | 0 |
| From a state of numbers at age alone, handed over after year 6 | 0 |
| Closed loop over years 4 to 12 against one run with the catches the rule set | 0 |
| One year past the end against the model set up with 13 years | 0 |
| Ten years past the end with random recruitment: same from the same seed, different from another | yes |
| A deviation of 0.5 in a projected year multiplies its recruits by exp(0.5) | 0 |

## Advice to the author of #310

* Build projections on `.opal_walk()` with added rows; do not write a second loop. The
  equality with a longer model is then a test that costs one line.
* Put the fixed part of the walk (the splits, shares and survival factors) in a function
  called once, or let the walk take them ready-made; a step then costs what a year of a run
  costs. This is the only change to the engine that this prototype asks for, and it changes
  no result.
* Give the state a constructor and a check (dimensions, partitions by name, the spawning
  records it must carry for the delay of the model), and store the partition names with it:
  a state handed in from outside is matched by position today.
* Catch by a rule in weight goes through the same removal and cap as data: a rule that asks
  for more than the stock holds is cut and reported as catch not taken. Rules in F need the
  continuous-F method (prototype 05).
* Observation error is not here: `one_step()` returns the expected index quantity and
  catch at age; drawing from them is what the `simref` branch of each likelihood does (R7).

## What it does not show

* Projection on the tape (for standard errors of projected quantities by the delta method).
* A delay between spawning and settlement, several partitions, or steps that are seasons.
* Reference points (the same walk run to equilibrium; not tried).
* Future versions with deviations (a random walk in selectivity continued past the end).
