# #444: check of the fixes after Gemini, 10afa7fa..b6490c87

**Points 1, 3, 5, 6, 7 and the two questions are fixed. Point 2 is fixed for the user's bounds, but opal's own ones now get the message in one case (C1). Nothing blocking.**

## To fix

**C1 (point 2). opal's own default bounds are reported as the user's after `init_from()`, where the prior on q does not show the old start.** Uncentred, default bounds, `priors(cfg, "catchability", prior = "none")`, then
`init_from(cfg, fit)`: "The bounds of catchability of 'cpue' have no effect in the fit ...", with a call for a prior. The same with a prior of the user, and when `"centred"` with no prior is filled from a fit and then
changed to `"uncentred"`. Legacy presets have no default prior, so there every uncentred configuration that is filled from a fit gets it. Why: the bounds are known by `init`, the centre of the prior, or the level over the unfished stock, and
`init_from()` has changed `init` and B0, so all three are new. It is only a message, no number is wrong. It did not come at 10afa7fa.
*Suggestion:* the span alone cannot tell (that was Gemini's point), but span and a start that no longer explains it can be worded as what they are: "bounds ... (if opal wrote them, nothing is lost)". Or say nothing where the span is the default one and `origin`
of the row is "user" through `init_from()`; that needs a mark. The first is enough.

## Point by point

* **3, refit with `start =`.** Eight phased models, each fitted, then refitted from a jittered start, and the same start given to an object never fitted: averaged; averaged with `sigma_r` estimated; centred, without and with `sigma_r`; q random by the table; deviations
  that start at 0.1; penalised; `"no"`. In seven the two are **identical to the last bit in every phase** (start, estimates, objective) and in the final parameters. At 10afa7fa six of these seven differed, by up to 2.8 in a phase, with the same end (to 4e-10); the penalised one did not.
  The eighth (`"no"`) cannot be fitted from the starts that I gave, before or after.
  * Refits without `start`, and first fits: identical to 10afa7fa to the last bit in all seven.
  * 0.2.0's engine: first fit, refit, refit with a start: identical to 10afa7fa; it keeps the old deviations, as ruled, and the help says so.
  * The centred models show that it is older than this branch for deviations. It should be in the draft, as ruled.
* **1, phases.** By `phase` in the table: held q alone in phase 2 of 3 (becomes 1, 2), in phase 1 with B0 in 2, together with the deviations, and one of two q held. By `cfg$phases`: held q alone in the first phase, in a middle one, together with B0, one of two q held, none held.
  All build, and the phases left are the right ones; the three that I fitted end at the objective of their model.
* **2.** Of 16 rows with opal's bounds, 13 are silent (default, without a prior, after another B0, a new `init`, `form()`, `vary()`, a conversion), 3 are C1. All ten sorts of bounds of a user give the message, also 1e-6 to 1, 1e-9 to 1e-3, 1e-4 to 1 centred, and the default ones times 2.
* **5.** Two versions with one label and other starts: one call for both, it runs and sets up. Held ones: the same. Prior without weight: the call of `weights()` is given and works.
* **6.** 0.2.0 with `"yes"`: no refusal where q is random by the table or fixed; refused where it would average.
* **7.** On a bound and not fitted ("starting"), fitted and outside ("fitted"), `init = "random"` (no message), equal bounds (no message, the sampler stops).
* **Questions.** `opal_compare()` has "average catchability: yes (a); no (b)". `priors()` is named also where the prior is the default one.
* **4** waits for #361, 8 for #312.

**Breaks:** 9, with both test files (280 checks): all noticed. C1 has no test.

Not checked: whole suite, extended tests, `R CMD check`; the bundled models (not run again on this head).
