Part of milestone "Configuration contract and stage 1a" (dev/DESIGN.md §5.7, §9, §8.1 stage 1a).

## Goal

The `parameters` and `likelihood` configuration tables, with defaults, covering what today's parameter list, map, bounds, priors, phases and lambdas express.

## Scope

* `parameters`: one row per parameter (init, lower, upper, estimate, phase, prior, prior lambda), replacing the separate parameter list, map, bounds and prior inputs at the configuration level (today: `R/parameters.R`, `R/priors.R`, `R/opal-phases.R`).
* `likelihood`: one row per data component × target (lambda, sample-size multiplier), replacing `R/lambdas.R` inputs at the configuration level (§9: weights in the likelihood table, prior lambdas in the parameters table).
* Defaults from the data and the specification (#{{W0}}).

## Acceptance

* For every bundled model, the tables hold every value needed to rebuild its parameter list, map, bounds, priors, phases and lambdas (checked by the adapter in #{{W5}}).
* Docs: tables documented with the verbs that write them (`priors()`, `weights()`, #{{W7}}).

## Dependencies

#{{W2}}

## Design note

§9 decision on weights and lambdas. Keep a row per parameter element addressable by partition group (#{{D1}}) so sex- and area-specific parameters need no layout change (§7 interfaces).
