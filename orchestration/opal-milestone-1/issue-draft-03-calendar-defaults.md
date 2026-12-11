Decision for milestone "Configuration contract and stage 1a" (dev/DESIGN.md §11, "Framework").

## Decision (project lead, 2026-12-10)

Event times are fractions of dt; data set the default fractions, and the `timing` table holds the fractions used (any can be overridden).

1. **Resolution.** A data row with month m sits at t = year + (m - 0.5)/12 (the month's midpoint); a season row at the midpoint of its months; an annual (NA) row at mid-year. The event's fraction is f = (t - t_s)/dt within the step containing t. Fractions are exact by default. One biology version (length-at-age and its SD, age-length key, weight, length selectivity at age) is computed per distinct fraction (§5.6). When the exact versions would outnumber the points of a monthly grid within a step (the month midpoints plus the step's start and end: 12·dt + 2, i.e. 14 for an annual model, 5 for a quarterly one), setup switches to biology computed on the grid and interpolated linearly between grid points, with a message; month-dated events then fall on grid points and need no interpolation; the events themselves stay at their exact fractions. The grid spacing and the switch can be set by the user (always exact, always interpolated). Snapping events to the grid is not offered (prototype, 1/24-year grid: snapping moved mortality timing, SSB ~1% off; interpolation SSB ~3e-5 off; a monthly grid's interpolation error is expected to be a few times larger, still small).
2. **Model year.** Calendar setting `year_start_month` (default 1); a model year is named by the calendar year in which it ends (as `mfcl_to_opal()` does).
3. **Season-only data.** Without a season-to-month table, seasons default to equal lengths from January, with a setup message.
4. **Data coarser than dt** (annual catch in a quarterly model): split equally across the year's steps, with a setup message; editable per fishery and step in `timing`.
5. **Data finer than dt** (monthly catch in an annual model): one catch pulse per fishery and step by default, at that step's catch-weighted month; one pulse per month with catch is an option per fishery, documented as a different within-step model (catch taken at the reported monthly rate), not a closer approximation of continuous F. Under continuous F, the corresponding option is piecewise-constant F: Baranov within each catch interval (e.g. each month), each fishery's F constant over its own catch period, solved jointly per step; cost grows with the number of intervals. Setup warns when one pulse or one interval summarises widely spread catch badly (rule set in the 1a specification).
6. **Observations** (indices, survey compositions) are point events at their own time; period-averaged observations are a later option. **A fishery composition's expectation** is selectivity at age times numbers at age at the observation's own time (its fraction in the step, after mortality up to it), converted to length or weight with growth at that time. The rate of a single pulse cancels from the proportions, so for one pulse observed at its own time this equals the composition of the catch. **Where a composition covers several catch pulses, or the catch method is continuous F, the default is catch-weighted**: the composition of the fish removed, summed over the pulses it covers (integrated over the step under Baranov), with lengths at the observation time. This reproduces SS3 for blue shark (continuous catch through the year, mid-year lengths). Either form can be chosen per fishery in the configuration. Lengths: by default one age-length key at the observation time (as SS3 uses mid-season size); option per fishery: each pulse's or interval's catch converted with the key at its own time, then summed.
7. **Ties at one fraction.** Catch pulses at the same fraction are simultaneous (harvest rates from the same numbers, as today, so fishery order does not matter). Order at one instant: settlement, then records (spawning, observations), then catch, then end-of-step transitions. Records therefore see numbers before that instant's catch, which reproduces today's opal when everything is at f = 0.

This refines §5.6 ("fishery compositions come from the catch removed in the pulses they cover"): snapshot at the observation time by default, catch-weighted where a composition covers several pulses or continuous F, lengths at the observation time in both. §3's blue shark entry is reworded to "fishery compositions predicted at mid-year (observation-time lengths); SS3 predicts them from the year's continuous catch, which opal's catch-weighted form reproduces". The question and options below are kept for the record.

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
