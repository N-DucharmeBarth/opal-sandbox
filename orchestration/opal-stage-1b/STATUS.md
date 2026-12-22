# opal stage 1b planning: status

Plan: `README.md`. Branch `claude/opal-stage-1b-orchestrator`.

## Log
* 2026-12-15: started. Read CLAUDE.md, ORCHESTRATION.md, devlog (12-10 to 12-15), DESIGN.md (dev 549945f), CONFIG-SPEC §5.12-5.13, §9.5, §10, App. A, milestone 1 README/STATUS/gap-routing/cleanup-backlog/reservations/config-gaps, #281 draft, project-board scripts.
* 2026-12-15: gh api to upstream refused (403); create_session refused (lineage depth 8). Work from git clone and records; subagents in-process.
* 2026-12-15: scope proposal written (`proposal.md`): 14 items in, 5 moved out (analytic q -> stage 8, saturating DM -> after April, F output options -> stage 3, projections/get_* -> stages 2/3, dispersion rows -> cleanup); decisions B1-B6; prototype P1; 13 new issues + #281. Sent to the user; waiting for approval.
* 2026-12-15: user: assign project-board dates when posting; no objection to the proposal, taken as approval of the scope and B1-B6 recommendations (decision issues let the user overrule). Started P1 prototype (in-process subagent, installs R; writes prototypes/engine-loop/). Wrote spec-outline.md, 14 drafts (3 decisions + S0 + E1-E9 + V1; proposal said 13, miscount), post-stage-1b.sh (milestone due 2027-03-15, Status Todo, Stage 1b, Kind, Start/Target dates; reuses existing titles on re-run); bash -n and fake-gh dry run clean. #243's registry lists splines at stage 5: E9 moves them to 1b. #281 not dated by the script (user had asked to keep it undated on 12-14); optional set-dates command 2027-01-04 to 01-15. Started issue-set review (Sonnet subagent -> review.md).
* 2026-12-15: issue-set review (Sonnet subagent; review.md): 2 blocking, 15 should-fix, 14 nits, 7 DQs. Checked B-1, B-2, S-11, S-12, S-14 against the code/spec: correct. All addressed in the drafts (proposal.md §6 lists the changes): catchability_unit string setting and per-case migration (B-1, S-9, DQ-6); B3 reframed as an internal 0.2.0 view with an off-tape replay (B-2, DQ-2); event order at f = 1; setup$engine_inputs; golden per spec §8.5; E2 owns stage_year_start and stage_vector_basis; S0 settles share and annual-row rules; internal tape builder in E3/E4; E6/E9 fit acceptance on E5; E1 alongside S0 after #243/#245/cleanup (DQ-7); E3 two-partition and #232 tests; E5 harness and 0.2.1-0.2.2 behaviours; E7 all outputs columns; V1 baseline and sandbox pins; script re-run safety, < /dev/null, tr -d '\r'; due 2027-03-19, V1 03-10 to 03-19. Not adopted: DQ-3 (keep splines in 1b, B5; flagged to the user). B1 has a {{P1}} slot to fill from the prototype report before posting.
* 2026-12-15: user: keep E9 (splines) in 1b; date #281 in the plan's window (2027-01-04 to 01-15): added to the script (Stage 1b, Kind work, dates; Status untouched); dry run 74 item-edits.
* 2026-12-15: user: add quarterly dt = 1/4 equivalence test to E3 acceptance (done).
* 2026-12-15: P1 done (report prototypes/engine-loop/report.md; numbers checked against equality.csv, summary.csv): objective identical (0) on 3 bundled models + 2-season variant, same tape and run time, build 5-9x faster on io_yft/bet, per-event comps 1.5-1.7x gr (batched recommended). Findings in B1; E4/E3/S0 updated (batched, accumulators). Drafts final; posting command to the user.
* 2026-12-15: user ran post-stage-1b.sh. Posted in milestone "Stage 1b: new engine" (due 2027-03-19), on project 1 with Stage 1b, Kind, dates; #281 dated 2027-01-04 to 01-15.

## Issues

