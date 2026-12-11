Part of milestone "Configuration contract and stage 1a" (dev/DESIGN.md §2 principle 3, §5.7, §8.1 stage 1a).

## Goal

`opal_config()` creates a runnable model for a new stock: default configuration and initial parameter values worked out from the data plus a small set of biological inputs, with no bundled parameter list. Today `get_parameters()` only loads the packaged list of a bundled model (`R/parameters.R`).

## Scope

* **Biological inputs supplied by the user, in fishery terms** (cannot be inferred reliably from the data): growth (reference lengths at reference ages, or Linf and k), its variability, natural mortality, maturity, length-weight, steepness. A documented argument or helper (e.g. `biology(...)`), writing rows of the parameters table; setup message naming any missing input.
* **Values derived from the data**, each by a documented rule:
  * R0 (log scale) from the magnitude of the catch;
  * selectivity starts per fleet from its composition data (e.g. the mode and spread of the length distribution);
  * catchability floating (analytic) by default, or started from the index scale;
  * recruitment SD, deviation bounds and phases (`R/opal-phases.R`) from defaults;
  * likelihood weights and sample-size multipliers (likelihood table) from defaults.
* A setup message (principle 3) for every default applied, listing what was derived and from what.
* Every default writes table rows (invariant 10): replacing a default is an ordinary table edit or verb.

## Acceptance

* For each bundled model (`opal_baseline`, `opakapaka`, `wcpo_bet`, `io_yft`), `opal_config()` from its observations and biological inputs alone gives a finite objective and gradient, and the fit converges (multistart where the bundled workflow uses it) without hand-tuning; results reported against the bundled fits.
* Each rule documented with an example; each default's setup message triggered by a test.

## Dependencies

#{{W3}}, #{{W4}} (setup messages: #{{W6}}); observations as long tables: #{{W1}}, #{{W11}}.

## Design note

Principle 3 (sensible defaults worked out from the data; names in fishery terms; messages). Principle 1: defaults are table rows, not hidden state. Must not assume one sex, area or season (§7): rules are per fleet and per partition group.
