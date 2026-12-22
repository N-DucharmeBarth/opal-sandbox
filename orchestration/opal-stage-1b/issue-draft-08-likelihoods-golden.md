Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §5.6 observations, §8.1 key test; invariants 4, 6).

## Goal

Likelihoods, priors and penalties on the new engine, indexed by observation event, and the golden tests under the legacy preset.

## Scope

* Index likelihood (lognormal; creep, extra SD, hyperstability; centred under `catchability_unit = "centred"`, #{{B2}}).
* Length and weight compositions: multinomial, Dirichlet, Dirichlet-multinomial (linear), with 0.2.0's rebinning, tail pooling and sample sizes; evaluated after the walk, batched per fleet and composition scheme (sandbox prototype P1: per-event evaluation costs 1.5-1.7 times the gradient time), each term keyed to its observation record.
* Priors (table units converted to the estimation scale), recruitment-deviation penalty and bias adjustment, the initial-recruitment term, the harvest-rate penalty.
* The report's likelihood components, per observation record and summed by component and fleet (the seven terms `opal_data_weights()` reads).
* A bare optimiser fit (`nlminb` on the internal tape builder of #{{E3}}) for the golden comparison.

## Acceptance

* Golden Opakapaka test under the legacy preset: objective, gradient and fitted estimates identical to 0.2.0 (invariant 4). Other bundled models: identical, except CONFIG-SPEC §8.5's recompute exceptions (`opal_baseline` compositions about 1e-6 relative; `io_yft` integer counts read only by the Dirichlet-multinomial), with the tolerance stated.
* Objective equals the sum of the reported weighted likelihood, prior and penalty terms within tolerance for every bundled model (invariant 6).
* Each likelihood form tested on a configuration that switches only that form (verbs and direct edits give the same objective).

## Dependencies

#{{E3}}. May be stacked on #{{E3}}'s branch.

## Design note

Invariants 4 and 6; §7 (likelihood keyed by observation event, so partitions and new data tables add records, not code paths). Saturating Dirichlet-multinomial and analytic q are later (composition options after April; stage 8).
