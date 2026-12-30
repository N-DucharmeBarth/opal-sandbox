# Prototype 02: two areas with movement on the new engine

**A sketch, not code for opal.** For the author of stage 11b (areas and movement; DESIGN 8.1,
5.4) and of the cap per area (ENGINE-SPEC 13.2). opal `001a894f` (`dev` with #417 and part B1
of #301). Run: `Rscript --no-init-file run.R`, 5 s.

## Question

What has to change in the new engine for two areas with movement at the end of each step,
recruits split between the areas, and fleets that fish in one area each? What does the
harvest-rate cap, one factor per removal event, do then? Is the initial state still an
equilibrium?

## What it shows

1. **The walk needs one new event kind and nothing else.** opal's `.opal_walk()` runs every
   event of the model, unchanged, on two columns of numbers; the removal, the cap, the index
   and the compositions need no change when a fleet's selectivity is given as `[age, area]`
   with zeros where it does not fish. Movement is one matrix product on the state.
2. **The initial state has to change, and this is the real work of the stage.**
   `.opal_survivorship()` solves the plus group one partition at a time. With movement the
   areas are coupled: the plus group is `x (I - S T)^-1`, a solve of the size of the number
   of areas (per age class of the plus group, on the tape). With opal's initial state as it
   is, the share of an age class in the north changed by up to 67% in 11 unfished years in
   this model: it is not an equilibrium, so the reference level of depletion is wrong. With
   initial F the same solve is needed with the removals of each area in it.
3. **The cap per event is wrong for areas but setup can put it right without a change to
   the engine**: one removal event per area at the same fraction. With one event for both
   areas, an impossible catch in the north cut 92% of the catch of the south, whose fish were
   there. With an event per area the south took its whole catch, and where the cap does not
   act the two layouts gave the same objective to the last digit.
4. **A fleet's area is not in the inputs.** `data$fleets$area` exists; no table of the
   engine reads it. It belongs on the removal row, the index record and the accumulator
   (which partitions the fleet meets), not on the selectivity version.

## What of opal it uses unchanged

`partition(cfg, areas = )`, `.opal_engine_inputs()`, `.opal_initial_state()` (R0, B0 and the
stock-recruit curve; its numbers are replaced), `.opal_walk()` and all its operators,
`.opal_harvest_rate_removal()`, `.opal_engine_objective()` and the densities. `move()` also
works and writes a `movement` version, a `matrix` form and a timing row; the prototype does
not use them, because `.opal_engine_inputs()` then makes no event from that row (a model
with `move()` builds inputs **without** movement and without an error; `opal_setup()` does
refuse it, by its stage message).

## What it had to copy or change

1. **A movement operator and its place in the walk** (`walk_movement()`, 1 line; in opal one
   more branch of the `switch` at `R/engine-walk.R:227` and a `movement` kind in
   `.opal_engine_events()`, `R/engine-records.R:491`). Here: `.opal_engine()`
   (`R/engine-walk.R:28`) is replaced by a loop that calls `.opal_walk()` twice per step and
   moves the fished and the unfished numbers between the calls. That this works at all is
   R22 (the walk starts from a state and returns one).
2. **The equilibrium with movement** (`survivorship_with_movement()`, 15 lines) in place of
   `.opal_survivorship()` (`R/engine-walk.R:49`), without initial F.
3. **Patch `.opal_engine_curves()`** (`R/engine-curves.R:343`): selectivity and selected
   weight as `[age, area]`, zero where the fleet does not fish; the key and the curve at
   length as lists by area.
4. **Patch `.opal_composition_binned()`** (`R/engine-likelihood.R:55`): the curve at length
   inside the sum over partitions (as in prototype 01). Without it a fleet that keeps its
   curve within an age (R58) would count the fish of the other area in its samples.
5. **Inputs that setup would write**: a settlement row per step and area with its share (the
   builder repeats *one* `recruitment` row, `R/engine-records.R:612-627`); the areas of each
   fleet; two movement parameters (`move_logit`); a removal event per area (check 3.5).

## Checks and their numbers (`results.csv`)

| Check | Result |
|---|---|
| Every fleet in both areas, recruits 0.7/0.3, movement 0.25 and 0.05: objective terms and numbers summed over areas against one area | 2e-16; 1e-15 |
| Fleet a north, fleet b south, full mixing: objective terms and spawning output against one area | 2e-10; 2e-10 (small constants of the engine act on halved quantities) |
| Partial movement: unfished numbers over both areas against one area (no fish made or lost) | 4e-16 |
| Initial state with movement: share of each age in the north after 11 unfished years | change 2e-16 |
| Plus group by area against the series summed by hand to 400 terms | 9e-16 |
| opal's initial state in the same model | change up to 67% |
| Gradient on the tape, movement rates included, against central differences (22 parameters) | 1.5e-8 |
| One removal event, catch of the north impossible: catch lost in the south | 92% |
| One removal event per area: catch lost in the south; objective where the cap is idle | 5e-10; same |
| Operations on the tape: one area 11,194, two areas 16,278 | 1.45 times |

## Advice to the author of stage 11b

* Add the `movement` event and operator; leave the rest of the walk alone.
* Write the initial state for coupled partitions first: it is the only part that is new
  mathematics, and reference points and projections need the same solve. Consider making
  `.opal_survivorship()` take "what one step does to a vector of numbers" as a matrix, so that
  one function serves one area, several areas and initial F.
* Make setup write one removal event per area (and give fleets, indices and samples their
  area). The cap, its penalty and the "catch not taken" report then work per area as they are.
  This answers the open question of ENGINE-SPEC 13.2 without changing the removal's interface.
* The recruits of the walk carry the bias adjustment and the initial state does not, so
  unfished numbers are not constant in time even with one area. Reports that divide by
  "unfished" should say which of the two they mean.
* Movement by age, by time (versions) and with deviations is one `T` per age and step in the
  same operator; the cost is `ages x areas^2` per event, small beside the compositions.

## What it does not show

* More than two areas, movement by age, estimated movement with random effects, tagging.
* Initial F by area, a stock-recruit curve or pool per area, recruitment deviations by area
  (the deviation map has one block; ENGINE-SPEC 13.2).
* Areas together with sexes (each is a column: nothing in either prototype depends on what
  a column means, but it was not run).
* The batched composition product, outputs by area, reference points.

Method: movement as a matrix on numbers at age after survival, and the equilibrium by a
linear solve, are standard for area models (e.g. MULTIFAN-CL, Fournier et al. 1998).
