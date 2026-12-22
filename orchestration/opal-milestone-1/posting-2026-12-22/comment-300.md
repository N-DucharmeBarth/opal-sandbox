Decisions for the default preset (2026-12-22); the legacy preset keeps 0.2.0's results. Rules: `dev/ENGINE-SPEC.md` (#296).

* **One function per likelihood**, for fitting, simulation and one-step-ahead residuals. Shortcuts are branches used for fitting only.
* **The Dirichlet-multinomial is fitted to unrounded data**, as in Stock Synthesis (Thorson et al. 2017). Rounding changes nothing for whole fish but narrows samples that are scaled down or hold fractions: 1,000 fish scaled to 5 gave an SD of 1.6 instead of 4.0. Simulated data are whole fish; residuals use whole counts.
* **Its constant `add_to_comp` goes on the predictions only**, a documented difference from Stock Synthesis, which adds it to the data too.
* **The prior of a value shared by several elements counts once.** 0.2.0 counts it once per element, so on IO yellowfin a prior with SD 2 shared by 3 or 4 fleets acts as SD 1.15 or 1.0.

This issue also repeats the timing of the one-function form on the bundled models, and the rounding test on a real model.
