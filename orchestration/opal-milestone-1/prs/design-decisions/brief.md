# Brief: record the milestone 1 decisions in dev/DESIGN.md

Docs-only PR into opal `dev` from fork branch `233-design-decisions`;
closes #233, #234, #235, #236. The project lead owns DESIGN.md: keep its
style (short, factual, tables over prose, no confidential inputs, no
budgets, public repository), change only what the decisions require, and
list every change in `notes.md`.

Sources: `../../decisions-summary.md` (authoritative), the decision drafts
`../../issue-draft-01..04-*.md` ("Decision" sections; posted as #233-#236),
`../../d3-calendar-timing.md`, `../../decisions-overview.md` (history and
uncertainty; movement and atomic products; Baranov and MCMC), the
prototype reports `../../prototypes/*/report.md` (cite results briefly, as
"sandbox prototypes, December 2026", no sandbox paths in the opal text).

## Changes

* Status line: last revised date.
* §3 blue shark row: "catch-weighted compositions with observation-time
  lengths" reworded to: fishery compositions predicted at mid-year with
  observation-time lengths; SS3 predicts them from the year's continuous
  catch, which opal's catch-weighted form reproduces.
* §5.1 / §5.2: the state is N[age, p], one flat partition axis over the
  rows of a partition table (length one in current models); no time
  dimension in the state, history built on request. Event fractions:
  exact, month midpoints, timing table holds the fractions used;
  year_start_month; ties order (settlement, records, catch, end-of-step).
* §5.3/§5.8: movement per group as an atomic product (scalar sums for
  age-varying); atomic age-length-key and Newton-Jacobian products; the
  interpolated-biology switch (monthly grid at month midpoints plus step
  start and end; switch above 12·dt + 2 versions).
* §5.6 catch: continuous F becomes the planned default (fixed Newton steps,
  3; smooth cap on F plus catch penalty for infeasible catch); harvest rate
  for the legacy preset; Pope pulses a setting (one pulse per fishery and
  step at the catch-weighted month; monthly pulses a different within-step
  model, not an approximation of continuous F); piecewise-constant F
  (Baranov per catch interval) as the continuous-F option; estimated F /
  catch with error a separate model later. Observations: snapshot
  (selectivity x numbers at the observation time, lengths then) by default;
  catch-weighted by default where a composition covers several pulses or
  continuous F; per fishery; lengths at the observation time or at each
  pulse's time (option).
* §5.7: a configuration entry for ADREPORTed quantities (default opal
  0.2.0's four series; per-partition series opt-in); full history and its
  uncertainty from draws.
* §7: the partition axis is decided (no longer "proposed").
* §8.1 stage 1b: drop "(proposed; section 11)".
* §8.2: conditional age-at-length is not reserved in v7 (added later with
  a contract bump); D2 recorded.
* §8.3: December row done (contract agreed); a continuous-F prototype on
  the new engine in the April path, full support at stage 10; adjust the
  "If the work plan's Baranov..." paragraph accordingly.
* §9: new rows for D1, D2, D3 (its seven points condensed), D4 and the
  ADREPORT default, each with its reason; replace the existing catch-method
  row ("mid-step Pope pulses are the planned default") with the
  continuous-F default.
* §11: remove the settled questions (default event resolution; annual catch
  over several months; partition axis; v7 reservations; Baranov meaning).
  Keep "Does conditional age-at-length get a firm stage". Add one open
  question: the parametrisation of estimated F / catch with error for MCMC
  (sandbox test in progress).

Check internal links and section numbers; `dev/check-site-links.py` if the
site is affected (DESIGN.md is under dev/, not on the site, but verify).
No R needed. Do not touch `dev/CONFIG-SPEC.md` (another PR, #237).
