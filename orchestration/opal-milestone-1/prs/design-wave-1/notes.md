# design-wave-1: notes

* Fork branch `design-wave-1` (N-DucharmeBarth/opal), head `139283f`, base
  upstream `dev` 323ad5f. One commit, `dev/DESIGN.md` only (+28/-3).
* No NEWS entry: #250 and #253 (DESIGN.md-only PRs) did not touch `NEWS.md`.

## Changes by section

* Status line: revised 2026-12-11, "plus the stage 1a work merged to `dev` since".
* §8.1: no progress notation existed; one short "Progress (2026-12-11)"
  paragraph under the stage table (started; #254, #257, #258 merged;
  remaining #239-#248).
* §9: changed the fishery-term units row (ages and rates in years; lengths,
  weights, numbers in model units from `length_units`, `mass_units`,
  `count_units`, defaults cm/kg/thousands = tonnes; named observation units
  converted by setup with a message). Added three rows: catch units required
  (#255); overlapping times within a year an error (#238); classed
  conditions `opal_<id>` + `opal_condition` (#238).
* §11: Framework: default spawning fraction; new "Time" group (season across
  the year end, #239); new "Data" group (generalised size compositions,
  #241/#243); Sequencing and contract: fishery-term selectivity form.

## Checks

* Unit list (t, kg, lb, n, 1000s, cm, mm, in), catch units required,
  overlap error (annual/monthly/seasonal, per fleet, index or composition key
  and year) and the `opal_<id>` + `opal_condition` classes verified in
  `R/opal-units.R`, `R/opal-data.R`, `R/conditions.R`; defaults and the
  settings in CONFIG-SPEC §5.2, §5.12; f = 1 and the open question in §10.
* Caveat: `length_units`, `mass_units`, `count_units` and the setup
  conversion are specified (CONFIG-SPEC §5.2, §5.12) but not yet in code
  (#239, #243); the §9 row states them as the decision, as the brief says.
* No heading changed, so DESIGN.md anchors and contents links still resolve;
  section references (5.7, 5.12, 8.2, 10) exist. `dev/check-site-links.py`
  checks a rendered pkgdown site, not `dev/`; not applicable.
