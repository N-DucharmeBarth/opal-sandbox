Part of milestone "Configuration contract and stage 1a" (dev/DESIGN.md §2 principle 1, §5.7, §8.1 stage 1a).

## Goal

The configuration verbs, with their final signatures, as wrappers that only write configuration-table rows.

## Scope

* `timing()`, `recruitment()`, `vary(quantity, ..., by)` with `blocks()`, `seasons()`, `devs()`, `mirror()`, `partitions()`, `process_error()`, `initial_state()`, `partition()`, `move()`, `spawning()`, `weights()`, `priors()`, as specified (#{{W0}}).
* `form(cfg, quantity, target = NULL, form, basis = NULL)` (added 2026-12-12 by the project lead; not in the merged spec, so this PR adds it to CONFIG-SPEC §6.2 and its messages to §9.3): sets the form of a quantity's version (e.g. logistic selectivity for one fleet, Richards growth) by rewriting the `versions` row and replacing that version's `parameters` rows with the new form's defaults (#246's rules where they exist); an unknown form for the quantity is an error naming the allowed forms (§7.2); with a mirrored or varied target, applies to every version of the target (say so in a message).
* Each verb takes and returns the configuration object (pipeable), holds no state, and writes only the rows the specification lists.
* Options today's engine cannot run are accepted as rows and rejected by `opal_setup()` with a message naming the stage (#{{W6}}).

## Acceptance (§8.1 key test)

* For each verb, a test shows the verb and the equivalent direct table edit give identical configurations.
* Each verb's documentation shows the rows it writes (principle 1) and has an example.

## Dependencies

#{{W3}}, #{{W4}} (setup messages: #{{W6}})

## Design note

Invariant 10 (wrappers only write tables; nothing reachable only through a wrapper); principle 3 (defaults, fishery-term names). Verb names are open question §11 ("are `timing()`, `recruitment()` and `vary()` clear?"): raise naming concerns in the PR, do not block on them.
