Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §5.7 outputs, §8.1 stage 3, §7 return shapes; decision #{{B3}}).

## Goal

The long-format outputs `get_ssb()`, `get_numbers()`, `get_catch()`, `get_f()`, `get_recruitment()`, `get_selectivity()` on new-engine objects, and the plotting functions rebuilt on them.

## Scope

* Each returns a long `data.frame` in calendar terms with the columns #{{S0}} specifies (including sex and area columns, length one in 1b) and the aggregation rule of its kind (DESIGN §5.7: flows summed, stocks at a stated time, spawning output at spawning events, rates as annual equivalents, age curves grouped to ages in years).
* History rebuilt after the fit in plain R from the engine at the given parameters (no history on the tape; App. A), and from MCMC draws when given.
* The plotting functions (`R/plots.R` and the fit-review plots) rebuilt on these outputs; appearance kept where practical, differences listed in the PR.

## Acceptance

* On each bundled model, each `get_*()` equals the corresponding 0.2.0 report quantity (reference harness #{{N1}}) after the documented aggregation.
* An annual summary of a quarterly model equals the annual model's for flows and stocks (stage 3's key test, where 1b can express it: the `dt = 1/4` model of #{{E3}}).
* Every exported plot runs on new-engine objects; examples and vignettes render.

## Dependencies

#{{E5}}, #{{S0}}.

## Design note

§7 (return shapes are a public interface; partitions fit without a breaking change); principle 3 (fishery-term outputs). Stage 3 keeps `summary()`, `plot_mappings()` and later output kinds.
