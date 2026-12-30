# #304, review of b86dcda9: findings and rulings (2026-12-30)

Independent Claude review, everything run unless said. Nothing blocking. "renormalise" is `dev` bit for bit (20 runs, two engines, two presets, also with configurations made by `dev`); the key of "accumulate" agrees with the reviewer's own calculation to 1e-16 (3,000 random grids); 12 models agree by a second route to 1e-9; gradient within 1e-7. 13 of 15 deliberate mistakes noticed.

| Finding | Ruling |
| --- | --- |
| 1 objects of the new engine saved before this change stop with `engine_inputs_changed`; draft and ENGINE-SPEC 9.2 say they run | **Correct the texts**, and take out the default in `.opal_engine_key()`, which never helps such an object. The new engine is in no release and its error names a remedy that works. A saved *configuration* without the setting means "renormalise", as now |
| 2 default fecundity at age stays on the old rule after `setting()` | **Fix**: spawning output would be wrong without a word. Where the values are still opal's default, they follow the setting, by the way that `dev` has for defaults that depend on another setting, if there is one. If not, a message of `opal_setup()` that names fecundity and the call that corrects it. Look for other fixed inputs made from the key in the same way. Test: fecundity equal to weight at age after `setting()`. Help: fecundity is no starting value |
| 3 sentence on the lower end | **Correct**, with the reviewer's words: the two values hardly differ there, both are about 6% too low for `io_yft` cut at 35 cm |
| 4 M by length, legacy preset | **Add the test** |
| 5 message on M by length | No message when M is the same in all bins. The limit of 1e-9 stays |
| 6 `summary()` with an unknown preset | **Fix**: prints as before |
| 7 SD of exactly 0 | Nothing |

Then `dev` c8b95748 merged in (432 is in it), the files concerned and the whole suite again, and the reviewer checks.

## Check of the fixes at 1c8fdd0a (2026-12-30)

Six of seven settled; nothing blocking. "renormalise" again `dev` bit for bit (20 runs), same tape size and gradient time.

| Finding | Ruling |
| --- | --- |
| A: after a change of growth or length-weight the default fecundity at age no longer follows the setting; help promises more. On `dev` the change of growth alone already leaves it behind, without a message | Here: the help of `opal_config()` and `setting()` and ENGINE-SPEC 9.1 say "unless growth or the length-weight relationship was changed since". The older problem: an issue of its own (`../../issue-draft-05-default-fecundity.md`) |
| B: five mistakes in the new helper not noticed | Tests for two: a given fecundity equal to the default is kept; rows in another order. The other three stay |
| C: several versions | Stages 8 and 11a, in `OPEN-ITEMS.md` |
| D: checklist names `setting()` too | Yes |

## Gemini's review of fda19068 (2026-12-30, `gemini-review.md`)

Run again by me: 1, 2, 3.1, 4 and 6, all as reported. 3.2, 5 and 8 to 10 read only.

| Finding | Ruling |
| --- | --- |
| 1 (ranked blocking) an imported fecundity at age is taken for opal's default: false message, and `setting()` overwrites it | **Fix, required.** Only what `opal_config()` itself wrote: no imports (`cfg$legacy`), and as many bins as ages |
| 2 `setting()` recalculates with a growth curve without the plus group adjustment and k multipliers | Fix in the helper: with either of them growth counts as changed, so it does nothing (as the help says). `.opal_config_growth_curve()` stays: it also gives start values. The rest is #435 |
| 3 active `spawning_potential`; versions not in use | Fix: the row filter of `.opal_spawning_is_biomass()`, shared, not copied |
| 4 SD of 0 gives NaN under "accumulate" (`get_pla()` does not) | Fix: a floor under the SD that leaves every SD above it exact; tests of value and gradient |
| 5 message on M when the SD is enormous (CV 1e11) | Not followed: no such model, and "accumulate" is right there |
| 6 text names weight and selectivity though both are at age | Fix: "with the values at length of its middle" |
| 7 test never looks at spawning; the old saved object keeps the setting | Fix both |
| 8 tolerance 1e-8 leaves a fecundity that differs by less | Not followed: 1.5e-8 of one age changes nothing |
| 9 `summary()` of a configuration saved before #304, once the preset changes | `OPEN-ITEMS.md`, the day the new engine becomes the default |
| 10 internal errors; `opal_check(scope = "mcmc")` runs without the check of stored inputs | The option is checked in `.opal_engine_check()` (one line). The mcmc check: part C of #301 |
| Design 1 and 2 | #435: a default at length also with as many bins as ages, or the general message |
| Design 3 upper tail beyond 8.3 SD | Stays, as `get_pla()` and Stock Synthesis |
