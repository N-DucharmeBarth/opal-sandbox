# #304: check of 0fc571fe against fda19068, after Gemini's review (2026-12-30)

Everything was run. No finding; nothing left to change.

1. **Imports (1):** Gemini's cases A and B give no false message, and fecundity stays after `setting()`, there and back, also for a configuration that was saved and read.
2. **Growth (2):** with `ss3_approximation` or multipliers of k the default fecundity is left alone. A direct edit of the table then gives no message either; that belongs to #435.
3. **Versions (3.1, 3.2):** with an active `spawning_potential` no message and no change. An unused version of fecundity or length-weight no longer hides the one in use, and stays as it is.
4. **SD of 0 (4):** Gemini's key gives 0.5 / 0.5 on a bin edge, no NaN. Value and slope of the key are finite for 8 means and 13 SDs from -7 through 0 to 7 (also 1e-31, 1e-300), and each age sums to 1. The slope is 0 at 0.
5. **Text (6):** "with the values at length of its middle", in the model with weight and selectivity at age.
6. **"renormalise":** objective, gradient, report and messages identical to `dev` c8b95748: Opakapaka, `wcpo_bet`, small model; both presets, both engines; also with configurations made by `dev` (24 runs). `io_yft` and `opal_baseline` not run again.
7. **"accumulate":** identical to fda19068, value, gradient and report: small model, a grid too short at both ends, Opakapaka (these with growth estimated), `io_yft`; and 500 random keys, SDs of both signs.
8. **Default fecundity:** the earlier cases hold: weight at age to 1.3e-15, there and back identical, both presets, `dt` 0.25, SD growth, rows in another order; one given or edited stays; the message comes after a direct edit and its call works.
9. **Tests:** 9 files, no failure (`test-length-grid-tails.R`: 187 checks). Not run: whole suite, `R CMD check`.
