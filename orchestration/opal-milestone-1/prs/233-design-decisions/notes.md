# Notes: 233-design-decisions

Base: `upstream/dev` 34e7515c02d7b4f19034bcae9332eb071e7daa1f.
Head: fork `233-design-decisions`, 5fa0fb7ee66ded176df50fc0d03dd58e8beed691 (review fixes and the lead's final edits on top of 1fc4e4b).
Only `dev/DESIGN.md` changed (82 insertions, 36 deletions). No headings
added or renamed, so the contents anchors are unchanged.
`dev/check-site-links.py` needs a site root argument and DESIGN.md is not on
the site, so it was not run.

## Changes by section

* Status line: revised 2026-12-10.
* §3 blue shark row: compositions reworded as in the brief.
* §5.1: N[age, p], flat partition axis, length one now; no time dimension,
  history on request (prototype evidence cited briefly).
* §5.2: exact fractions, month midpoints, timing table holds fractions used,
  `year_start_month`, ties and event order.
* §5.3: movement as an atomic product per group, scalar sums for age-varying.
* §5.6 catch: method list reordered, `continuous` first as planned default
  (3 Newton steps, smooth cap plus catch penalty, piecewise-constant F);
  Pope default one pulse per fishery and step at the catch-weighted month,
  monthly pulses a different model; `harvest_rate` for legacy; estimated F
  a separate model. Observations bullets replaced by snapshot /
  catch-weighted rules.
* §5.7: ADREPORT configuration entry and default; history from draws.
* §5.8: two guideline bullets (atomic age-length-key and Newton-Jacobian
  products; monthly-grid interpolation switch, 12·dt + 2).
* §7: partition axis stated as decided.
* §8.1 stage 1b: "(proposed; section 11)" dropped.
* §8.2: conditional age-at-length added later with a contract bump.
* §8.3: December row reworded (contract agreed); stage 10 row reworded;
  the "Baranov" paragraph replaced by the prototype-in-April statement.
* §9: catch-method row replaced; new rows for D1, D2, D3 (four rows
  condensing the seven points), D4, ADREPORT, atomic products.
* §11: removed event resolution, annual-catch split, partition axis, v7
  reservations, Baranov meaning. Kept conditional age-at-length. Added a
  "Catch" group with the MCMC parametrisation question.

## Not fully reconciled

* The §9 D3 condensation is four rows; the brief says "its seven points
  condensed", the grouping is mine.
* §8.3 "Proposed sequencing" is still headed "not yet agreed" although its
  December row is now agreed; left for the lead.
* §10 still says conditional age-at-length is "proposed for later in 2027";
  not in the brief, left unchanged.
* The Newton-Jacobian figures (about 3.5× gradient, 6× tape) are derived
  from the tuna k = 3 numbers in the timing prototype report (449 ms and
  43M ops scalar versus 130 ms and 6.8M atomic).

## Review fixes (one commit, 3e78605206e1be770db2b7ebc786952d32fc7474)

Should-fix 1-4 (stage 10 and stage 6 key tests, continuous-F prototype in the
March to early April row, §8.3 heading), nits 1-5, design question 2 (§5.6
Biology: versions per fraction up to the switch, then per grid point) and
design question 3 (§7 data types are extendable; v7 reserves partitions only).
The earlier "not fully reconciled" items on the §8.3 heading, §10 and the
Newton-Jacobian wording are resolved. Design question 1 (default catch method
before stage 10) is not addressed; awaiting the lead's sentence for §8.3.

## Final edits (project lead's decisions, 5fa0fb7ee66ded176df50fc0d03dd58e8beed691)

* §8.1 stage 6 key test: "biology at each pulse's time".
* §8.3: default catch method follows the engine (harvest rate in 1a, Pope
  from stage 6, continuous F from stage 10); setup message; blue shark sets
  the continuous-F prototype explicitly. Resolves design question 1.
* §5.2: fraction 1 allowed for spawning, settlement and movement only.
* §9: one row, fishery-term units in configuration tables from stage 1a.
