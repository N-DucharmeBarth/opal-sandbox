# dm-rounding-message (worker D)

* Base: ad91297e (PR 354). Branch: tmp-dm-rounding-message. Head: c1edd5a0. Final branch name waits for the issue number; `<n>` is in pr-draft.md.
* CONFIG-SPEC row cites #347 (no issue number yet for the new one).

## What changed
* `R/composition-schemes.R`: `.opal_dm_rounding()` (the check) and `.opal_dm_rounding_message()`; prep calls the latter.
* `R/opal-legacy.R`: the adapter silences the prep calls (option `opal.dm_report_fisheries = integer(0)`) and reports from its final data list, so recomputed and stored fields use one route.
* Help in weights(), prep_lf_data(), prep_wf_data(); CONFIG-SPEC 9.

## Existing tests: matched text only (test-setup-start-messages.R)
* "the integerisation message is the Dirichlet-multinomial's": "integerization" -> "Dirichlet-multinomial rounding"; "Dirichlet-multinomial integerization skipped" -> "Dirichlet-multinomial rounding".
* "... leaves out fleets that are not fitted (S4)": two "integerization" -> "Dirichlet-multinomial rounding".

## Brief item 7
The code already did all three (likelihood's bins; before addtocomp; median effective n over all read samples, median share without left-out ones). No change.

## Verification
* 92 files, 1341 tests, 0 failed, 0 errors, 21 skipped, 13912 expectations, 32 warnings (not compared with the base).
* R CMD check (--no-tests --no-manual --ignore-vignettes): 2 NOTEs.
* 6 new tests fail on ad91297e. Mutations: no addtocomp subtraction fails 1 test; >= 5% fails 2.
* Engine inputs, objective, gradient identical() to ad91297e: io_yft_obs default config; Opakapaka DM import (and its direct prep).

## Measurements (model bins, addtocomp removed)
| Data | Flagged | Figures |
| --- | --- | --- |
| io_yft_obs (default config) | 10 of 16 fishing fleets; llcpue not | hd_1 11%, ll_1-4 40%, other_4 26%, bb_1 6%, ps_1 40%, ps_2 29%, ps_4 36% |
| opaka_lf | none | 0.13%, 0.91% |
| wcpo_bet_lf | fishery 9 | 1 of 88 left out (0.23%) ; others <= 0.03% |
| wcpo_bet_wf | none | <= 0.82% |
| NP swordfish O1 | 4, 6, 7, 20 | 57%, 42%, 7.4%, 35%; median n 9.9, 11.2, 28.7, 11; others 0.7-1.7% |

Difference from the brief (NP swordfish 9-58% and 2.0-3.1%): by-fleet.R read obs_flat with addtocomp 0.001 still in it, so empty bins counted as holding fish.

## merge-tree
* clean: 337-followup, 347-setup-start-messages, 350-attach-retry, 356-recruitment-deviations.
* 357-raw-inputs-osa-include: dev/CONFIG-SPEC.md; 359-bias-adjustment: R/opal-validation.R. Both also conflict with ad91297e alone.

## Open questions (rules kept as written)
1. wcpo_bet_lf fishery 9: one sample of 0.23 fish out of 88 is left out, share lost is negligible, but the message still says the fitted distribution is too narrow "where bins that hold fish round to 0" and offers ways out; "combine bins" does not help a left-out sample.
2. A fleet with lambda = 0 (use = TRUE) still gets the message (as before, PR 354's "fitted").
3. n_cap / lf_cap also scales samples down; the three ways out do not mention it.
