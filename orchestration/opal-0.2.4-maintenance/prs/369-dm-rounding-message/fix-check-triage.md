# Triage of the fix check at a175fbee (2026-12-23)

| Finding | Ruling |
| --- | --- |
| A, should-fix: import with sizes scaled or capped before the import: the sizes call changes nothing | accept: print the sizes call only where it changes a size or adds a missing theta row; for an import, say that sizes scaled or capped before it must be replaced by the fish measured in `cfg$data$compositions`. Test with sizes scaled and capped before the import, compared with the fish measured |
| B: removing the cap reaches fleets not named | accept, in the comment of the printed call |
| C: a fleet that shares theta is freed without a word | accept: a short word where it happens |
| D: "run both" above three calls | accept: "run all, in order" |
| E: `var_adjust` below 1 | no change: the size must be the fish measured, also where that lowers it |
| F: line wrap | accept |
| Two mutations not caught | a test for `any(capped)` in `sizes`; for the `group == "all"` filter a test, or remove it if nothing can reach it |
