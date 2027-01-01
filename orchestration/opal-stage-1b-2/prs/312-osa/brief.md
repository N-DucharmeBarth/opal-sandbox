# #312, first part (with #415): residuals on the new engine

Started early, decided by the project lead on 2027-01-01. Orchestrator: session_01DnfY2KUwgJr7JGMH87kaQa.

**Goal.** `opal_osa()`, `plot_osa_residuals()` and `plot_osa_sdnr()` work on a fit of the new engine. The calculations are in since #300 (`.opal_index_residuals()`, the composition residuals, one-step predictions): this is the function for users, with its table, messages, time and help. The rest of #312 (mean size, `opal_msy()`, `plot_prior_posterior()`, selectivity messages #390) follows after #311's tables; do not start it.

**Read:** `CLAUDE.md`, `opal-patches/ORCHESTRATION.md`; here `OPEN-ITEMS.md` (every line with #312, #415, #403), `prs/issue-comments/312.md`; of #300: `orchestration/opal-stage-1b/prs/300-likelihoods/` (`design.md` sections on residuals, its table of messages, `notes.md`, the reviews); the issues in `orchestration/opal-milestone-1/handover-review/stage-1b-issues.md`, live text with comments from the CI monitor session_01DnfY2KB9boEqVvwdadVyGp (read only). In opal: `dev/DESIGN.md` 2, 5 to 7, `dev/ENGINE-SPEC.md` R7, R54 to R56 and the lines on residuals, `opal_osa()` of today with help and tests.

**Decided already:** all residuals are calculated by default and exactly; the expected time is shown before the long part; whole fish for counts; samples below one fish have no residual and a reason; what is left out has a row with its reason.

**To settle here**, from the reviews: (1) opal averages over catchability without a prior (#444, fork `tmp-444-average-catchability`): the first observation of each q only informs q; leave it out with its own reason and keep it for those after it. (2) Every model made for residuals goes through `.opal_with_tape_settings()`. (3) Composition residuals with random effects that are wrong when two values of the effects fit about equally well: look at models with several deviations, try a second start as a check of large residuals, report how often it matters and what it costs. **Statistical correctness before speed:** a residual that may be wrong is not shown as if it were right.

**Base:** `dev` 09672bb7 with `302-catchability-unit` (1c0b6fcf); (1) on top when #444 has its fixes. Code on `tmp-312-osa` in the fork. The gate changes in other open branches too: keep to your rows.

**First, before code:** at most 15 lines: the table (columns), what calculation is used when, expected times for Opakapaka, IO yellowfin and WCPO bigeye with and without random effects, and what needs a decision of the project lead, as options with a recommendation. Then go on; what waits for an answer is marked *(proposed)*.

**Standards:** residuals against 0.2.0's `opal_osa()` where the rules are the same, against calculations by hand where they are not, and on simulated data: standard normal when the model is true (several hundred data sets of a small model, in the background and outside the package's tests). Tests of about a minute per file; `test-osa-random-effects.R` takes 377 s in the CI: do not add another of that kind. Whole suite from the results, R CMD check. Notes, draft, walk-through in plain words with a picture here on your own branch `claude/opal-312-osa`. No other agents. Messages: few, short, final.
