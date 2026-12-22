# Porting the wave to `main` (0.2.4): notes collected from the reviews

* **#338** (all of it): by hand from PR #346; see README, "Release".
* **#357** (review S3): does not cherry-pick. `R/length-grid.R` uses `.opal_abort()` and `.opal_enumerate()`, which `main` lacks: build the condition as `main`'s `.opal_validate_catch_observations()` does, with dev's class vector. Conflicts in `R/data.R`, `R/get-data.R`, `R/opal-object.R` and three Rd files; `R/opal-legacy.R`, `dev/CONFIG-SPEC.md` and `test-opal-setup.R` do not exist there. Leave out dev-only text (`opal_obj_index_q_length`, `opal_bounds_layout`, `resized`) and the `opal_from_legacy()` test. Check each documentation sentence on `main`: `opal_baseline_data` still holds -1 there and is a different model. Reference: `wcpo_bet`, `log_B0 = 15` gives 92971.2601224 on both.
* **#349**: cherry-picks cleanly.
* **#359 / #368**: `opal_setup()` messages are stage 1a and stay on dev; the helper, verb and fit warnings go to `main`.
