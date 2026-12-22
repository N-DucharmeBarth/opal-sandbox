# Engine specification for stage 1b (`dev/ENGINE-SPEC.md`)

## What this changes

Adds `dev/ENGINE-SPEC.md`, the stage 1b counterpart of `dev/CONFIG-SPEC.md`: how `opal_setup()` turns the configuration tables into engine inputs, and what the new engine computes from them. Its 55 numbered rules are what the stage 1b pull requests are checked against. Documentation only; no code changes.

It covers the event table and its order, the walk (with pseudocode), catch and the harvest-rate cap, likelihoods, the recruitment deviation map and bias adjustment, catchability, settings and migration, seasonal models, outputs, the removal of the 0.2.0 engine under contract v7, and the tests that define done for each issue.

It records the decisions on #293 (the new engine replaces `opal_model()`), #294 (`catchability_unit`) and #295 (downstream functions are ported), and those of 2026-12-17 to 2026-12-22 (engine readability, R51; simulation and residuals for every model, R52). It follows the design pull request (#367), which should be merged first. As there, *(proposed, #n)* marks what is not decided yet; section 13.1 lists both kinds, and section 13.2 the open questions.

Annual index and composition rows follow the rule of #239 when model years do not start in January: a row belongs to the model year that contains its midpoint and is not split (R14).

Please check these in particular:

* **The harvest-rate cap (R26-R28), decided on 2026-12-22.** It limits the largest harvest rate at age, summed over fleets, so a catch is cut only where some age would lose more than about 96% of its fish; the model reports catch not taken (R53). It adds 4.9% to the tape on IO yellowfin, 1.6% on WCPO bigeye and 14.1% on Opakapaka.
* **What the penalty for infeasible catch reads (R29), proposed.** 0.2.0 reads the sum of the fleets' rates, which charges catch that can be taken when fleets fish different ages. The default preset is proposed to read the largest harvest rate at age; the legacy preset stays as 0.2.0. Section 13.2 has the size of the effect.
* **The constant `add_to_comp` (R32, R54), decided on 2026-12-22.** The default preset adds it in proportion units, in the same form to the observed and the predicted compositions. For the Dirichlet-multinomial it goes on the predictions only, because that likelihood reads a trace of fish in an empty bin as evidence. This differs from Stock Synthesis, which adds it to both, and the help and the converters will say so.
* **Statistics before speed (R55).** An optimisation must give the same likelihood as the plain form. One other place inherited from 0.2.0 is an open question under this rule (section 13.2): the prior of a value shared by several fleets is counted once per fleet.
* **Unrounded Dirichlet-multinomial (R56), decided on 2026-12-22.** The default preset fits it to the counts as given, as Stock Synthesis does; the legacy preset keeps 0.2.0's rounding, which biases samples scaled down to a small n. How opal does it (its own density, whole fish in simulation, whole counts for residuals) is proposed.
* **One function per likelihood (R7, R30), decided on 2026-12-22.** It serves fitting, simulation and one-step-ahead residuals; shortcuts such as skipping empty bins are used when fitting only. #300 repeats the timing on the bundled models.
* **Posterior draws keep the bias adjustment they were sampled with (R35), proposed.** Otherwise the draws of a penalised fit with a ramp would be sampled with an adjustment of 1 and summarised with the ramp. A deviation fixed at a value other than 0 keeps the adjustment it came with, and a profile does not change it (decided on 2026-12-22).
* **Old fits (R48), proposed.** How a fit made by 0.2.x gets a calendar, how its stored estimates and draws are matched to the new parameters, and the few values that change.
* `config_format` goes from 2 to 3, not 1 to 2: #337 already took 2 (R40).
* 0.2.0 fits a composition sample to a uniform expectation when its fleet has no catch in that step (69 of 1,114 length samples in `io_yft_data`). The legacy preset keeps this; the default preset uses the selected numbers at age (R18), as decided on 2026-12-22.
* The shapes of the `get_*()` tables, `get_f()` above all (section 10.1).

The scale of the infeasible-catch penalty and the sharpness of the cap stay open and are settled in #351.

`dev/CONFIG-SPEC.md` gains one pointer line in section 9.5 and one in Appendix A, and section 5.9 now says that `share` may join elements of different versions in stage 1b too; the other sentences that this document supersedes are listed in its section 1. `.Rbuildignore` excludes the new file from the package. The `dev/DESIGN.md` entries that #296 asks for (section 9, the decisions; section 11, the stock-recruit question) are not here: they are in the design pull request.

**Checked:** the pseudocode, written out in plain R, reproduces `opal_model()`'s spawning biomass, unfished trajectory, numbers and catch at age on Opakapaka, IO yellowfin and WCPO bigeye to rounding at the start values (1.8e-15 relative for spawning biomass, 1.3e-13 or better for catch at age), with the cap as written here. Numbers stay positive when catch cannot be taken, up to a demand of 1e17. The two test files that read `CONFIG-SPEC.md` pass. In review, the likelihood formulas were run against `R/likelihoods.R` with 0.2.0's data: index to 3e-13, compositions to 6e-14; and the pseudocode reproduced a two-season Opakapaka exactly.

**Sources.** Section 14 lists the equations, methods and ideas taken from elsewhere, with the original source and where opal has them from: the Dirichlet-multinomial (Thorson et al. 2017, Stock Synthesis), the bias adjustment (Methot and Taylor 2011), the smooth hinge and MCMC checks (Kim 2026), `posfun()` (AD Model Builder, TMB), one-step-ahead residuals (Thygesen et al. 2017; Trijoulet et al. 2023) and others.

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
