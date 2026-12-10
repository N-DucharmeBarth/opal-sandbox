Part of milestone "Configuration contract and stage 1a" (dev/DESIGN.md §5.4, §5.5, §5.7, §8.1 stage 1a).

## Goal

The structural configuration tables: `timing`, `versions`, `version_map`, `recruitment` (L) and `spawning` (W), with defaults, able to express today's engine exactly.

## Scope

* Schemas from the specification (#{{W0}}), including the partition-group column (#{{D1}}).
* Defaults that describe today's opal: catch at the start of each season, biology at one time in the step, recruits entering at the start of the year from that year's spawning biomass, one spawning pool of mature females, time-invariant selectivity per fishery (with today's length and age bases).
* Rows the engine cannot yet run (blocks, devs, mirrors, fractions other than today's) are valid table content; `opal_setup()` rejects them on this engine with a message naming the stage (#{{W6}}).

## Acceptance

* For every bundled model the default tables reproduce the structure the adapter needs (#{{W5}}).
* `version_map` can express time-invariant, mirror, block, season and partition patterns as rows (tested as table content even where the engine cannot run them yet), so stage 5 adds no columns.

## Dependencies

#{{W2}}

## Design note

§5.5 and §7 (varying quantities): versions plus a map from the first commit, no bespoke time-varying arrays; selectivity keeps a length and an age component. §7 (time): fractions, not start-of-step assumptions, in the schema.
