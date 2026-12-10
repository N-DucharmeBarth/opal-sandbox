Decision for milestone "Configuration contract and stage 1a" (dev/DESIGN.md §11, "Framework").

## Questions

1. **Default event resolution**: are within-step event times held as quarters, months, or set per model?
2. **Annual catch with several catch months**: split equally across them by default, or must the user state the split?
3. **Season-only data**: §5.7 says they "take a stated season-to-month table". Is there a default (e.g. seasons of equal length starting in January), or is the table always required?

## Context

* Invariant 8 (§6) and §9: data are observations in calendar time; model indices belong in the configuration. The same data object must work for any dt (§5.7).
* §5.2: events sit at fractions f in [0, 1) of a step; §7 (time): nothing assumes start-of-step catch, biology or observation.
* `opal_data()` ({{W1}}) and the calendar and `timing` tables ({{W2}}, {{W4}}) are written against these answers; the 1a specification ({{W0}}) records them.

## Options and suggestions

The design document makes no proposal here. Orchestrator suggestions, for the project lead to accept or change:

1. Data carry months (1-12) or NA; event fractions are derived per model from dt and the month (mid-month by default), so the resolution is months in the data and continuous fractions in the configuration. Alternative: quarters only (simpler, loses monthly spawning and settlement timing that blue shark needs, §3).
2. Equal split by default, with a setup message saying so (principle 3: a sensible default plus a message), editable in the `timing` table.
3. A default season-to-month table of equal seasons from January, with a setup message whenever it is used.

## Acceptance

* Answers recorded in `dev/DESIGN.md` §9 by a docs PR into `dev`; this issue closes with it.

## Design note

Fits §7 (time) as long as the answer keeps fractions general; a quarters-only resolution would hard-code a sub-annual grid into the data contract.
