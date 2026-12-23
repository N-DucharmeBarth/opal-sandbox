# Notes: #298, part 1 (state)

Branch `298-engine-inputs` (fork), on `297-form-registry` e52c3cc4. Design: `design.md`. No name, column or message departs from it.

## Settled while building

* `steps` is in part 1, though the design's list of part 1 does not name it.
* **Rounding of reference ages.** `(k / 12) / (1 / 12)` is not exactly k for k = 5, 7, 10, 14 and others, and `get_growth()` compares exactly. `.opal_whole_steps()` makes ages within 1e-8 of a whole step whole, in the adapter, the builder and `.opal_growth_curve()`. Exact values do not change.
* A version that no target uses has no row, and its parameters are not in the model, as in the adapter.
* `initial_ages$bias_adjustment` is 0 without rows, as in 0.2.0 (#358). The default of recruitment is 1 (part 2).
* If the adapter stops with an error, the builder does not run: the same problem would be reported twice.
* `.opal_adapter_limits()` holds the two reasons why 0.2.0 cannot run a model. It goes with the adapter (#309).

## For the reviewer

* The state tables are now listed in `dev/ENGINE-SPEC.md` section 3, marked *(proposed, #298)* where they say when setup stores them.
* `opal_config()` refuses vectors at length when bins equal age classes (`R/config-biology.R`), so only an edited configuration reaches the lifted case.
* `setup_bias_adjustment` is silent when `inputs` is `NULL`: it reads the 0.2.0 inputs. #301 should make it read the new ones.
* A model with `initial_f` for some fleets only still stops in setup, in the adapter; the builder accepts it.

## For other issues

* **#299, #301:** an imported model without `log_init_F_f` has no `initial_removals`; 0.2.0's adapter gives every fleet 1e-8.
* **#348 (a0eefdbb):** its conflicts with this branch are those it has with #297, plus one in `opal_setup()`: `on_context` now also sets `context`. Keep both. `context` stays `NULL` when `inputs` is `NULL`.
* **#379 (8c6d7bfc):** one conflict, the last lines of the list in `test-opal-setup-catalogue.R`: keep both.

* **Part 2:** `opaka_setup` is at 1.077 times the committed baseline (gate 1.10), so part 2 has about 0.33 MB left. The throwaway builder needed 2.4 MB for all tables; more savings in setup's helpers will be needed.
* **#360:** the errors for reference ages list the ages of growth (from one step), which differ from the model's age labels when `min_age` is not `dt`.

## Outside the package tests

* Swordfish B7 and albacore M3 (converted with their case-study scripts): every table equals the adapter's to 1e-12, by the function the tests use (`expect_equal_adapter()`), and setup's messages are as expected.
* `.opal_catch_steps()`: identical to the base for the five bundled configurations, B7 and M3; also with shuffled rows, duplicated rows, two pulses, a pulse row for one step, and no pulse row (the same error).

## Checks

Results are in `pr-draft.md`. Base e52c3cc4, scripts of `../297-form-registry/compare/`.
