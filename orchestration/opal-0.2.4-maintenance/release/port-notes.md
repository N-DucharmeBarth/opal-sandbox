# Porting the wave to `main` (0.2.4): notes collected from the reviews

* **#338** (all of it): by hand from PR #346; see README, "Release".
* **#357** (review S3): does not cherry-pick. `R/length-grid.R` uses `.opal_abort()` and `.opal_enumerate()`, which `main` lacks: build the condition as `main`'s `.opal_validate_catch_observations()` does, with dev's class vector. Conflicts in `R/data.R`, `R/get-data.R`, `R/opal-object.R` and three Rd files; `R/opal-legacy.R`, `dev/CONFIG-SPEC.md` and `test-opal-setup.R` do not exist there. Leave out dev-only text (`opal_obj_index_q_length`, `opal_bounds_layout`, `resized`) and the `opal_from_legacy()` test. Check each documentation sentence on `main`: `opal_baseline_data` still holds -1 there and is a different model. Reference: `wcpo_bet`, `log_B0 = 15` gives 92971.2601224 on both.
* **#349**: cherry-picks cleanly.
* **#359 / #368**: `opal_setup()` messages are stage 1a and stay on dev; the helper, verb and fit warnings go to `main`.
* **#356**: cherry-picks cleanly, no dev-only dependency (both simulate test files pass on `main`).
* **#358** (review S1): cherry-picks without a conflict but breaks `main`: `R/lambdas.R` calls `.opal_inform()` (`R/conditions.R`, dev only), outside the `tryCatch()`, so `opal_check()` and `opal_fit(check = TRUE)` stop for every model with estimated initial deviations and no vector. In the release-only commit signal the classed message in place (or add the condition helper). A clean cherry-pick proves nothing: grep every ported commit for `.opal_abort`, `.opal_inform` and `.opal_enumerate`, and run its tests on `main`. The N3 wording `initial_bias_adjustment` is the new configuration's name; leave it out on `main`.

## PR C (#359, #368), from its review at aba5b31d (tried on 898a3853)
* **Trap:** `main` has no `R/conditions.R`. The package installs without it, but the new warnings then fail (`could not find function ".opal_warn"`), so models that fit on 0.2.3 stop. Bring `R/conditions.R` to `main` in the release-only commit; that also covers #358's `.opal_inform()` and #357's helpers. With it, 46 of the 55 new tests pass there; main's own suite was not run.
* Drop: `R/opal-setup.R` changes, `.opal_setup_message_bias_adjustment()`, `dev/CONFIG-SPEC.md`, `test-opal-setup-catalogue.R`, and the 9 tests that use `opal_setup()`, `opal_config()` or `parameter_values()` (4 in `test-spec-359-messages.R`, 3 in `test-spec-368-composition-no-catch.R`, 1 in `test-spec-359-bias-adjust.R`, 1 in `test-composition-no-catch.R`).
* Keep both the definition and the call of `.opal_kkt_active()` (conflict in `R/opal-lifecycle.R`).
* Reword `bias_adjust_below_one` (it names `parameter_values()` and `opal_setup()`) and the NEWS entries that name `opal_setup()`.
* `NAMESPACE`: add only the two new exports. Regenerate `man/`.
* The review fixes add one more test that needs dev-only code (10 in total); see "Fix check" in `prs/359-bias-adjustment/review.md`.
* **#357, Gemini fixes**: S2 (`n_len` check), S3 (help, test) and N2-N4 go to `main`; B1, S1 and N1 are dev-only code (`opal_from_legacy()`, `opal_setup()`).
* **#356 and #358, Gemini fixes**: all but the `opal_multistart()` retry handler context (#355, dev only) and the configuration sequence in the message go to `main`.

* `_test-times.csv`: add the rows of new test files of merged PRs that did not get them in the PR itself (from the PRs' `test-times` artifacts).

* #369 (rounding message): `main` has no `.opal_inform()`, adapter, report option, `weights()` or `opal_setup()`. Port `.opal_dm_rounding()` and the direct-call message and tests; switches are integer codes there (`lf_switch = 1` for the multinomial). Remove 0.2.3's "integerization skipped" text, which it also prints for the multinomial, and say so in NEWS.
* #356/#358 (`opal_check()` message) and its help: integrated or sampled deviations need 1, or 1/m for one that m ages share, unless PR 370 already says so.
* `simulate()` cuts off fractions of sample sizes (34.99997 gives 34 fish), reported by the parent 2026-12-22: make a proposal for the release PR (measure first: where the size is truncated, which bundled models have such sizes).
* `opal_check()` message on `init_bias_adj_a` (PR 370, merged as it was): `R/lambdas.R:146` and the help in `R/opal-lifecycle.R:855` say "need 1"; add "1/m for one that m ages share". Definitely due, on `main` and on `dev`.
