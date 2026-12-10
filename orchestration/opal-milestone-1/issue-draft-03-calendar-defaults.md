Decision for milestone "Configuration contract and stage 1a" (dev/DESIGN.md §11, "Framework").

## Decision (project lead, 2026-12-10)

Event times are fractions of dt; data set the default fractions, and the `timing` table holds the fractions used (any can be overridden).

1. **Resolution.** A data row with month m sits at t = year + (m - 0.5)/12 (the month's midpoint); a season row at the midpoint of its months; an annual (NA) row at mid-year. The event's fraction is f = (t - t_s)/dt within the step containing t. Fractions are exact, with no grid; a grid can be added later as a setting if benchmarks show a material cost (one biology version per distinct fraction, §5.6).
2. **Model year.** Calendar setting `year_start_month` (default 1); a model year is named by the calendar year in which it ends (as `mfcl_to_opal()` does).
3. **Season-only data.** Without a season-to-month table, seasons default to equal lengths from January, with a setup message.
4. **Data coarser than dt** (annual catch in a quarterly model): split equally across the year's steps, with a setup message; editable per fishery and step in `timing`.
5. **Data finer than dt** (monthly catch in an annual model): one catch pulse per fishery and step by default, at that step's catch-weighted month; one pulse per month with catch is an option per fishery. Setup warns when one pulse summarises widely spread catch badly (rule set in the 1a specification).
6. **Observations** (indices, survey compositions) are point events at their own time. **Fishery compositions are evaluated at their own observation time**, which need not be a catch pulse's time: the age composition comes from the catch of the pulses the observation covers, and the length distribution from biology at the observation's time (blue shark's "catch-weighted compositions with observation-time lengths", §3). Period-averaged observations are a later option.
7. **Ties at one fraction.** Catch pulses at the same fraction are simultaneous (harvest rates from the same numbers, as today, so fishery order does not matter). Order at one instant: settlement, then records (spawning, observations), then catch, then end-of-step transitions. Records therefore see numbers before that instant's catch, which reproduces today's opal when everything is at f = 0.

This refines §5.6 ("fishery compositions come from the catch removed in the pulses they cover") to add observation-time lengths. The question and options below are kept for the record.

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
