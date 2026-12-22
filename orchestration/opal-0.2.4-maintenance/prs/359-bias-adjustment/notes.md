# PR C notes: `359-bias-adjustment`

Base: upstream `dev` b69f483b (PR #354 not merged when #368 was started).
Head: a5401d4a. Commits: a516c532 (#359), a5401d4a (#368).

## What changed
* `R/bias-adjustment.R` (new, #359), `R/composition-no-catch.R` (new, #368).
* Small edits: `R/opal-fit.R` (one wrapper), `R/opal-mcmc.R` (one warning, one muffle), `R/opal-multistart.R` (warn once, muffle per start), `R/opal-setup.R` (two diagnostics entries), `R/opal-lifecycle.R` (`.opal_kkt_active()` shared with `opal_check()`), `dev/CONFIG-SPEC.md`, `_pkgdown.yml`, catalogue test.
* `man/` regenerated; many pages only gain `@family` cross-references.

## Decisions
See `design.md` and `design-accepted.md`. Added in the code:
* `opal_bias_adjust()` provenance: `n_refits`, `max_change`, `tolerance_met`; `se_y`, `ramp` etc. are those the last refit's values came from.
* A refit without valid SEs stops the loop with `max_change` NA.
* Default `max_refits = 5L` is set only in the signature of `opal_bias_adjust()`. The user decides 1 or 5. A change also touches the help text.
* #368 samples the likelihood does not use (removed fleet, n = 0, lambda 0) are not listed. Catch before `first_yr_catch` counts as no catch, as in the engine.

## Verification (R 4.6.2)
* Full suite: 13,808 pass, 0 fail, 0 errors, 21 skips (env-gated). Run before the two commits were split; the split moved #368 into its own file and two rows within CONFIG-SPEC and the catalogue test. The three affected test files were rerun afterwards: 84, 20, 12 pass.
* New tests against `dev` sources: 7 failures and 11 errors (bias), 11 failures and 1 error (composition). The expectations that pass there are negative controls.
* R CMD check: `_R_CHECK_FORCE_SUGGESTS_=false`, `--no-manual --ignore-vignettes`: 0 errors, 0 warnings, 2 notes (the worktree's hidden `.git` file; existing `head`/`tail` imports). Tests in the check: 13,725 pass, 0 fail, 24 skips.
* Acceptance, io-yft (issue model: `opal_config(io_yft_obs, ...)` as in the study's `00-setup.R`): B0 2,459,750 -> 2,276,658 (one refit), 2,277,165 (settled).

## Refit table scripts
`/tmp/claude-0/s/191430816612/scratchpad/c/`: `refit-opaka.R`, `refit-io-yft-issue-model.R`, `refit-io-yft-C2.R` (logs `m4.log`, `m3.log`, `m2.log`). Run with `source env.sh; Rscript --no-init-file <script>`. They now pass `max_refits = 1` to keep one refit per step. The settled C2 and issue-model ramp values came from the earlier one-refit code.

## Tests and vignettes that now warn
* `test-converged-at-bounds.R`: three `opal_mcmc()` calls on the opakapaka ramp raise `bias_adjust_below_one`. Not changed.
* No vignette renders a warning (`warning: false` everywhere). `io-yft-new-interface.qmd` will show the new setup message.

## Conflicts (`git merge-tree`)
no conflicts with `337-followup` 05256d34, `347-setup-start-messages` df3bee12, `350-attach-retry` f8adf92b, `356-recruitment-deviations` ed97863a, `357-raw-inputs-osa-include` a4654576.

## Follow-ups and open questions
* After #354 merges: `.opal_step_label()` can replace the local step label in `R/composition-no-catch.R`.
* `max_refits` default (user).
* `opal_mcmc()` does not raise `composition_no_catch`.
* Initial deviations under `form = "ramp"` get per-age values, not an extrapolated ramp.
* Shared deviation levels: the formula is not exact (documented).

## Fix round after the spec tests (2026-12-22)

* Head aba5b31d, on 255c6fbb (`tmp-359-reconcile`); `359-bias-adjustment` fast-forwarded and pushed. This replaces the head and test counts above.
* Bug 1: `.opal_composition_samples()` (`R/composition-no-catch.R`) reads the fields `opal_model()` reads: `n_lf`/`n_wf`, `_fishery_f`, `_n_f`, `_year_fi`, `_n_fi`, `_n_int_fi`; flat `_year` and `_n` only when a list is absent; `floor(n + 0.5)` without `_n_int_fi` (the flat `_n_int` is no longer read). Exact name matching, as `$` would partial-match `lf_n` or `lf_year`.
* Bug 2: `opal_bias_adjust()` lets the first `composition_no_catch` through and muffles the rest.
* Also: one test of the year indexing (fails at 255c6fbb) and the `composition_no_catch` row of CONFIG-SPEC.
* Checks at aba5b31d are in `pr-draft.md`. Full suite not run at this commit (left to the review).
* Scripts in the scratchpad `c/`: `t.R` (test files), `tbase.R` (against `dev`), `n69.R` (io_yft count).

## Review fixes (2026-12-22)

* 5ed4c82c on `tmp-359-review-fixes` (from aba5b31d). The PR branch is not moved.
* S1 `.opal_bias_refit_args()`, `.opal_bias_gradient_tolerance()`; S3 `.opal_bias_check_prior()` (class `bias_adjust_prior`; a prior with lambda 0 is refused too, as the ruling says any prior); S2, N2 in place; N1, N3 in the help.
* New tests: `tests/testthat/test-bias-adjustment-defaults.R`.
* N3 script: scratchpad `c/n3.R`; help example check: `c/ex.R`; run against aba5b31d: `c/taba.R` with `c/base-aba/`.
* Open: the `opal_setup()` message still names `opal_bias_adjust()` when a lambda or prior would make it refuse. Corrected formula for lambda L and shared deviations: leftover, user decides.

## Gemini review fixes (2026-12-22)

* 83a30aec on `tmp-359-gemini-fixes` (c6fe6d5f rebased on dev 0163d856, then two commits). The PR branch is not moved.
* Refusal of shared deviations (open with the user): one line in `.opal_bias_refusals()` (`R/bias-adjustment.R`), e.g. `if (anyDuplicated(stats::na.omit(as.integer(x$map[[block$parameter]])))) found <- c(found, sprintf("`%s` has shared deviations", block$parameter))`. It also silences the setup message. The default of `max_refits` is only in the signature of `opal_bias_adjust()`.
* N6 `$` matching: changed, but no behaviour differed (`first_yr` absent partial-matches `first_yr_catch`, which also gives 1), so no test.
* With `verbose >= 1` the refits of `opal_bias_adjust()` now print "check not run", and `check_args = list(stop_on_failure = TRUE)` stops on the last refit only.
* Scripts in the scratchpad `c/`: `gem/repro*.R` (reproductions), `gem/q3.R` (one check against one per refit), `time.R`, `tnew.R` with `base-new/` (new tests at c6fe6d5f).

## Fix check 2, G1-G7 (2026-12-22)

* 8f0ec052 on `tmp-359-gemini-fixes`, one commit on 83a30aec. The PR branch is not moved.
* G6: the refits no longer print "check not run" when the check runs at the end (supersedes the line above).
* G2: the CONFIG-SPEC edits reported for 83a30aec never ran: they were in one command with an `rm -rf` that a safety check refused, and the re-issued command left them out. Added now. The round-4 report also said an unknown `check_args` name stopped before any refit; it did not until this commit.
* G4: `.opal_check_thresholds()` and `.opal_diagnose_tolerances()` hold opal_check()'s rules. The second has #347's name and body; merging #347 leaves one trivial conflict (take theirs).

## One refit by default; shared deviations refused (2026-12-22)

* f0b08de1 and fdf7c1e6 on `tmp-359-gemini-fixes`, on 43feb98a. Both former open questions (default of `max_refits`, shared deviations) are decided by the user; earlier lines saying they are open are superseded.
* The single-refit note has its own id, `bias_adjust_approximate`; `bias_adjust_tolerance` stays for max_refits > 1 and max_change NA.
* Random effects with b = 1 are not suggested for shared deviations: with m copies the prior acts as N(0, sigma_R^2 / m) on the deviation, so 1 overcorrects (b = 1/m would match). The `bias_adjust_below_one` and `bias_adjust_random` messages still say integrated deviations need 1, which is not exact for shared ones.

## S4, S5, H2, H3 (2026-12-22)

* 7a2cf362 on `tmp-359-gemini-fixes`, on 5272f824. The warning compares with 1/m. The full-suite line in pr-draft.md is left for the orchestrator (running at 5272f824).
