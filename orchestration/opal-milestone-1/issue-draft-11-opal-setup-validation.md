Part of milestone "Configuration contract and stage 1a" (dev/DESIGN.md §5.7, §2 principle 3, §8.1 stage 1a).

## Goal

`opal_setup(cfg)`: validate a configuration in plain R and report problems in the user's terms, then build today's engine inputs through the adapter (#{{W5}}).

## Scope

* Cross-table validation: references between tables (fleets, versions, parameters, partition groups), calendar coverage, catch method and option support on this engine, reserved tables and columns (#{{D2}}) used before their stage.
* Every message from the specification's catalogue (#{{W0}}), naming tables, rows and fishery or index labels, never array indices.
* Hook `opal_obj()` (or a documented entry point) to accept the setup output.

## Acceptance

* Every documented setup message is triggered by a test (§8.1 key test).
* `opal_setup()` on every bundled legacy configuration gives the same `opal_obj()` objective as 0.2.0.

## Dependencies

#{{W5}}

## Design note

Principle 3 (setup message for every misuse); invariant 2 (choices resolved in R before taping); invariant 9 (string options resolved once, here).
