# Engine specification for stage 1b (`dev/ENGINE-SPEC.md`)

## What this changes

Adds `dev/ENGINE-SPEC.md`, the stage 1b counterpart of `dev/CONFIG-SPEC.md`: how `opal_setup()` turns the configuration tables into engine inputs, and what the new engine computes from them. Its 50 numbered rules are what the stage 1b pull requests are checked against. Documentation only; no code changes.

It covers the event table and its order, the walk (with pseudocode), catch and the harvest-rate cap, likelihoods, the recruitment deviation map and bias adjustment, catchability, settings and migration, seasonal models, outputs, the removal of the 0.2.0 engine under contract v7, and the tests that define done for each issue.

It records the decisions on #293 (the new engine replaces `opal_model()`), #294 (`catchability_unit`) and #295 (downstream functions are ported), and those of 2026-12-20. It also settles:

* **Annual index and composition rows when model years do not start in January:** a row belongs to the model year that contains its midpoint and is not split (R14).
* **`parameters.share` across versions:** stays valid after stage 1b (R16). In `io_yft`, merging the versions that share values would drop prior terms and change the objective.

Please check these in particular:

* `config_format` goes from 2 to 3, not 1 to 2: #337 already took 2 (R40).
* 0.2.0 fits a composition sample to a uniform expectation when its fleet has no catch in that step (69 of 1,114 length samples in `io_yft_data`). The legacy preset keeps this; the default preset uses the selected numbers at age (R18).
* The shapes of the `get_*()` tables, `get_f()` above all (section 10.1).

The scale of the infeasible-catch penalty stays open and is settled in #351.

`dev/CONFIG-SPEC.md` gains one pointer line in section 9.5 and one in Appendix A. The `dev/DESIGN.md` entries that #296 asks for (section 9, the decisions; section 11, the stock-recruit question) are not here: they go in the later pull request with the other DESIGN.md amendments.

**Checked:** the pseudocode, written out in plain R, reproduces `opal_model()`'s spawning biomass, unfished trajectory, numbers and catch at age on Opakapaka, IO yellowfin and WCPO bigeye to rounding (7e-15 relative) at the start values. The two test files that read `CONFIG-SPEC.md` pass. The likelihood formulas were checked by reading only.

NEWS: none.

Closes #293, closes #294, closes #295, closes #296.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally (not run: documentation only)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (no code change)
- [x] Roxygen documentation regenerated if signatures changed (none changed)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HxAj7oAisPXT19tb8
