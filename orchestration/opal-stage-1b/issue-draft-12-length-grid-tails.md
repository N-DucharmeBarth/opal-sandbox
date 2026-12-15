Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §11 Data, "Should the model length grid get a plus group?"; CONFIG-SPEC §10 Q6).

## Goal

A setting for how the length distribution at age treats fish beyond the model length grid.

## Context

0.2.0 truncates each age's length distribution to the grid and renormalises it (`get_pla()`), so fish beyond the grid are spread over it. SS3 puts them in the end bins. Stage 1a keeps 0.2.0's rule and warns when the grid ends below the largest fish (`setup_bins_grid_short`).

## Proposal (project lead to confirm on this issue)

* Setting (name proposed `length_grid_tails`): `"renormalise"` (0.2.0) or `"accumulate"` (tails into the first and last bins, as SS3).
* Legacy preset `"renormalise"` (invariant 4). Default preset `"accumulate"`, since the default preset is not yet released; if the project lead prefers, both presets stay on `"renormalise"` until the contract bump (stage 4).

## Acceptance

* Legacy unchanged (golden test); `"accumulate"` matches an SS3 length-at-age matrix stored under `tests/` (from a converted sandbox case study) to 1e-8.
* Vignette and article caches that show default-preset fits regenerated.
* Setting documented with its default, message and example (principle 3); `setup_bins_grid_short` reworded for each value.

## Dependencies

#{{E4}}.

## Design note

Invariants 4, 5 (a numerical change only under the default preset, before release); principle 3.
