# Credit borrowed code and formulas in the help, README and DESIGN

## What this changes

Documentation only, following "Credit for borrowed work" in CONTRIBUTING.

* `check_estimability()` and `extract_fixed()`: from TMBhelper (James Thorson, GPL-3), with file, version and commit.
* `cmb()`: from the RTMB introduction vignette; its argument descriptions are corrected.
* `sel_double_normal()`: the code follows Stock Synthesis, `SS_selex.tpl`, pattern 24.
* References added to `get_bias_adj_vector()`, `get_recruitment()`, `get_initial_numbers()`, `opal_osa()`, `opal_check()` and `opal_mcmc()`. `get_recruitment()` no longer says "with depensation".
* `?opaka_data`: the SS3 model's source and the assessment it supports.
* README and DESIGN: the first version of opal was ported from `sbt`.

## Numerical impact

None. The parsed code of `R/` is identical to `dev`.

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally (not run; `R CMD check` without tests and vignettes gives 2 notes, and the tests that read help texts pass)
- [ ] Regression / golden-output tests updated if outputs changed, with the reason recorded (no output change)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JY98cRDkzzKFcNqon
