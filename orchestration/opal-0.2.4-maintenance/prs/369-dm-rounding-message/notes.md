# dm-rounding-message (worker D)

* Issue #369. Branch: 369-dm-rounding-message, rebased on upstream/dev 3c0a5322 (354 merged) by the orchestrator. Head: 80fb4402 (pushed).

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

## Rulings on the open questions (commit 80fb4402)
1. The message says only what applies (too narrow and combine bins only with a fleet above 5%; left-out sentence only with a left-out sample). The per-fleet item no longer repeats "size rounds to 0".
2. The first way out names the cap where set: n_cap from the likelihood table of the named fleets, lf_cap / wf_cap on a direct call. For an unchanged import the stored fields may have been capped before import and the tables do not say, so the cap is always named there.
3. lambda = 0 with use = TRUE: unchanged.

* Spec test changed for ruling 1 (it is newer than the test): "a sample left out alone ..." expected "narrow" and "combine"; it now expects neither, and "left out of the fit", var_adjust and multinomial.
* My own tests: two expected strings lost ", size rounds to 0"; two new tests (the three cases; the cap).
* #<n> replaced by #369 (pr-draft.md, CONFIG-SPEC row, which cited #347). My tests had no issue references.
* by-fleet.R: a warning at its top not to use its figures.
* After the rulings: setup-start-messages 37, spec-369 24, setup-catalogue 4, 0 failures. Against the previous R code 4 and 1 of them fail. Full suite and R CMD check not rerun (they were run on c1edd5a0). Identity with 3c0a5322 rechecked.

## Opus review (review.md, review-triage.md): commit 15c67344 on tmp-369-review-fixes (base 2156b980)
1. Blocking: fallbacks split(n, fishery) and floor(n + .5) as opal_model(); schemes used only if rebin_s, scheme and nbins_i all exist, else minbin/maxbin; length checks and a tryCatch: no message, never an error. removal_switch_f missing is read as "none removed" (not "no message"), because a direct prep_wf_data() list has none. switch, obs_flat, obs_ints, n_f, fishery_f, minbin/maxbin have no fallback in the model: no message.
2. theta: fixed or not is read from the engine map (inputs$map), per fleet; the printed parameter_values() call names the fixed, affected fleets as targets (without target it would also free theta of a fleet with no compositions, unidentified). Direct call: "do not fix log_lf_tau in the map". Opakapaka: after var_adjust = 1 and the call, opal_fit converges (code 0), theta 774 and 50 from a fixed 0.1.
3. weights(cfg, "length_composition", distribution = "multinomial").
4. "bins of the composition data". Help: "can narrow".
* Nits: "can be too narrow"; plain numbers; the unused `fisheries` filter removed (removal_switch_f, which the likelihood reads, covers it), so the adapter silences prep by the option and reports once; the 1e-10 floor became pmax(, 0) (tested: a stored addtocomp above what was added). Each of removal filter, 5% margin, pmax, stored cap, tryCatch, n_fi fallback and theta map fails a test when removed.
* Existing tests of mine: expected strings follow the new wording.
* Engine inputs, objective, gradient identical() to 2156b980. The changes are to the message code only (the check, its text, and how the adapter calls it).
* Note for the port to main: the direct text is the only one there.

## Fix check (commit 21607e32; tmp-369-review-fixes rebased on upstream/dev 1e212697, no conflicts)
* A: a direct call says "estimate log_lf_tau only for fisheries with samples (NA in the map for the others)".
* B: the comment above .opal_dm_rounding_message() and the PR text say when a printed call stops. No code change.
* C: one new test (quote in a fleet name, one free fleet); it fails with plain quotes and with all affected fleets as target.
* D: CONFIG-SPEC row says the bins the likelihood reads. E: "can be too narrow". F: "cfg <- ...".
* List: "Affected (median sample size, median share of fish lost): name (5, 11%)"; left-out samples in words; the share legend only if a share is shown.
* Spec tests (test-spec-369-dm-rounding.R): no match needed changing. My own tests: matched strings follow the new list, calls and direct advice; the printed-call tests take the assigned cfg.
* Tests on 21607e32: see pr-draft.md. Full suite and R CMD check not rerun there.

## Gemini review and the quarter rule (branch tmp-369-gemini-fixes, base b2fa93c0)

Each finding was reproduced on 1ce4461f before it was fixed (5 and 7-9 are text or test matters).

| Finding | Reproduced | Fix |
| --- | --- | --- |
| 1 theta call | yes: rows absent -> opal_verb_unknown_parameter; partly absent -> f2 silently skipped; shared -> opal_setup_share_conflict | weights(target = named, distribution = DM, var_adjust = 1, n_cap = NA) first, which adds missing rows; parameter_values() on the named fleets and every fleet sharing their theta |
| 2 short removal_switch_f | yes: no message; split() warning | NA flag = not removed |
| 3 n_lf = 0 | yes | no message unless n_lf / n_wf > 0 |
| 4 import without log_wf_tau | yes: no theta advice | estimated only where the parameter exists and the map does not fix it |
| 5.1, 5.2 | text | sentence in the comment and CONFIG-SPEC; tolerance stated |
| 6 two digits | yes: "5%" for 5.04% | three digits |
| 7 skip_on_cran | - | removed from the import tests |
| 8, 9 | text | "fitted fisheries with samples"; bins wording |

* Found while testing: var_adjust divides the sample size, so sizes are scaled down where var_adjust > 1 (or a cap is set).
* A cap in the table is one value per component: the message then prints a first call that removes it for all fleets.
* A default configuration has no weight grid on this engine, so weight compositions are tested on the legacy preset only.
* Quarter rule (decision of the user, 2026-12-23): count rule, constant .opal_dm_rounding_samples <- 0.25.
* Rules compared (1ce4461f code against the new): io_yft_obs: the quarter rule also names fishing_gi_4 (46% of 52 samples lose more than 5%); all others equal. opaka_lf, wcpo_bet_wf: none under both. wcpo_bet_lf: fishery 9 for its left-out sample under both. Opakapaka import: fleet_1 and fleet_3 under both.
* Engine inputs, objective and gradient identical() to b2fa93c0 (io_yft_obs default, Opakapaka DM import). The fit after the printed calls converges (theta 774, 50).
* Mutations: each of theta sharers, missing-row sizes, sizes call, cap line, NA flags, n_ condition, missing parameter, three digits, left-out excluded, the fraction, >=, the 1e-8 tolerance fails a test when undone.

## Fix check of a175fbee (fix-check-triage.md)

* A: sizes call only where var_adjust is not 1 or a theta row is missing; cap call only where the table's cap holds a named fleet's size below the fish measured (pmax(n, n * var_adjust) >= cap). n_cap = NA dropped from the sizes call (redundant). Imports are told to correct the counts in cfg$data$compositions first. New tests with counts divided by 50 and with lf_cap = 5 before prep_lf_data(), compared with the fish measured.
* B, C: comments on the calls. D: "run both" / "run all, in order". F: rewrapped.
* Mutations not caught before: `any(capped)` is no longer part of the condition for the sizes call (it now only words the combine-bins note and the direct call); the `group == "all"` filter was removed (groups other than "all" are refused at this stage).
* Tests: setup-start-messages 57 (400), spec-369 24 (133), opal-legacy 57 (963, 1 skip), catalogue 4 (12); 0 failed. roxygenise: no change. Against a175fbee's R code 6 of the new test file's tests fail.
