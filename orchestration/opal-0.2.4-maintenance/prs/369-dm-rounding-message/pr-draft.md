# Say when Dirichlet-multinomial rounding changes small composition samples

Closes #369

opal fits the Dirichlet-multinomial to whole-number counts. For small or scaled-down samples the tails round to 0, so the fitted distribution is too narrow. A sample whose size rounds to 0 is left out. Until now only the second was reported, and only as a count. This PR says it where it matters. No result changes.

## Changes

- One message (`opal_setup_dm_integerization`) per composition component and call, when the Dirichlet-multinomial is used and, for a fitted fleet:
  - the median over its samples of the share of a sample in bins that hold fish before rounding and none after it is above 5%, or
  - a sample is left out because its size rounds to 0.
- The bins are those the likelihood reads. "Hold fish" is before `addtocomp`. The median sample size is the effective size (after `var_adjust` and the cap) before rounding, over all the fleet's samples.
- It names the affected fleets, says only what applies to them, and gives the ways out. With no fleet above 5% it does not say that the distribution is too narrow and does not suggest combining bins. With no sample left out it does not mention any. The first way out names the cap (`n_cap`, `lf_cap`, `wf_cap`) where one is set, or may have been applied to the stored fields of an import. It replaces the count of left-out samples.
- It comes from `opal_setup()` (also for an unchanged import, from the stored fields) and from direct `prep_lf_data()` / `prep_wf_data()` calls. A direct call names fleets by number and gives the ways out as its own arguments.
- One helper computes it from the prepared fields on every route. The data list has no new field.
- Help for `weights()`, `prep_lf_data()` and `prep_wf_data()`; CONFIG-SPEC section 9.

## Numerical impact

None. For Dirichlet-multinomial models that get the message (`io_yft_obs` with the default configuration, and an imported Opakapaka model), the engine inputs, objective and gradient are identical to the base (3c0a5322).

## Verification

Full suite on c1edd5a0 (before the rebase onto 3c0a5322 and the last commit), one process per test file: 92 files, 1341 tests, 0 failures, 0 errors, 21 skips (the tests' own conditions). R CMD check of the same commit without tests, manual and vignettes: 0 errors, 0 warnings, 2 NOTEs (hidden `.git` of the checkout; `head`/`tail` not imported). On 80fb4402: `test-setup-start-messages.R` 37 tests, `test-spec-369-dm-rounding.R` 24, `test-opal-setup-catalogue.R` 4, all passing.

- `test-spec-369-dm-rounding.R`: 24 tests written from the specification without the code. One expectation changed: a left-out sample alone no longer expects "narrow" or "combine".
- New tests in `test-setup-start-messages.R`: by fleet for both triggers, one of several fleets, the silent cases (exactly 5%, multinomial, Dirichlet, unused fleet, whole fish), `addtocomp`, the direct LF and WF calls, the message's three cases, the cap, and an unchanged import.
- Four matched texts in two existing tests changed from the old wording ("integerization") to the new one.

Data checked on the package's own preparation: `io_yft_obs` flags 10 of 16 fishing fleets (median share lost 6% to 40%); `opaka_lf` and `wcpo_bet_wf` none; `wcpo_bet_lf` fishery 9 (one of 88 samples left out).

## NEWS

- With the Dirichlet-multinomial, opal now says for which fleets rounding to whole counts noticeably changes the composition samples (more than 5% of the median sample in emptied bins, or samples left out), and how to avoid it. No result changes (#369).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JqmnMX5ckE6WEs1Fo
