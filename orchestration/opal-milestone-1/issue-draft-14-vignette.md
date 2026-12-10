Part of milestone "Configuration contract and stage 1a" (dev/DESIGN.md §2 principles 1 and 3, §8.1 stage 1a). Closes the milestone.

## Goal

A vignette that builds the IO yellowfin model entirely with the new interface: data preparation, model setup and configuration through `opal_data()`, `opal_config()`, the verbs and direct table edits, then `opal_setup()` and a fit.

## Scope

* **Part 1, from defaults:** `opal_data()` on the long tables (#{{W11}}); `opal_config()` with data-driven defaults and biological inputs (#{{W10}}); a few verbs; inspection of the tables; setup messages shown; fit and basic diagnostics. This is a new user's path.
* **Part 2, matching the existing model:** the same data configured with verbs and table edits to reproduce fit C2 (the model behind `io_yft_data`); objective identical to the stored fit at its estimates, and the refit agrees.
* Each wrapper shown next to the rows it writes (principle 1).
* States plainly what stage 1a does not yet run (other catch methods, event fractions other than today's, blocks, partitions) and which stage adds it (invariant 12).
* The existing `io-yft-ss3-comparison` vignette is kept or cross-linked; the Opakapaka quickstart stays on the legacy preset with a pointer to this vignette.
* pkgdown: reference index sections for the new functions; links checked (`dev/check-site-links.py`).

## Acceptance

* Renders in CI.
* Part 2's objective is identical to the stored C2 fit at its estimates (the milestone's evidence that the interface expresses today's engine).
* Part 1 converges without hand-tuning.

## Dependencies

#{{W5}}, #{{W6}}, #{{W7}}, #{{W10}}, #{{W11}}

## Design note

Invariant 12 (documentation is factual). Docs PR: the reviewer checks every function and claim against the code at the head.
