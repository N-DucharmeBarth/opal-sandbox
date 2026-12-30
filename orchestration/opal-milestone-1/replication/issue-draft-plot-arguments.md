# Plots of real models: choose which composition panels to draw, and free the CPUE scales

Found in the #320 final run, opal `dev` 59bd47ab.

## What happens

* `plot_composition(fit, fishery = )` draws one panel per sample with no way to choose years or to combine samples: 57 panels for one EPO bigeye fleet, up to 169 for a quarterly IO yellowfin fleet. At that number the panels cannot be read.
* `plot_cpue()` uses one y scale for all panels. In the north Pacific swordfish model one index (S7, catchability about 25 times the others) squashes the rest to a flat line.

## Proposed

* `plot_composition()`: a `years` argument, and an option to sum the samples of a fishery over time (observed and predicted), which is the usual first look.
* `plot_cpue()`: a `scales` argument passed to the facets.

## Acceptance

Both shown on a bundled model in the help.
