# Notes: #298, part 1 (state)

Branch `298-engine-inputs` (fork), on `297-form-registry` e52c3cc4. Design: `design.md`. No name or column departs from it; the review added one message and "needs" for a single item, both now in the design. Head and checks: `pr-draft.md`.

## Settled while building

* `steps` is in part 1, though the design's list of part 1 does not name it.
* **Rounding of reference ages.** `(k / 12) / (1 / 12)` is not exactly k for k = 5, 7, 10, 14 and others, and `get_growth()` compares exactly. `.opal_whole_steps()` makes ages within 1e-8 of a whole step whole, in the adapter, the builder and `.opal_growth_curve()`. Exact values do not change.
* A version that no target uses has no row, and its parameters are not in the model, as in the adapter.
* `initial_ages$bias_adjustment` is 0 without rows, as in 0.2.0 (#358). The default of recruitment is 1 (part 2).
* If the adapter stops with an error, the builder does not run: the same problem would be reported twice.
* `.opal_adapter_limits()` holds the two reasons why 0.2.0 cannot run a model. It goes with #301, when `opal_obj()` uses the new engine.

## For the reviewer

* The state tables are now listed in `dev/ENGINE-SPEC.md` section 3, marked *(proposed, #298)* where they say when setup stores them.
* `opal_config()` refuses vectors at length when bins equal age classes (`R/config-biology.R`), so only an edited configuration reaches the lifted case.
* `setup_bias_adjustment` is silent when `inputs` is `NULL`: it reads the 0.2.0 inputs. #301 should make it read the new ones.
* A model with `initial_f` for some fleets only still stops in setup, in the counts checks, with or without length bins; the builder accepts it.

## Review fixes (`review.md`, `fix-brief.md`)

All findings that the brief takes are done, in one commit, and the eight spec tests in another. Choices:

* **1.** `.opal_k_multiplier_ages()` holds the rule for the builder and the check, and rounds like the reference ages. The new error also covers ages above the last age of growth (`min_age` above one step); `opal_obj()` stopped there as well.
* **Bug found on `dev`, not fixed here: K multipliers and a `min_age` that is whole only but for rounding.** The adapter computes `min_age / dt` and then cuts off the decimals, so an age, or the row a multiplier is read from, can be one too low. With multipliers 0.9, 1.1 and 1.2 at index 2 to 4 and `min_age` 5/12 years by months, it takes 0.9, 0.9 and 1.1; with 7/12 setup stops with "element 1 is missing".
  * Affected: steps of 1, 2 or 4 months, and `min_age` of certain numbers of steps, such as 5, 7 or 14. Annual, half-year and quarterly models are not.
  * Ways to get there: an edit of `cfg$settings`, or an imported model with `min_age` 7 or 14 that is then changed with a verb. The import alone is right.
  * No bundled model has it, and the reviewer found none in the sandbox. It came with the adapter (#242) and is in no release.
  * One call fixes it, `.opal_whole_steps()` around `min_age / dt` in `.opal_adapter_context()`. It changes results, so the user decides. It is ready on `tmp-298-min-age` (28dbb6b5), with its text in `pr-draft-min-age.md`.
* **2.** The check of selectivity is a phase of its own before the adapter, still named "inputs"; it names the first such fleet, as before.
* **3.** `.opal_vectors_at_length()` serves both functions.
* **5.** The design's signatures stay; the values already made are optional last arguments.
* Removed as redundant: my scan of the builder's code for RTMB calls. The spec test masks them at run time and also catches a call in a helper.
* Each fix was undone in a copy: the new test for it failed, and no other in `test-engine-inputs.R`.

## After the fix check

fb123e17 has the three nits: the two copies of the multiplier-age rule name each other; `init_from()` makes setup's check, so it names a fleet without selectivity; the new error formats each age by itself.

## For other issues

* **Part 2:** catch without `timing` rows passes setup when `inputs` is `NULL` (review, finding 2). The builder of part 2 calls `.opal_catch_steps()`, which stops; test it there.
* **#301:** its outputs need the target and index of each parameter element. Two columns in `bounds`, which has one row per element, would do (review, question 5). `bounds` also has rows for random effects, which the optimiser's bounds must leave out.
* **#300:** `cpue_creep` can be absent and then means 0. The two questions about prior counts (review) are with the user.

* **#299, #301:** an imported model without `log_init_F_f` has no `initial_removals`; 0.2.0's adapter gives every fleet 1e-8.
* **#348 (a0eefdbb):** its conflicts with this branch are those it has with #297, plus one in `opal_setup()`: `on_context` now also sets `context`. Keep both. `context` stays `NULL` when `inputs` is `NULL`.
* **#379 (8c6d7bfc):** one conflict, the last lines of the list in `test-opal-setup-catalogue.R`: keep both.

* **Part 2:** `opaka_setup` is at 1.054 times the committed baseline (gate 1.10), so part 2 has about 0.67 MB left. The throwaway builder needed 2.4 MB for all tables; more savings in setup's helpers will be needed.
* **#360:** the errors for reference ages list the ages of growth (from one step), which differ from the model's age labels when `min_age` is not `dt`.

## Outside the package tests

* Swordfish B7 and albacore M3 (converted with their case-study scripts): every table equals the adapter's to 1e-12, by the function the tests use (`expect_equal_adapter()`), and setup's messages are as expected.
* K multipliers: `compare/k-multipliers.R`, 78 models (`min_age` 0 to 2 steps and 1 to 14 months, both plus groups) against e52c3cc4. Inputs, objective and gradient of the 74 that run are identical, and so are all messages but one: `setup_bins_grid_short` of a model with the bug above, whose new length is the right one. These models have `min_age` as steps times `dt`, so they do not cover ages typed as 5/12; `compare/min-age-typed.R` does. The other 4 stop with the new error, where `opal_obj()` stopped. a930e966 had different messages in 20 of the first 36.
* `.opal_catch_steps()`: identical to the base for the five bundled configurations, B7 and M3; also with shuffled rows, duplicated rows, two pulses, a pulse row for one step, and no pulse row (the same error).

## Checks

Results are in `pr-draft.md`. Base e52c3cc4, scripts of `../297-form-registry/compare/`.
