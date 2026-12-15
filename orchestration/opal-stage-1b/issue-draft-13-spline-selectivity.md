Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §7 "cubic-spline selectivity", §8.2; reservation R6).

## Goal

Cubic-spline selectivity with any number of knots, forms `"cubic_spline"` and `"cubic_spline_monotone"`, on the length and age components.

## Context

* Reservation R6 (milestone 1): form options are fixed `parameters` rows of the version (knot positions, gradients at the ends, zero below/above, constant above); values at the knots are the parameters. #243's registry holds the forms with stage 5.
* §8.2 lists cubic-spline selectivity after April (blue shark, IOTC yellowfin). It is planned here because it is the only form that exercises slot counts set by option rows (#{{E1}}); without it that path is untested until stage 5.

## Scope

* Engine function (SS3 pattern 27 as the reference: a cubic spline of log selectivity through the knots, with set end gradients, scaled to a maximum of 1), registry entries moved to stage 1b, `form()` writing knots from the data (e.g. quantiles of the composition bins) by default.
* Setup checks: knots increasing, inside the grid, at least three.

## Acceptance

* Matches SS3's pattern 27 selectivity for a set of knots and values (sandbox SS3 case or a stored vector) within tolerance.
* A converted SS3 model with spline selectivity fits with the form; versions with different knot counts in one model.
* Documented with an example (principle 3).

## Dependencies

#{{E1}}, #{{E4}}.

## Design note

§7 (named forms, no integer codes); principle 2 (spline evaluation precomputed where it does not depend on parameters).
