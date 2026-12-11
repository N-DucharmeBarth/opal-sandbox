# D3: calendar and within-step timing, fleshed out

User input (2026-12-10): within-step events are fractions of dt; an
observation sits at the midpoint; a season-to-month table is used.

## The rule (agreed in principle)

* The calendar maps step s to a calendar interval [t_s, t_s + dt), with t in
  years (decimal) from the model's year start.
* A data row with a month m has calendar time t = year + (m - 0.5) / 12
  (the month's midpoint). A row with a season uses the midpoint of the
  season's months (from the season-to-month table). A row with NA (annual)
  uses the midpoint of the year.
* The event's step is the one containing t, and its fraction is
  f = (t - t_s) / dt, in [0, 1).
* The data only set the **default** fraction. The `timing` table holds the
  fraction actually used, so any default can be overridden per fishery,
  index or process (and the legacy preset writes f = 0 for catch).

Worked examples:

| dt | Data | Step | f |
|---|---|---|---|
| 1 (annual) | month 7 | that year | (6.5/12) = 0.542 |
| 1 (annual) | NA (annual) | that year | 0.5 |
| 0.25 (quarterly) | month 2 | Q1 | (1.5/12)/0.25 = 0.5 |
| 0.25 (quarterly) | month 3 | Q1 | (2.5/12)/0.25 = 0.833 |
| 0.25 (quarterly) | season 2, seasons = Apr-Jun | Q2 | 0.5 |
| 1/12 (monthly) | any month | that month | 0.5 |

## Choices still open

1. **Model year start.** MULTIFAN-CL models can run October-September
   (south Pacific albacore, `month_1 = 10`). Proposal: a calendar setting
   `year_start_month` (default 1); months before it belong to the previous
   model year, as `mfcl_to_opal()` does today.
2. **Season-to-month table: required or defaulted?** Proposal: required
   whenever the data use seasons, no silent default; `opal_data()` error
   message shows the table to supply (and a helper that writes equal
   seasons from a start month).
3. **Data coarser than dt** (annual catch in a quarterly model). Options:
   (a) equal split across the steps by default, with a setup message;
   (b) the user must give the split (a `catch_split` row per fishery and
   step in the `timing` table); (c) equal split only when the catch months
   are stated, error otherwise. Proposal: (a), editable in the table.
4. **Data finer than dt** (monthly catch in an annual model). Options:
   (a) one event per data row, each at its own fraction (Pope: several
   pulses per step); (b) aggregate to one event per fishery and step, at
   the catch-weighted mean fraction. Proposal: (a) for indices and
   compositions (each observation keeps its time), (b) for catch by
   default, with (a) available through the `timing` table.
5. **Observations over a period** (a composition sampled through a
   quarter). Proposal: an observation is a point event at the midpoint;
   period-averaged observations are a later option, not in v7.
6. **Events at the same fraction.** Order rule needed for ties.
   Proposal: fixed order settlement, catch, observation, spawning,
   end-of-step transitions (as §5.2 lists them), so an index at the same
   fraction as a catch pulse sees the post-catch numbers; overridable by
   nudging the fraction in `timing`.
7. **Fraction precision.** Fractions are exact rationals from months and
   dt; no rounding to a grid. (This answers §11's "default event
   resolution": fractions of dt, with month midpoints as defaults.)

## User answers (2026-12-10)

* Choice 2 (season-to-month table): **default + message** (equal seasons
  from January when no table is given; setup says so).
* Choice 3 (data coarser than dt): **equal split, editable** in `timing`.
* Choice 4 (data finer than dt): leaning **mixed**; to discuss further:
  an annual model where some fisheries report monthly catch should let each
  fishery take its catch at the right time in the event loop.
* Choices 1, 5, 6, 7: user wants each explained before agreeing.
* New sub-question found: catch pulses of several fisheries at the same
  fraction: simultaneous (today's opal: harvest rates from the same N,
  summed, `R/dynamics.R:255-290`) or sequential?