| Key | Issue | Kind | Depends on | Dates |
|---|---|---|---|---|
| B1 | #293 | decision (engine inputs; 0.2.0 engine frozen until stage 4) | P1 | 12-16 to 12-23 |
| B2 | #294 | decision (catchability_unit) | - | 12-16 to 12-23 |
| B3 | #295 | decision (0.2.0 view for downstream functions) | - | 12-16 to 12-23 |
| S0 | #296 | docs (dev/ENGINE-SPEC.md) | #293-#295 | 01-04 to 01-15 |
| E1 | #297 | form registry | #243, #245, cleanup PR | 01-18 to 01-29 |
| E2 | #298 | setup builds engine inputs | #296, #297 | 02-01 to 02-10 |
| E3 | #299 | engine core (incl. dt = 1/4 test) | #298 | 02-08 to 02-19 |
| E4 | #300 | likelihoods, golden | #299 | 02-17 to 02-26 |
| E5 | #301 | object workflow, adapter off | #300, #281 | 03-01 to 03-10 |
| E6 | #302 | uncentred q | #300 (#301 for fits) | 03-01 to 03-12 |
| E7 | #303 | outputs / ADREPORT | #301 | 03-08 to 03-12 |
| E8 | #304 | length-grid tails | #300 | 03-01 to 03-05 |
| E9 | #305 | cubic-spline selectivity | #297, #300 (#301 for fits) | 03-03 to 03-12 |
| V1 | #306 | validation, docs | #301-#305 | 03-10 to 03-19 |
| - | #281 | phased random effects | #243 | 01-04 to 01-15 |

Next (user): decide #293-#295 (recommendations in the issues). Then a stage 1b implementation orchestrator (ORCHESTRATION.md kickoff) starts S0 and #281, and E1 when milestone 1's #243, #245 and cleanup PR merge. Open for later: next milestone (stages 5-7 for blue shark) scoped before 1b ends (DESIGN §8.3 schedule risk).
* 2026-12-15: user chose #293 option 1, #294 option 1, #295 option 3; plan to finish 1b by end of February (buffer). Wrote drafts 15-20 (N1-N6), recorded decisions in B1-B3, revised S0, E3, E5, E6, V1; revise-stage-1b.sh (due 2027-02-26, new issues, bodies, dates for all incl. #281); bash -n and fake-gh dry run clean. Command given to the user; waiting for N1-N6 numbers.

### Revised schedule (revise-stage-1b.sh)
| Key | Issue | Dates | Depends on |
|---|---|---|---|
| B1-B3 | #293-#295 | 12-16 to 12-24 | (decided; close with S0's PR) |
| S0 | #296 | 12-21 to 01-08 | B1-B3 |
| - | #281 | 12-28 to 01-08 | #243 |
| E1 | #297 | 12-28 to 01-08 | #243, #245, cleanup |
| N1 | #307 | 01-04 to 01-12 | - |
| E2 | #298 | 01-11 to 01-20 | S0, E1 |
| E3 | #299 | 01-18 to 01-29 | E2 |
| E4 | #300 | 01-25 to 02-03 | E3 |
| N2 | #308 | 02-01 to 02-10 | E4, N1 |
| E5 | #301 | 02-01 to 02-10 | E4, #281 |
| E6 | #302 | 02-01 to 02-12 | E4 (E5) |
| E8 | #304 | 02-01 to 02-05 | E4 |
| E9 | #305 | 02-03 to 02-12 | E1, E4 (E5) |
| N5 | #311 | 02-04 to 02-16 | E5, S0 |
| N4 | #310 | 02-08 to 02-15 | E5, N1 |
| E7 | #303 | 02-10 to 02-16 | E5 |
| N6 | #312 | 02-12 to 02-19 | E5, N5 |
| R1 | #314 | 01-11 to 01-20 | #281 (off the critical path) |
| N3 | #309 | 02-17 to 02-23 | E5, N1, N2, N4, N6 |
| V1 | #306 | 02-19 to 02-26 | E5-E9, N3-N6 |
* 2026-12-15: user ran revise-stage-1b.sh: N1 #307, N2 #308, N3 #309, N4 #310, N5 #311, N6 #312; bodies of #293-#296, #299, #301, #302, #306 rewritten; milestone due 2027-02-26; all dates set. Planning job complete; next: an implementation orchestrator (ORCHESTRATION.md kickoff) starts #296, #281, #297 (after milestone 1), #307.
* 2026-12-15: ss3-doc#131 (ADMB -hess_step) evaluated: opal has it since #178 (newton_steps, exact Hessian, bounded). Drafted issue-draft-21 (Newton steps for random-effect models; 1b, after #281, 01-11 to 01-20), #301 acceptance line, #296 line for the DESIGN §11 stock-recruit note (design-note-stock-recruit.md); post-newton-random-effects.sh (dry run clean). Default newton_steps question added to milestone 1 cleanup-backlog.md (1343222 on its branch).
* 2026-12-15: user ran post-newton-random-effects.sh: R1 #314 (Newton steps for random-effect models, Todo, 01-11 to 01-20); #301 and #296 bodies rewritten (Newton acceptance line; DESIGN §11 stock-recruit note via #296).
* 2026-12-15: devlog 2026-12-15-opal-newton-steps-random-effects.md pushed to main. Job complete; session archived at the user's request.

