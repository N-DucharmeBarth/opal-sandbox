Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §5.6 observations, §8.1 key test; invariants 4, 6).

## Goal

Likelihoods, priors and penalties on the new engine, indexed by observation event, and the golden tests under the legacy preset.

## Scope

* Index likelihood (lognormal; creep, extra SD, hyperstability; centring under the legacy setting, #{{B2}}).
* Length and weight compositions: multinomial, Dirichlet, Dirichlet-multinomial (linear), with 0.2.0's rebinning, tail pooling and sample sizes; evaluated per event or batched as #{{S0}} specifies.
* Priors (table units converted to the estimation scale), recruitment-deviation penalty and bias adjustment, the harvest-rate penalty.
* The report's likelihood components, per observation record and summed by component and fleet (`opal_data_weights()` reads them).

## Acceptance

* Golden Opakapaka test and every bundled model under the legacy preset: objective, gradient and fitted estimates identical to 0.2.0 (invariant 4).
* Objective equals the sum of the reported weighted likelihood, prior and penalty terms within tolerance for every bundled model (invariant 6).
* Each likelihood form tested on a configuration that switches only that form (verbs and direct edits give the same objective).

## Dependencies

#{{E3}}.

## Design note

Invariants 4 and 6; §7 (likelihood keyed by observation event, so partitions and new data tables add records, not code paths). Saturating Dirichlet-multinomial and analytic q are later (composition options after April; stage 8).
