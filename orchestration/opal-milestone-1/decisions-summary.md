# Milestone 1 decisions: consolidated summary (2026-12-10)

Status: D1-D4 decided; the prototype-driven changes (marked *) confirmed by
the user 2026-12-10, including the interpolation switch and piecewise-constant F.

## D1 Population state
* N[age, p]: one flat partition axis over the rows of a partition table
  (sex, area, morph, natal origin); length one in current models.
* No time dimension in the state; history rebuilt after the fit on request.
* Transitions on index sets built in R; movement per group as an atomic
  product, scalar sums for age-varying movement.*
* Evidence: identical tapes and run time for flat, separate and age-only
  layouts; time out of the state builds faster, runs the same.

## D2 v7 contract reservations
* Partitions only (sex, any number of areas, morph, natal origin). Data
  tables (CAAL, covariates, tagging, genetics) added later, each a contract
  bump with rebuild of saved fits.

## D3 Calendar and timing
1. Events at exact fractions of dt; data at month (or season) midpoints;
   annual data at mid-year; the timing table holds the fractions used.
   Setting: biology on a monthly grid (month midpoints plus step start and
   end), interpolated, events exact, applied by setup (with a message) when
   exact versions would exceed 12·dt + 2 (14 annual, 5 quarterly); grid
   spacing and switch user-settable.*
2. year_start_month (default 1); model year named by the year it ends in.
3. Season-only data: equal seasons from January by default, with message.
4. Coarser data: equal split across steps, with message, editable.
5. Finer data: one catch pulse per fishery and step at the catch-weighted
   month; monthly pulses optional, documented as a different within-step
   model, not a closer approximation of continuous F.* Under continuous F: piecewise-constant F (Baranov per month or interval) as the option.
6. Compositions: sel x N at the observation time, lengths then; catch-
   weighted by default where a composition covers several pulses or
   continuous F; either per fishery. Lengths at the observation time by
   default; option: each pulse's catch converted at its own time.
7. Ties: pulses at one fraction simultaneous; settlement, then records,
   then catch, then end-of-step transitions.

## D4 Continuous F
* Prototype on the new engine by April; full support at stage 10.
* Planned default catch method becomes continuous F (Baranov, 3 Newton
  steps, atomic Jacobian products, smooth cap plus catch penalty for
  infeasible catch); harvest rate (legacy preset) and Pope stay settings;
  estimated F a separate model later.*

## Outputs and uncertainty
* ADREPORT: opal 0.2.0's four series by default; per-partition recruitment
  and numbers opt-in (a configuration entry).*
* Full history and its uncertainty from draws in plain R (~0.4 s per draw).

## Milestone deliverable
* IO yellowfin vignette built with the new interface: data-driven defaults
  (W10), long tables (W11), and configured to reproduce the stored C2 fit.

## Engine guidance for stage 1b (*)
* Atomic age-length-key products by default, batched per version and sex.