## Restart 2026-12-22 (step 1: specification)

* 2026-12-22: new orchestrator (session_01DnfY2HxAj7oAisPXT19tb8), parent session_01DnfY2KFsN352tQp3kpf3R6. Posting kit for the held 1b batch: `posting-2026-12-22/` (7 issues, 14 comments, one re-runnable script; stub-gh dry run clean). Sent to the parent.
* 2026-12-22: `create_session` is refused at lineage depth 8 (limit 8), so workers and reviewers are in-process subagents. #296 worker started (brief `prs/296-engine-spec/brief.md`; fork branch `296-engine-spec` from b69f483b).
* 2026-12-22: parent added the 2026-12-17 workflow refinements to the kickoff (two-worker tests for #297 and #307, Opus workers for both); in README. #296 is unaffected and its worker continues (Opus: design choices).
* 2026-12-22: user ran `post-1b-batch.sh`: N3 #360, N1 #361, N1b #362, N2 #363, D5 #364, D4 #365, D7 #366; 14 comments posted. Gemini: up to 3 at once, prompts state R 4.6.2 (README).
* 2026-12-22: #296 draft at 8e859753 (6.7k words, 50 rules; pseudocode matches 0.2.0 to 7e-15 on three models). My reading: one finding, R26/R27: the prototype's `hbar = sum_f F_f max_a sel_f` is an upper bound on the largest rate at age, so "exactly 1 when the catch can be taken" is not true for fleets that peak at different ages (blue shark O2, sum F 1.001 with largest rate 0.12, may bind). Opus review started (`review-brief.md`). To do with the fixes: `.Rbuildignore` line for ENGINE-SPEC.
* 2026-12-22: #307 worker (Opus) started, phase 1 design only (`prs/307-reference-harness/brief.md`). #297 waits for #353 and #354 to merge (#354 edits `R/opal-verbs.R`, which the registry work also edits).
* 2026-12-22: told the parent #296 and #307 are in progress (board rule in README).
* 2026-12-22: #296 pre-PR review done (review.md: 2 blocking, 19 should-fix, 10 nits, 3 DQ; pilot: B1 cap bound, B2 observed-side add_to_comp found by running). Fix round with the original worker, including a small experiment on the cap form (largest rate at age against the per-fleet bound). Lead decisions to send after it: cap form, observed-side constant, `share` across versions, samples without catch, fixed/tied deviations, `get_f()`, double-normal joiners owner.
* 2026-12-22: #307 design accepted (design.md section 11; CI job fails rather than skips when 0.2.1 cannot be built). Phase 2 started: worker implements, Sonnet spec-test author on `tmp-307-spec-tests` (`spec-tests-brief.md`). 0.2.1 and dev are bit for bit identical on all four bundled models, report and ADREPORT included.
* 2026-12-22: parent pointed to a second DESIGN list (wave 3 proposals, milestone 1 README). Conflict: R45 ADREPORT cost (0.06 s per value; measured 10-17 s fixed + 2 ms per value; also in #303 text and CONFIG-SPEC App. A). Gap: no engine-readability rule. Both sent to the #296 worker; #297 brief must cite the registry and selectivity entries of that list.
* 2026-12-22: recording rules adopted (README). Sent to the parent for OPEN-ITEMS: double-normal joiners owner; 0.2.x warning for composition samples without catch. #296 fixes go to `tmp-296-review-fixes`.
* 2026-12-22: DESIGN.md update on fork `design-wave-3` (d080cdc8), PR opened by the user next. Checked the #296 draft: section 13.1 and several rules presented proposed items as decided, and 13.2 treated continuous F as an undecided default; the worker marks "(proposed, #n)" as DESIGN does, and 13.2 mirrors the four "Stage 1b specification" questions of DESIGN section 11. No conflict in substance.
* 2026-12-22: #296 fixes at 0c32572b (fork `tmp-296-review-fixes`; 7.9k words). Cap experiment (`prs/296-engine-spec/cap-form/`): age-based form +14.1 / +4.9 / +1.6% tape, per-fleet bound +2.1 / +3.8 / +0.7%; the bound cuts a feasible catch. Eight decisions sent to the parent (`prs/296-engine-spec/lead-decisions.md`); I recommend the age-based cap, the specification holds the bound. Draft correction for #364: `issue-draft-comment-364.md`. Waiting for the worker's last pass (decided against proposed, DESIGN citations), then the fix check by the reviewer.
* 2026-12-22: #307 spec tests written (61; fork `tmp-307-spec-tests` 091e55c). Found before any implementation was read: the input hash of `opal_baseline` and `wcpo_bet` differs between sessions. Ambiguities answered in `prs/307-reference-harness/design-clarifications.md`.
* 2026-12-22: #296 fixes complete at 21ced34a (`tmp-296-review-fixes`; 899 lines, R1-R54); fix check started with the same reviewer. Three small conflicts with `design-wave-3` sent to the parent: `data.table` (DESIGN 5.7) against `data.frame` (R44, recommended); cap factor per step against per removal event (R26, recommended); DESIGN's cap percentages (0.5-2.6%) against measured +2.1 / +3.8 / +0.7%. Waiting for the eight lead decisions.
* 2026-12-22: parent put the three conflicts into `design-wave-3` (efd2d07d): `data.frame`, cap per removal event, measured cap costs (section 11). Nothing to list in the #296 PR text. The eight decisions are with the user; the parent relays the answers.
* 2026-12-22: #296 fix check passed (21ced34a): 0 blocking, 4 should-fix, 5 nits (review.md); 32 of 34 first findings fixed, N8 (length) accepted as is, D2 (`biology_timing`) open before #308. Wording fixes F1-F9 with the worker; my choice for F4: default-preset Dirichlet adds the constant to the data once (proposed). I check that diff myself (text only), then fast-forward the PR branch.
* 2026-12-22: #296 fixes F1-F9 checked by reading the diff; F6 settled in 3.3 (stage 1b has one partition group; the sex partition, stage 11a, says how a row is named per partition). PR branch `296-engine-spec` fast-forwarded to 7e05b9c1; merges clean with `design-wave-3` efd2d07d. Remaining before the PR opens: the eight lead decisions written in, the DESIGN PR merged. The stand-in external round runs after the answers, on the final text.
* 2026-12-22: DECISION (user, relayed by the parent) #296 question 5: samples without catch are compared with selected numbers at age under the default preset, flat composition under legacy, 0.2.4 warns. DECISION question 8: double-normal joiners unchanged until stage 5. Home: ENGINE-SPEC R18, R49, 13.1 (992f3754, PR branch) and DESIGN section 9 (opal PR 367, 660272af); the parent wrote the devlog. Open: 1-4, 6, 7.
* 2026-12-22: #307 spec tests aligned (74 tests, `tmp-307-spec-tests` 06d8ac3; run against a stand-in only). Clarification 9 (named tolerance on the stored path) sent to the worker, who is still implementing (local 8ff207d0). Next: the worker hands back, then the author reconciles.
* 2026-12-22: DECISION (user, relayed by the parent) #296 question 1: the cap limits the largest harvest rate at age summed over fleets, both presets, one factor per removal event; 5% limit waived on Opakapaka; catch not taken reported; #351's MCMC test also varies the cap's sharpness. Home: ENGINE-SPEC R26-R29, R53, 13.1 (7e4808b3, PR branch; the `bound` column and `smax` are gone) and DESIGN (PR 367, 2b856be3). My check: a softer cap (sharpness 50) moves legacy fits by more than 1e-10 once the largest rate exceeds about 0.6, so it must meet invariant 4 (in R29). `issue-draft-comment-351.md` replaces the recommendation posted on #351 (user to post). Open: 2, 3, 4, 6, 7.
* 2026-12-22: #307 implementation done (fork `307-reference-harness` dfd11c41): four models bit for bit equal to 0.2.1; full suite and R CMD check clean on 7ee6e75f. The coverage job leaves the three heavy models out; accepted, the `reference` job runs them. Spec-test author started on the reconciliation; then the Opus review.
* 2026-12-22: DECISIONS (user, relayed by the parent) on #296, the last five: (2) `add_to_comp` stays on observed and predicted compositions in the default preset, same form; (3) proportion units, `(p + a) / (1 + n_bin * a)`; (4) `share` across versions stays, CONFIG-SPEC 5.9 corrected; (6) default preset: fixed deviations leave the penalty, tied ones count once; (7) `get_f()` gives harvest rate per removal and annual F. DECISION, principle: statistical correctness overrides computational gains unless explicitly overruled. Home: ENGINE-SPEC R16, R32, R33, R44, R54, R55 (new), 13.1 at aa99814d (PR branch), CONFIG-SPEC 5.9; DESIGN and devlog by the parent (DESIGN 509ab57c still lists question 2 as open; told the parent). `issue-draft-comment-364.md` finished, user to post.
* 2026-12-22: checked the specification against the principle (`prs/296-engine-spec/statistics/`). Two places are not equivalent, both inherited from 0.2.0, now open questions in 13.2: the prior of a shared value counts once per element (`io_yft` `par_sel`: SD 2 acts as 1.2 or 1.0); Dirichlet-multinomial data rounded to integers (SD 4.00 estimated as 1.6 at n = 5, 3.5 at 20). So "the Dirichlet-multinomial is unaffected" by question 2 does not hold: rounding removes the constant from its data.
* 2026-12-22: at the parent's request, drafted `issue-draft-dm-rounding.md` (no code): the Dirichlet-multinomial is the default preset's likelihood today, and rounding narrows small samples (SD ratio 0.89 on `io_yft_obs`, 0.84 on EPO bigeye at input n). Recommended: a setup message. For the user, with the two questions of ENGINE-SPEC 13.2.
* 2026-12-22: to answer in ENGINE-SPEC (or name the owning issue) with the fixes of `review-2.md`, asked by the parent from the Gemini reviews of PRs 353-355 (`prs/337-followup/gemini-review.md`, `prs/347-setup-start-messages/gemini-review.md`, "Design Questions", milestone-1 branch): (1) how `opal_read()` tells stage 1a selectivity versions (character vector, one per fleet) from a stage 5 version table; (2) how `parameters$index` holds survival deviations by step (today) and by age and step (DESIGN 5.6); (3) whether `years = 2002` selects the per-year recruitment deviation of that model year (#361).
* 2026-12-22: #296 second review (`review-2.md`, fresh Opus): 1 blocking, 10 should-fix, 7 nits, all accepted; pseudocode with the new cap equals 0.2.0 on three models. B1: the penalty reads `sum(F)` and charges catch that can be taken (10.2 units at two fleets of 55% with no shared ages, rerun by me; 109 on `opal_baseline` with log B0 lowered by 0.05); proposed `hmax` for the default preset. For the user, sent to the parent with a note that 0.2.x has the same penalty. The worker applies the fixes and answers the three outside design questions on `tmp-296-review-fixes`; then a fix check by the second reviewer.
* 2026-12-22: #307 test reconciliation done (`test-reconciliation.md`): 74 spec tests against dfd11c41, 62 passed first time; 0 clear implementation errors, 2 wrong tests, 10 on one ambiguous sentence of mine (clarification 1). Pilot measure of the two-worker rule: it found 2 real defects the worker's tests missed (invalid `points` and `args` accepted silently) and 1 false failure on multi-threaded BLAS with random effects (gradient 3.7e-13). Ruled: clarification 1 is general; the child follows the caller's threads if that is reproducible, else the failure says so. Five spec tests (215d994) approved for the PR. With the worker; then the Opus review.
* 2026-12-22: #296 second-review fixes at 727620c4 (`tmp-296-review-fixes`), all 18 findings and the three outside questions (R48, 13.2, R34); the stable cap keeps the 1e-10 equality on the three models. Fix check with the second reviewer. For #310: 0.2.0 gives no way to tell drawn from fixed future deviations, which R46 needs. R28's tape percentages are for the earlier form of the cap; #299 measures again.
* 2026-12-22: #296 second fix check passed (0 blocking); its two should-fix and four nits written in by me (N2 left: 3.87 here, 3.88 in DESIGN). PR branch `296-engine-spec` at 7697b614, clean against `dev` (b69f483b), 337-followup, 347, 350 and design-wave-3 (59fe4e03). Ready for the user to open once PR 367 is merged; the open questions in 13.2 do not hold it up. CONFIG-SPEC tests last run at 727620c4; only ENGINE-SPEC changed since.
* 2026-12-22: #307 round 2 at 5662d2c5: arguments named in errors, the child takes the caller's BLAS threads (random-effects record identical in 20 of 20 runs on 4 cores), five spec tests in; full spec file 75 of 75 with the library. Full suite and R CMD check last run on 7ee6e75f: repeat before the PR. Opus pre-PR review started (/home/user/opal-review307). Gemini prompt after its fixes.
