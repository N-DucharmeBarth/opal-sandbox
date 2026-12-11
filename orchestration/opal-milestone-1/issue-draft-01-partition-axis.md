Decision for milestone "Configuration contract and stage 1a" (dev/DESIGN.md §11, "Sequencing and contract").

## Decision (project lead, 2026-12-10)

**Option 1, form (a): a flat partition axis from stage 1b**, `N[age, p]` over the rows of a partition table, length one in current models. The state carries only the current step; history is built on request after the fit. Transitions use index sets built in R (no dense partition-by-partition products on the scalar tape). The options below are kept for the record.

## Evidence (sandbox prototype, 2026-12-10)

A minimal RTMB event-walk engine in three layouts (age only; flat `N[age, p]`; separate `N[age, sex, area]`) on a shark-like and a tuna-like model with 1-8 partitions: identical tapes and bit-identical objective and gradient in every layout. Run-time cost the same within timer noise; the axis costs nothing at run time for one-partition models (tape x1.000), only +1-21% in one-off tape build. Keeping time out of the state (state only, history built after the fit on request) is no slower at run time than today's `number_ysa` layout and builds faster. Recommendation of the prototype: flat axis, from stage 1b, with transitions on index sets (a dense partition-by-partition movement matrix would add real operations).

## Question

Does the population state in stage 1b carry a partition axis from the start, of length one where no partition is used? And if so, in what form?

## Context

* §5.1: N is an array over partition dimensions; age always present, sex, area, growth morph and natal origin optional.
* §7 (population structure): no hard-coded single sex, area, season or growth morph; the proposed guarantee is a partition axis from the start.
* §7 (interfaces): return shapes and table layouts are a public interface, and planned partitions must fit them without a breaking change.
* Stage 1a defines the configuration tables (`version_map`, `spawning`, `recruitment`) that need a partition-group column if the answer is yes, so this must be settled before the 1a specification ({{W0}}).

## Options

1. **Partition axis from stage 1b (the design document's proposal).** N is age × partition from the first engine commit; the partition axis has length one in every current model. Configuration tables and `get_*()` outputs carry a partition-group column from stage 1a.
   * Form (a): one flattened partition axis whose levels are the combinations of sex, area and morph, described by a partition table (cheap transitions along one axis; one index for maps).
   * Form (b): separate array dimensions per partition (closer to the mathematics; more index bookkeeping and tape structure per dimension).
2. **Add partition dimensions when stages 11a/11b build them.** Simpler 1b; every operator, table and output layout is revisited at 11a, which falls in the March-April window before the freeze.

## Proposal

Option 1, form (a). Stage 1b benchmarks single-partition models against 0.2.0 (design principle 2) to show the axis costs nothing material.

## Acceptance

* Answer recorded: a docs PR into `dev` moves it from §11 to §9 of `dev/DESIGN.md` (and updates §5.1/§7 if the form is chosen); this issue closes with that PR.

## Design note

This is the §7 population-structure guarantee itself. Option 2 conflicts with §7 "return shapes are a public interface" unless every 1a table already reserves the column.
