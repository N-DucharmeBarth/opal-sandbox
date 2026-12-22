# Open items across all work streams

One list, so nothing depends on a session's memory. Checked at every merge and at the start of each wave. Remove a line only when its "done when" holds. Last audit: 2026-12-22.

| Item | Where it is now | Done when | Owner |
| --- | --- | --- | --- |
| DESIGN.md amendments and wave 3 proposals | opal PR 367 | merged | user |
| Records only on job, worker and reviewer branches | sandbox PR 38 (`claude/records-to-main`) | PR merged; 0.2.4 and 1b records follow at their wave ends | user merges |
| Gemini fixes on PRs 353, 354, 355 | `prs/*/gemini-triage.md`; `tmp-35x-gemini-fixes` | fix-checked, branches moved, merged | orchestrator, then user merges |
| Fork branch deletion (59) | `fork-archive/delete-tmp-branches.sh` | script run as N-DucharmeBarth | user |
| Remaining fork `tmp-*` branches | fork | deleted after PRs 353-355 merge | user |
| Wave 3 clean-up: workflow re-evaluation, project README, status update | not started | sent to the user | orchestrator |
| Benchmark baseline refresh | not started | decided and, if needed, run | orchestrator proposes |
| #320 gaps and remaining part 1 findings as 1a wave issues | `replication/summary.md`, `handover-review/report-part1.md` | posted or marked as covered | orchestrator |
| #338 port to `main` | on `dev` through PR 346 | released in 0.2.4 | 0.2.4 orchestrator |
| #303 text quotes 0.06 s per ADREPORTed value; measured: fixed 10-17 s re-tape plus about 2 ms per value | found by the #296 check | comment posted on #303 | orchestrator drafts, user posts |
| #368: warning for composition samples without catch | issue posted | in 0.2.4 | 0.2.4 orchestrator |
| CONFIG-SPEC.md: 10 gaps between decisions and text | `prs/design-wave-3/config-spec-gaps.md` | each row fixed where it says; a docs PR for the rest once PRs 353 and 354 are merged | orchestrator |
| #340 dates: starts 19 Feb, but its reference fits must exist before the old engine goes (#309, 15-22 Feb) | `schedule/dates.tsv` | dates changed on the board | orchestrator, user runs |
| #364: the multinomial saving does not come from skipping zero cells (0.2.0 adds a constant to the data, so no cell is zero) | `issue-draft-comment-364.md` on `claude/opal-stage-1b-orchestrator` | comment posted | user |
| Engine report and shared document repeat the #364 attribution | `engine-study-plan.md`, Claude Doc | both corrected | orchestrator |
| Double-normal joiners: note in the documentation that the age-based curve depends slightly on the step length (up to 0.0016) | decided 2026-12-22 | in CONFIG-SPEC section 10 (docs PR after PRs 353 and 354), DESIGN section 11 and the help page; looked at in stage 5 | orchestrator |
| #351: the posted comment recommends the rejected bound | `orchestration/opal-stage-1b/issue-draft-comment-351.md` on `claude/opal-stage-1b-orchestrator` | correction posted, together with the #364 one | user |
| Dirichlet-multinomial rounds data to whole fish: narrows the length data of small samples (rounded over unrounded SD, median sample: `io_yft_obs` 0.89, EPO bigeye 0.84, swordfish 0.90; others 0.97-1.00), and it is the default preset's likelihood today | `issue-draft-dm-rounding.md` on `claude/opal-stage-1b-orchestrator`; ENGINE-SPEC 13.2, DESIGN section 11 | user decides: unrounded data in stage 1b; a message now, and in which release; a note in the `io_yft_obs` articles | user |
| Prior of a shared value counted once per element (SD 2 acts like 1.2 or 1.0) | ENGINE-SPEC 13.2, DESIGN section 11 | user decides, before #300 | user |
| Questions from the Gemini reviews: stored selectivity versions across stages 5 and 11a; survival deviations by age and step; `years` under per-year deviations; a catalogue of fit-time conditions | `prs/*/gemini-review.md`, design questions | answered in ENGINE-SPEC, #361 or an issue | 1b orchestrator |
| Age selectivity is `A50` in `summary(cfg)` and `l50` in fit outputs | Gemini, PR 353 | one name chosen, with #348 | user decides |
| Workflow rules to add to ORCHESTRATION.md: decisions one at a time with a short summary first; correctness before speed in the reviewer prompt; a decision is recorded only after the user has made it | STATUS, 2026-12-22 | in the next sandbox PR | orchestrator |
| Penalty for infeasible catch adds the fleets' rates, so it charges catch that can be taken; it can set the lower limit of B0 in profiles and MCMC, in 0.2.x too (`opal_baseline`, log B0 -0.05: largest rate at age 0.49, penalty 109) | `prs/296-engine-spec/review-2.md` B1 on `claude/opal-stage-1b-orchestrator` | user decides for stage 1b (recommended: read the largest rate at age); then whether 0.2.x warns or changes | user |
| `inst/extdata/assessment_example.rds` stores OSA results with the old `include` flag (#349); nothing reads it | not refreshed in 0.2.4 | regenerated with `data-raw/generate-assessment-example.R`, at the latest with the v7 rebuild (#309) | stage 1b orchestrator |
| `simulate()` ignores lambdas and penalties: with `lambdas$rec = 0.25` recruitment deviations are drawn with half the SD the objective implies. Also: random deviations that share a map level are drawn separately; a prior in `data$priors` on a random block makes it fail | documented in the #356 PR | decided with `opal_simulate()` (#363); recommended: a warning, as `opal_osa()` gives | user, with #363 |
| Methot-Taylor bias adjustment assumes a recruitment lambda of 1 and one deviation per step. `opal_bias_adjust()` refuses other lambdas (B0 would be off by 4-5% on Opakapaka) but refuses shared deviations since 2026-12-22 (B0 6.2% high for pairs under the model's own prior; the 1.8% quoted earlier assumed the full recruitment SD) | `review.md` S3 and N3, `review-triage.md`, `prs/359-bias-adjustment/` on `claude/opal-0.2.4-orchestrator` | user decides: refuse shared deviations too until the reviewer's corrected formula is tested (correctness rule), and whether to add that formula later (#361) | user |
| Stray comma, shared engine document, intro | Claude Doc | fixed | user or orchestrator |
| CLAUDE.md snapshot note for DESIGN.md | CLAUDE.md says last refreshed 2026-12-10 | refreshed after the DESIGN PR | orchestrator |
* #303 needs a comment (user posts; draft to write): `vulnerable_biomass` for a fleet has no defined time in stage 1b, so it stays a stage message; for an index it works. ENGINE-SPEC R45, Gemini S5 of 2026-12-22.
* CONFIG-SPEC docs PR: do not edit the `share` passage of section 5.9, the #296 branch corrects it.
* Stage 1b, #300 (from #356): recomputing the compositions of an imported Dirichlet-multinomial model from unchanged tables can round a half-integer sample size the other way (io_yft: 15 of 1114 samples, objective 35083.96 to 35136.90). In dev, not in a release; the multinomial is unaffected. Goes away for the default preset if the data are fitted unrounded (decision 1 of 2026-12-22, open); otherwise needs a fix or an issue.
* CONFIG-SPEC section 9: the ids of `opal_check()` and other lifecycle conditions have no catalogue (Gemini on #356). Add with the CONFIG-SPEC docs PR (config-spec-gaps.md).
* Stage 5: `simulate()` draws random deviations independently; correlated deviations with fixed elements need conditional draws (Gemini on #356).
* ORCHESTRATION.md (next sandbox PR): worker and reviewer prompts check that borrowed code, equations and design ideas are credited (user, 2026-12-22; rule in opal's CONTRIBUTING).
* Credit audit of existing opal code and docs: which functions came from SS3, MULTIFAN-CL, papers or other packages without a citation (user rule of 2026-12-22). Dirichlet-multinomial: cite Thorson et al. and SS3.
* Residuals of random-effect fits with the Dirichlet-multinomial: in a stand-alone test with opal's density and settings (`oneStepGeneric`, range 0 to Inf) and WHOLE counts, the last bin with fish of every sample gives a non-finite residual, while opal's exact residuals for fixed-effect fits are finite there. Not caused by rounding. Reproduce with `opal_osa()` on a random-effect fit, then an issue (#312 or 0.2.x).
* With #361: the return shape of `methot_taylor_ramp()` once deviations are a linear map (Gemini on #359, question 2).
* SS3 converter and its guide: say that opal's Dirichlet-multinomial adds the constant to the predictions only, where SS3 adds addtocomp to the data too, so a comparison with an SS3 model that uses a large addtocomp differs (user, 2026-12-22).
* #361 must include: the bias adjustment of deviations shared by several steps, derived and tested (0.2.4 refuses them; user, 2026-12-22).
* 0.2.x: the infeasible-catch penalty adds the fleets' rates and can set the lower limit of B0 in profiles and MCMC (WCPO bigeye). A sentence in the help of opal_profile() and opal_mcmc() for 0.2.4 or later; the engine changes in stage 1b.
