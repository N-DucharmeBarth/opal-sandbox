Part of milestone "Configuration contract and stage 1a" (dev/DESIGN.md §2 principle 1, §5.7, §8.1 stage 1a).

## Goal

The configuration verbs, with their final signatures, as wrappers that only write configuration-table rows.

## Scope

* `timing()`, `recruitment()`, `vary(quantity, ..., by)` with `blocks()`, `seasons()`, `devs()`, `mirror()`, `partitions()`, `process_error()`, `initial_state()`, `partition()`, `move()`, `spawning()`, `weights()`, `priors()`, as specified (#{{W0}}).
* Each verb takes and returns the configuration object (pipeable), holds no state, and writes only the rows the specification lists.
* Options today's engine cannot run are accepted as rows and rejected by `opal_setup()` with a message naming the stage (#{{W6}}).

## Acceptance (§8.1 key test)

* For each verb, a test shows the verb and the equivalent direct table edit give identical configurations.
* Each verb's documentation shows the rows it writes (principle 1) and has an example.

## Dependencies

#{{W3}}, #{{W4}} (setup messages: #{{W6}})

## Design note

Invariant 10 (wrappers only write tables; nothing reachable only through a wrapper); principle 3 (defaults, fishery-term names). Verb names are open question §11 ("are `timing()`, `recruitment()` and `vary()` clear?"): raise naming concerns in the PR, do not block on them.
