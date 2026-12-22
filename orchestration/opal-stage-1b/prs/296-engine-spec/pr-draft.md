# Engine specification for stage 1b (`dev/ENGINE-SPEC.md`)

## What this changes

Adds `dev/ENGINE-SPEC.md`, the stage 1b counterpart of `dev/CONFIG-SPEC.md`: how `opal_setup()` turns the configuration tables into engine inputs, and what the new engine computes from them. Its 57 numbered rules are what the stage 1b pull requests are checked against. Documentation only; no code changes.

It covers the event table and its order, the walk (with pseudocode), catch and the harvest-rate cap, likelihoods, the recruitment deviation map and bias adjustment, catchability, settings and migration, seasonal models, outputs, the removal of the 0.2.0 engine under contract v7, and the tests that define done for each issue, with the order in which the issues are worked (section 12).

It records the decisions on #293 (the new engine replaces `opal_model()`), #294 (`catchability_unit`) and #295 (downstream functions are ported), and those of 2026-12-17 to 2026-12-22 (engine readability, R51; simulation and residuals for every model, R52). As in the design document, *(proposed, #n)* marks what is not decided yet; section 13.1 lists both kinds, and section 13.2 the open questions.

Annual index and composition rows follow the rule of #239 when model years do not start in January: a row belongs to the model year that contains its midpoint and is not split (R14).

Please check these in particular:

* **The harvest-rate cap (R26-R28), decided on 2026-12-22.** It limits the largest harvest rate at age, summed over fleets, so a catch is cut only where some age would lose more than about 96% of its fish; the model reports catch not taken (R53). It adds 4.9% to the tape on IO yellowfin, 1.5% on WCPO bigeye and 14.0% on Opakapaka. The factor is written in a reciprocal form that stays between 0 and 1 at any rate and any sharpness.
* **What the penalty for infeasible catch reads (R29), decided on 2026-12-22.** 0.2.0 reads the sum of the fleets' rates, which charges catch that can be taken when fleets fish different ages. The default preset reads the largest harvest rate at age, as the cap does; the legacy preset stays as 0.2.0.
* **The constant `add_to_comp` (R32, R54), decided on 2026-12-22.** The default preset adds it in proportion units, in the same form to the observed and the predicted compositions. For the Dirichlet-multinomial it goes on the predictions only, because that likelihood reads a trace of fish in an empty bin as evidence. This differs from Stock Synthesis, which adds it to both, and the help and the converters will say so.
* **The default prior on the uncentred q (after R38), decided on 2026-12-22.** Lognormal with SD 5 instead of 1.5, because it is also a prior on B0 and every index adds one. #302 tests it on real models with several indices before it is final; the legacy preset is unchanged.
* **Simulated data and residuals under the legacy preset (R7, R49, R56), decided on 2026-12-22.** They follow the new rules under both presets: `floor(n + 0.5)` fish, and counts by largest remainders, so that each sample keeps its total. 0.2.1 draws 34 fish for a sample of 34.99997 and rounds each bin on its own for residuals; the number of fish changes by one in 21 to 54% of the samples of the bundled models, and the counts used for residuals in 34 to 73%. No fit changes.
* **Fixed and tied deviations under the legacy preset (R36), proposed.** They are held outside the vector that `simulate()` redraws, and 0.2.0's extra penalty terms are added separately, so the penalty is unchanged.
* **Simulated Dirichlet compositions (R54), proposed.** They are drawn from the density as fitted, and the constant is not added again on refit. Theta is recovered only when n x theta x p is about 0.01 or more in every bin; with the default constant that needs pooled tails.
* **Statistics before speed (R55).** An optimisation must give the same likelihood as the plain form.
* **The prior of a shared value (R57), decided on 2026-12-22.** The default preset counts it once; 0.2.0 counts it once per fleet that shares it, and the legacy preset keeps that.
* **Unrounded Dirichlet-multinomial (R56), decided on 2026-12-22.** The default preset fits it to the counts as given, as Stock Synthesis does; the legacy preset keeps 0.2.0's rounding, which biases samples scaled down to a small n. How opal does it (its own density, whole fish in simulation, whole counts for residuals) is proposed.
* **One function per likelihood (R7, R30), decided on 2026-12-22.** It serves fitting, simulation and one-step-ahead residuals; shortcuts such as skipping empty bins are used when fitting only. #300 repeats the timing on the bundled models.
* **Posterior draws keep the bias adjustment they were sampled with (R35), proposed.** Otherwise the draws of a penalised fit with a ramp would be sampled with an adjustment of 1 and summarised with the ramp. A deviation fixed at a value other than 0 keeps the adjustment it came with, and a profile does not change it (decided on 2026-12-22).
* **Old fits (R48), proposed.** How a fit made by 0.2.x gets a calendar, how its stored estimates and draws are matched to the new parameters, and the few values that change.
* `config_format` goes from 2 to 3, not 1 to 2: #337 already took 2 (R40).
* 0.2.0 fits a composition sample to a uniform expectation when its fleet has no catch in that step (69 of 1,114 length samples in `io_yft_data`). The legacy preset keeps this; the default preset uses the selected numbers at age (R18), as decided on 2026-12-22.
* The shapes of the `get_*()` tables, `get_f()` above all (section 10.1).

The scale of the infeasible-catch penalty and the sharpness of the cap stay open and are settled in #351.

Also open, before #363: whether simulated data follow the weights (lambda); a weighted multinomial refitted with the SD the fit reports only when they do (section 13.2). A prior on random deviations is refused, because simulated deviations would ignore it (section 6, proposed).

Also open, before #300: whether setup advises pooled tails for observed Dirichlet samples with empty bins, or pools them by default under the default preset (section 13.2).

`dev/CONFIG-SPEC.md` gains one pointer line in section 9.5 and one in Appendix A, and section 5.9 now says that `share` may join elements of different versions in stage 1b too; the other sentences that this document supersedes are listed in its section 1. `.Rbuildignore` excludes the new file from the package. The `dev/DESIGN.md` entries that #296 asks for came with the design pull request (#367); this one adds the decision on the prior of q to section 9 and removes that question from section 11.

**Checked:** the pseudocode, written out in plain R, reproduces `opal_model()`'s spawning biomass, unfished trajectory, numbers and catch at age on Opakapaka, IO yellowfin and WCPO bigeye to rounding at the start values (2.0e-15 relative for spawning biomass, 6.0e-15 or better for catch at age), with the cap as written here. Numbers stay positive when catch cannot be taken, up to a rate of 1e200, also at sharpness 20. The two test files that read `CONFIG-SPEC.md` pass. In review, the likelihood formulas were run against `R/likelihoods.R` with 0.2.0's data: index to 3e-13, compositions to 6e-14; and the pseudocode reproduced a two-season Opakapaka exactly.

**Review.** Reviewed with Gemini, which ran its own checks in R. It found that `simulate()` stops when the deviations are used before their density, that the first form of the cap could turn negative, contradictions between rules and tests on simulated data and residuals, and 16 rules without a test.

**Sources.** Section 14 lists the equations, methods and ideas taken from elsewhere, with the original source and where opal has them from: the Dirichlet-multinomial (Candy 2008, Thorson et al. 2017, Stock Synthesis), the bias adjustment (Methot and Taylor 2011), the smooth hinge and MCMC checks (Kim 2026), `posfun()` (AD Model Builder, TMB), one-step-ahead residuals (Thygesen et al. 2017; Trijoulet et al. 2023) and others.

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
