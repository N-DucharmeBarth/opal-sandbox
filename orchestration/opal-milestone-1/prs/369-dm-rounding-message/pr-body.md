Closes #369

opal fits the Dirichlet-multinomial to whole-number counts. For small or scaled-down samples the tails round to 0, so the fitted distribution can be too narrow. A sample whose size rounds to 0 is left out. Until now only the second was reported, and only as a count. This PR says it where it matters. No result changes.

**This is for the current engine only.** The new engine (stage 1b, #300) fits the Dirichlet-multinomial to unrounded counts by default, as Stock Synthesis does, so default models will no longer have this problem (decided 2026-12-22, `dev/DESIGN.md` section 9). Changing it now would change the results of existing models, so 0.2.4 keeps the rounding and says where it matters. After the change only models run under the legacy preset, which reproduces 0.2.0's results, still round.

## Changes

- One message (`opal_setup_dm_integerization`) per composition component and call, when the Dirichlet-multinomial is used and, for a fitted fleet:
  - at least a quarter of its samples that are not left out lose more than 5% of their fish, in bins that hold fish before rounding and none after it (a count; exactly 5% does not count; decision of the user, 2026-12-23), or
  - a sample is left out because its size rounds to 0.
- The bins are those the likelihood reads. "Hold fish" is before `addtocomp`. The message gives, for each fleet, the median sample size (the effective size after `var_adjust` and the cap, before rounding, over all its samples), the share of samples that lose more than 5%, and the median loss of those samples. The fraction, a quarter, is one constant (`.opal_dm_rounding_samples`).
- It names the affected fleets, says only what applies to them, and gives the ways out, each on its own line:
  - the number of fish measured as the sample size, with theta estimated (the two belong together: one alone does not help, or makes it worse);
  - combining bins of the composition data (only with a fleet named for the fish its samples lose), which helps but does not cure it where `var_adjust` or a cap has scaled the sizes down;
  - the multinomial, which `var_adjust` is meant for.
  It replaces the count of left-out samples.
- `opal_setup()` prints the calls, to be run in order, and only those that change something: a call that removes a cap for all fleets, where it holds a size of a named fleet below the fish measured (the fitted fleets share one cap per component), and always for an import with a cap in its table; `weights(..., target = <named fleets>, distribution = "dirichlet_multinomial", var_adjust = 1)`, where `var_adjust` is not 1 or a theta row is missing (`weights()` adds it); `parameter_values()` for theta, where it is not estimated, with every fleet that shares a named fleet's theta as target. Comments on the calls say when they reach fleets not named. Tests run the calls, then `opal_setup()`, and check theta, the sample sizes and that the message is gone.
- An import's tables hold sizes scaled or capped before the import with `var_adjust` 1, so no call can restore them. For an imported configuration the message says to make each sample's counts in `cfg$data$compositions` sum to the fish measured first.
- A direct call gives its own arguments and says to estimate `log_lf_tau` / `log_wf_tau` only for the fitted fisheries with samples (NA in the map for the others); `get_map()` fixes them all.
- What the numbers are is said once, then only the numbers for each fleet.
- The check reads the prepared fields with `opal_model()`'s fallbacks. Where fields are missing or do not fit together, or the component has no samples, there is no message, never an error. `addtocomp` is taken out at the value the data list states (1e-8 where it has none), which assumes that is the value added.
- It comes from `opal_setup()` (also for an unchanged import, from the stored fields) and from direct `prep_lf_data()` / `prep_wf_data()` calls. A direct call names fleets by number and gives the ways out as its own arguments.
- One helper computes it from the prepared fields for both routes. A list whose switch is set to the Dirichlet-multinomial by hand and passed straight to `opal_obj()` is not checked. The data list has no new field.
- Help for `weights()`, `prep_lf_data()` and `prep_wf_data()`; CONFIG-SPEC section 9.

## Numerical impact

None. For Dirichlet-multinomial models that get the message (`io_yft_obs` with the default configuration, and an imported Opakapaka model), the engine inputs, objective and gradient are identical to `dev`.

## Verification

R 4.6.2, on `dev` b2fa93c0.

- Full test suite (`NOT_CRAN=true`) at 50dbdaaa; the head 7a2d6e0a corrects one sentence of the message, and its rounding and message tests pass (551 passed, 0 failed): 15,500 expectations passed, 0 failed, 29 skipped (9 are the comparisons with opal 0.2.1 of #307, which need that version installed).
- With the extended tests on, at a175fbee: `test-opal-setup.R` (769 passed) and `test-opal-legacy.R` (963), 0 failed, 0 skipped.
- R CMD check without tests, manual and vignettes, at 9876db1d: 0 errors, 0 warnings, and the 2 NOTEs of `dev`.
- `io_yft_obs` with the default configuration and an imported Opakapaka model: engine inputs, objective and gradient identical to `dev`. After the printed calls the Opakapaka fit converges with theta estimated for both fleets.
- `test-spec-369-dm-rounding.R`: written from the specification without the code. Changed since: a left-out sample alone no longer expects "narrow" or "combine", and the tests of the median rule now test the count rule.
- Tests in `test-setup-start-messages.R` cover the rule at its limits, the silent cases, the printed calls (rows absent, partly absent or shared, a cap, names that need quoting, the default configuration, an unchanged and an edited import, an import without `log_wf_tau`, sizes scaled or capped before an import; weights on the legacy preset, since a default configuration has no weight grid yet), short removal flags, components without samples, and missing or mismatched fields.

Data checked on the package's own preparation: `io_yft_obs` names 11 of 16 fishing fleets (46% to 100% of their samples lose more than 5%); `opaka_lf` and `wcpo_bet_wf` none; `wcpo_bet_lf` fishery 9 (one of 88 samples left out). The median rule of an earlier draft differed only in not naming `fishing_gi_4`.

An external review (Gemini) simulated a fleet of 40 samples of 200 fish on 20 bins with true theta 20, fitting a mean and SD. With the sizes scaled down to 5 the fitted SD was 14% too small; estimating theta alone did not help (14%), and the full sizes with theta fixed at 1 gave an SD 37% too large; full sizes with theta estimated were unbiased. Combining bins 4 to 1 left the SD 5% too small. These figures are the reviewer's and were not rerun.

## NEWS

- With the Dirichlet-multinomial, opal now says for which fleets rounding to whole counts noticeably changes the composition samples (at least a quarter of the fleet's samples lose more than 5% of their fish in emptied bins, or samples are left out), and how to avoid it. No result changes (#369).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JqmnMX5ckE6WEs1Fo
