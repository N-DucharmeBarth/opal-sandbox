Part of milestone "Configuration contract and stage 1a" (dev/DESIGN.md §2 principles 1 and 3, §8.1 stage 1a). Closes the milestone.

## Goal

A vignette, "Configuring a model", that takes Opakapaka from `opal_data()` through `opal_config()`, verbs and direct table edits, `opal_setup()` and a fit, and shows the legacy preset.

## Scope

* Shows each wrapper next to the rows it writes (principle 1).
* States plainly what stage 1a does not yet run (other catch methods, blocks, partitions) and which stage adds it (invariant 12).
* pkgdown: reference index sections for the new functions; links checked (`dev/check-site-links.py`).
* README quickstart pointer to the new path, keeping the current path documented while the adapter exists.

## Acceptance

* Renders in CI; the fit matches the existing quickstart fit.

## Dependencies

#{{W5}}, #{{W6}}, #{{W7}}

## Design note

Invariant 12 (documentation is factual). Docs PR: reviewer checks every function and claim against the code at the head.
