Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §7 "cubic-spline selectivity", §8.2; reservation R6).

## Goal

Cubic-spline selectivity with any number of knots, forms `"cubic_spline"` and `"cubic_spline_monotone"`, on the length and age components.

## Context

* Reservation R6 (milestone 1): form options are fixed `parameters` rows of the version (knot positions, gradients at the ends, zero below/above, constant above); values at the knots are the parameters. #243's registry and CONFIG-SPEC §9.5 hold the forms with stage 5; DESIGN §8.2/§8.3 place them after April.
* §8.2 lists cubic-spline selectivity after April (blue shark, IOTC yellowfin). It is planned here because it is the only form that exercises slot counts set by option rows (#{{E1}}); without it that path is untested until stage 5.

## Scope

* `"cubic_spline"`: SS3 pattern 27 as the reference (a cubic spline of log selectivity through the knots, with set end gradients, scaled to a maximum of 1). `"cubic_spline_monotone"`: a monotone cubic Hermite (Fritsch-Carlson) interpolant of the same knots, non-decreasing.
* Registry entries moved to stage 1b; `form()` writes knots from the data (e.g. quantiles of the composition bins) by default.
* Docs updated in this PR: CONFIG-SPEC §9.5 (`stage_selectivity_form` no longer names stage 5 for splines) and a proposed DESIGN §8.2/§8.3 change for the project lead.
* Setup checks: knots increasing, inside the grid, at least three.

## Acceptance

* `"cubic_spline"` matches an SS3 pattern 27 selectivity vector stored under `tests/` to 1e-8; `"cubic_spline_monotone"` is non-decreasing on a fine grid for random knot values.
* A model with spline selectivity fits on the new engine; versions with different knot counts in one model.
* Documented with an example (principle 3).

## Dependencies

#{{E1}}, #{{E4}}; #{{E5}} for the fit-level acceptance.

## Design note

§7 (named forms, no integer codes); principle 2 (spline evaluation precomputed where it does not depend on parameters).
