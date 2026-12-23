# Say when Dirichlet-multinomial rounding changes small composition samples

Closes #369

opal fits the Dirichlet-multinomial to whole-number counts. For small or scaled-down samples the tails round to 0, so the fitted distribution can be too narrow. A sample whose size rounds to 0 is left out. Until now only the second was reported, and only as a count. This PR says it where it matters. No result changes.

## Changes

- One message (`opal_setup_dm_integerization`) per composition component and call, when the Dirichlet-multinomial is used and, for a fitted fleet:
  - the median over its samples of the share of a sample in bins that hold fish before rounding and none after it is above 5%, or
  - a sample is left out because its size rounds to 0.
- The bins are those the likelihood reads. "Hold fish" is before `addtocomp`. The median sample size is the effective size (after `var_adjust` and the cap) before rounding, over all the fleet's samples.
- It names the affected fleets, says only what applies to them, and gives the ways out: the number of fish measured as the sample size (`var_adjust` 1, and no cap where one is set or may have been applied), combining bins of the composition data (only with a fleet above 5%), or the multinomial. It replaces the count of left-out samples.
- Where the weight theta of a named fleet is fixed (imports, the legacy preset), `opal_setup()` prints the `parameter_values()` call that estimates it. A direct call says to estimate `log_lf_tau` / `log_wf_tau` only for the fisheries with samples (NA in the map for the others); `get_map()` fixes them all.
- Printed calls assign their result (`cfg <- ...`) and tests run them. One can stop, with a clear error: where a fixed theta is shared with a fleet that the message does not name.
- What the numbers are is said once, then only the numbers for each fleet.
- The check reads the prepared fields with `opal_model()`'s fallbacks. Where fields are missing or do not fit together there is no message, never an error.
- It comes from `opal_setup()` (also for an unchanged import, from the stored fields) and from direct `prep_lf_data()` / `prep_wf_data()` calls. A direct call names fleets by number and gives the ways out as its own arguments.
- One helper computes it from the prepared fields for both routes. A list whose switch is set to the Dirichlet-multinomial by hand and passed straight to `opal_obj()` is not checked. The data list has no new field.
- Help for `weights()`, `prep_lf_data()` and `prep_wf_data()`; CONFIG-SPEC section 9.

## Numerical impact

None. For Dirichlet-multinomial models that get the message (`io_yft_obs` with the default configuration, and an imported Opakapaka model), the engine inputs, objective and gradient are identical to `dev`.

## Verification

R 4.6.2, at the head 21607e32 on `dev` 1e212697.

- Full test suite (`NOT_CRAN=true`): 15,303 expectations passed, 0 failed, 29 skipped, 9 of them the comparisons with opal 0.2.1 (#307), which need that version installed.
- R CMD check without tests, manual and vignettes: 0 errors, 0 warnings, and the 2 NOTEs of `dev`.
- With the extended tests on, at 15c67344 (one commit earlier, on `dev` 2156b980): `test-opal-setup.R` (769 passed, 1 skipped) and `test-opal-legacy.R` (945 passed), 0 failed.
- Opakapaka import: following the message (`var_adjust` 1 and the printed call) the fit converges with theta estimated for both fleets (fixed at 0.1 before).
- `test-spec-369-dm-rounding.R`: 24 tests written from the specification without the code. One expectation changed: a left-out sample alone no longer expects "narrow" or "combine".
- New tests in `test-setup-start-messages.R`: by fleet for both triggers, one of several fleets, the silent cases (exactly 5%, multinomial, Dirichlet, unused fleet, whole fish), `addtocomp`, the direct LF and WF calls, the message's three cases, the cap, an unchanged import, an import without `lf_n_fi` / `wf_n_fi`, missing or mismatched fields, and the printed calls.
- Four matched texts in two existing tests changed from the old wording ("integerization") to the new one.

Data checked on the package's own preparation: `io_yft_obs` flags 10 of 16 fishing fleets (median share lost 6% to 40%); `opaka_lf` and `wcpo_bet_wf` none; `wcpo_bet_lf` fishery 9 (one of 88 samples left out).

## NEWS

- With the Dirichlet-multinomial, opal now says for which fleets rounding to whole counts noticeably changes the composition samples (more than 5% of the median sample in emptied bins, or samples left out), and how to avoid it. No result changes (#369).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JqmnMX5ckE6WEs1Fo
