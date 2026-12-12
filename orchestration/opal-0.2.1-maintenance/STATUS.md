# opal 0.2.1 maintenance: status

Brief: `README.md`. Branch `claude/opal-0.2.1-maintenance-orchestrator`.
Orchestrator: session_01DnfY2JCC64RvWvCwhH8Yjq (Opus).

Upstream heads (2026-12-12): `main` 34e7515 (v0.2.0 02a0ad2 + docs #229-#231),
`dev` 1295532 (main + 34 commits of milestone 1: opal_data, units,
plot.opal_data, CONFIG-SPEC, DESIGN; no overlap with the files below).

Issue texts: the seven `opal-patches/release-0.2.0/issue-draft-*.md` are the
posted bodies verbatim (checked against the reader's copy); #232 is in
`issue-draft-232-random-effects-reevaluation.md`. All eight open, no comments.

## PRs (grouping approved by the user 2026-12-12)

| Order | PR (branch) | Issues | Files | Worker | Design note (DESIGN §2/6/7) |
|---|---|---|---|---|---|
| 1 | `232-random-effects-reevaluation` (PR #260, merged 8dd3186) | #232 | R/opal-object.R, R/opal-fit.R | Opus | fits; runtime must not depend on evaluation history (stage 1b random effects) |
| 2 | `222-224-cessation-growth` (PR #266, merged a856731) | #222, #224 | R/parameters.R, tests | Opus | numeric default change for cessation+SD-linear: NEWS, check EPO bigeye case study |
| 3 | `221-pooled-composition-bins` (worker running) | #221 | R/opal-posterior.R, R/opal-residuals.R | Opus | plots only; likelihood unaffected (to confirm) |
| 4 | `226-elapsed-shape` | #226 | R/opal-compare.R, R/opal-phases.R | Sonnet | fits |
| 5 | `220-225-227-ci-dev-article` | #220, #225, #227 | render-rmarkdown.yaml, data-raw/, vignettes/opakapaka-fit-review.qmd | Sonnet | fits (no package code) |

Reviewers: Opus for 1-3, Sonnet for 4-5.

## Release (decided by the user 2026-12-12)
 PRs into `dev` (full CI, including benchmark/selftest, which run
only for PRs into dev/main); at the end a `release-0.2.1` branch from `main`
with the fix merges cherry-picked plus version and NEWS, PR into `main`, tag
v0.2.1, then `main` merged into `dev`.

## Morning recap (2026-12-12, for the user)

Done overnight: PR #260 (#232) final at 8fbe487, all 9 checks green, no
Copilot review on it. #222/#224 implemented, pre-PR reviewed (0 blocking),
fixed: `222-224-cessation-growth` @ cefc118 on dev 64f8e09, ready to open.

User tasks, in order:
1. #260: update the PR body (command in the chat, 2026-12-12 ~03:35), then
   merge with a merge commit (CI green on 8fbe487).
2. Post the makeadfun_args issue (`issue-draft-makeadfun-args-reserved.md`;
   not posted yet).
3. Open the #222/#224 PR (command in the chat) and request Copilot; then
   the Gemini review if wanted.
4. Decide: #222/#224 design questions D1/D3 (per-partition SD defaults; a
   better default cessation start) go to milestone 1 #246? D2 (fixed SDs
   depend on the starting curve under cessation) as a doc note later?
5. Tell the orchestrator what merged; next worker: #221 (Opus), then #261.

## Log
* 2026-12-12: brief written by the milestone 1 wave 2 orchestrator at the user's request.
* 2026-12-12: orchestrator started; reader (haiku) read #220-#232 and milestone 2, archived (~$0.03). Plan proposed to the user.
* 2026-12-12: user approved the five-PR grouping and the release plan (PRs into dev; release-0.2.1 from main with cherry-picks). Started `Worker: opal 0.2.1 maintenance; #232 implement` (opus, session_01DnfY2JTqvKz4wZWykp3uv2; fork branch 232-random-effects-reevaluation; sandbox branch claude/opal-0.2.1-maintenance-232).
* 2026-12-12: #232 worker ready: 232-random-effects-reevaluation @ c0cab64 on dev 1295532 (reset random-effect runtime's last.par/last.par.best/value.best to the start after the check-time evaluation in .opal_obj_make_runtime() and opal_build(); NaN at attach reported as inner failure; 3 tests fail when reverted; tests 0 failures, check 2 pre-existing NOTEs; cherry-picks onto main 34e7515). Open question: refit of an already-fitted RE object via the stored-fit branch. Notes on claude/opal-0.2.1-maintenance-232 (3cc027e). Started `Worker: opal 0.2.1 maintenance; #232 pre-PR review` (opus, session_01DnfY2JMxTUX31iQzHjvUr8; sandbox branch claude/opal-0.2.1-maintenance-232-review). Worker kept alive as fixer.
* 2026-12-12: #232 pre-PR review (archived, ~$3.50): 0 blocking, S1 (unfitted random-effect reports/plots/MCMC start now at configured random effects: PR text + NEWS), nits N1 (error keyed on env$.random names; use length(env$random), soften wording), N2 (stale comment R/opal-phases.R:281-287), N3 (test ~57 s), N4 (end-to-end path by repro.R only). Reset verified against TMB source; new tests fail on base; cherry-pick onto main passes. All findings checked and sent to the #232 worker in one round. Worker's open question -> follow-up issue draft `issue-draft-refit-random-effects-inner-start.md` (to post with the PR). Review copied to prs/232-random-effects-reevaluation/review.md.
* 2026-12-12: #232 review round 1 applied: head ab5e948 (c0cab64 + 1), dev 1295532; diff checked by the orchestrator (message on active random effects, softened wording, phase comment, PR text/NEWS S1). Tests: RE file 7/7, full suite 0 failures. Notes/draft copied here. Open-PR and follow-up issue commands sent to the user.
* 2026-12-12: user opened PR #260 (#232) and posted follow-up issue #261 (refit inner start), which the user put in the 0.2.1 maintenance milestone: plan it as a PR after #260 merges (same code; Opus). Gemini review prompt given to the user.
* 2026-12-12: user pasted the Gemini review of #260 (ab5e948) and reported one failing CI check. Gemini: 0 blocking. Accepted: 1.1 should-fix (opal_build() evaluates the start twice; after the reset the second is a cold Laplace solve: reuse the value from .opal_obj_make_runtime(); checked in the code), 4.1 should-fix (tests: check env$last.par, all-mapped random block, attach-level test 2), nits 1.2 (also reset last.par1/last.par2/last.par.ok as at construction), 3.1 (PR text: jitter/multistart starts and the final phase now start inner solves from the configured random effects), 4.2 (read the stored fit with readRDS, no tape), 5.1 (message names the active random effects). Rejected: 5.2 (NEWS.md edits; NEWS goes in the PR body per ORCHESTRATION.md §5, release-prep writes NEWS). 1.3 (intern = TRUE etc. in makeadfun_args) -> issue draft, not this PR. Started `Worker: opal 0.2.1 maintenance; #260 CI read` (haiku, session_01DnfY2H2G1MjZSUpozjbLfz); fixes go to the #232 worker in one round with the CI result.
* 2026-12-12: #260 CI (reader, archived, ~$0.02): only ubuntu-22.04 (release) R CMD check fails: the skip_on_cran regression test (test-random-effect-validation.R:89) stops in opal_build() with 'Initial objective or gradient is not finite' (start-point Laplace evaluation non-finite on that runner). oldrel, renv, coverage, timing-ab, selftest, pkgdown, memory pass. No Copilot review yet. Round 2 sent to the #232 worker: CI test robustness + Gemini accepted items.
* 2026-12-12: #232 round 2 applied: head 8fbe487 (ab5e948 + 1), dev 1295532; diff checked by the orchestrator. CI failure was pre-existing: the start-finiteness check (unchanged since 0.2.0) is non-finite for the Opakapaka sigma_R start on the release runner; NaN test at that start dropped, replaced by a 0.2 s attach-level test on the small fixture. One start evaluation per build; reset matches TMB construction state; message names active random effects; all-mapped test; PR text extended. RE tests 8/8, full suite 0 failures (5557). PR body update and makeadfun_args issue commands sent to the user.
* 2026-12-12 08:01: user: start #222/#224 now (two maintenance workers alive: #232 kept as fixer for PR #260, by the user's go-ahead); user away overnight, wants a recap and task list in the morning. Started `Worker: opal 0.2.1 maintenance; #222 #224 implement` (opus, session_01DnfY2GFs3A63g9nJPVHNUT; fork branch 222-224-cessation-growth; sandbox branch claude/opal-0.2.1-maintenance-222-224). Pending for the user: PR #260 body update and makeadfun_args issue commands (sent 03:3x), CI on 8fbe487, merge #260. Overnight plan: when the worker reports, run the Opus pre-PR review and route fixes; no user messages until morning.
* 2026-12-12 08:04: #222/#224 early message (defaults, no reply): #222 a real bug: cessation uses mu_a[A1]/mu_a[A2] as SD reference lengths but get_parameters() used log_L1/log_L2; fix sets log_SD from the starting cessation curve (get_growth()); priors follow. No contract bump (objective unchanged at any point; only starting values for cessation+sd change; no bundled fit uses it); stated in PR/NEWS. #224: stop when the slope is not finite and positive; three tests. EPO bigeye builds its own parameters; worker will run it. Branch on upstream dev 64f8e09 (dev moved). Orchestrator agrees with all defaults.
* 2026-12-12 08:47: #222/#224 ready: 222-224-cessation-growth @ f3a3ff8 (one commit) on dev 64f8e09 (tip; checked); R/parameters.R, man/get_parameters.Rd, test-growth.R. Default SDs under cessation+sd = log_CV + log of the starting cessation curve at A1/A2 (same get_growth() call as opal_model()); #224 stops on non-finite/non-positive slope. 4 tests, all 6 new expectations fail on old code; suite 0 failures (8073); check 0 errors (pre-existing warning/notes); cherry-picks onto main, test-growth 208/208 there. Impact: starting values only (SD at A2 -38..45%, A1 +10..24% with offset 0); nothing bundled/stored uses cessation; EPO bigeye unaffected. Open: contract bump (worker proposes none). Started `Worker: opal 0.2.1 maintenance; #222 #224 pre-PR review` (opus, session_01DnfY2KQBS9K8m1GgwHbLYu; sandbox branch claude/opal-0.2.1-maintenance-222-224-review). Worker kept as fixer.
* 2026-12-12 09:24: #222/#224 pre-PR review (archived, ~$2.40): 0 blocking; fix verified inside the tape (same A1/A2 curve lengths at offset 0 and -1). S1: #222 test only runs offset -1 (SD1 half untested; 6 of 9 new expectations fail on old code, not all). Nits: initialise->initialize; L2<=L1 error suggests A1/A2; NEWS on unbuilt objects saved with parameters = NULL. Contract: no bump/regeneration (reviewer agrees). All sent to the worker in one round. Review copied to prs/222-224-cessation-growth/review.md.
* 2026-12-12 09:33: #222/#224 review round applied: head cefc118 (f3a3ff8 + 1), dev 64f8e09; diff checked (error names the failing condition and the right fix; initialize). test-growth 211/211; suite 0 failures (8076); both commits cherry-pick onto main, test-growth passes there. Notes/draft/scripts copied here. Ready to open. Design questions D1-D3 (review.md): D1 per-partition SD defaults and D3 better default cessation start belong to milestone 1 #246; D2 (fixed SDs depend on the starting curve under cessation) a doc note: for the user's end-of-wave decision. Started `Worker: opal 0.2.1 maintenance; #260 CI read 2` (haiku, session_01DnfY2FRcPheD12h1YTeMr4) for the morning recap.
* 2026-12-12 09:33: #260 CI on 8fbe487: all 9 checks pass (release R CMD check fixed); no reviews; makeadfun_args issue not posted. Reader archived (~$0.03). Morning recap written above.
* 2026-12-12 (morning): user opened PR #266 (#222/#224) with Copilot requested, posted the makeadfun_args issue (number not yet recorded) into the 0.2.1 milestone. #260 body update/merge pending. User asked for detail on the #266 design questions (D1-D3); explained in chat.
* 2026-12-12: user decisions on #266 design questions: D1 and D3 -> comment on #246 (draft `comment-draft-246-cessation-defaults.md`, user posts; milestone 1 orchestrator told); D2 -> docs note added to #266 (sent to the #222/#224 worker).
* 2026-12-12 16:26: #266 docs note pushed: head a3256d7 (cefc118 + 1, docs only; roxygen in get_parameters() and get_sd_at_age(), man regenerated; check_man clean; cherry-picks onto main). Diff checked. Draft copied; PR body update command sent to the user.
* 2026-12-12 16:32: milestone 1 orchestrator FYI: PR #264 (#240, no fit-path change) failed pkgdown once: phased-estimation.qmd [random] chunk, opal_build(opal_obj(opaka, rdev_y random, rdev_y = 0, log_sigma_r free)) -> 'Initial objective or gradient is not finite' in .opal_obj_make_runtime(). Previous head and the last 5 dev pkgdown runs pass; deterministic inputs, so the start-point Laplace evaluation is intermittently non-finite on the runner (same check as the #260 release-runner failure). Pre-existing, not from #260 (#264 does not contain it). Proposed to the user: an investigation worker (Opus) for a new 0.2.1 issue.
* 2026-12-12 16:34: user: yes. Issue draft `issue-draft-start-check-intermittent.md` (user posts). Started `Worker: opal 0.2.1 maintenance; start-check investigation` (opus, session_01DnfY2H5EqxL2Yqj5hZaVSA; fork branch start-check-robust; sandbox branch claude/opal-0.2.1-maintenance-start-check). User says #266 review is in: started `Worker: opal 0.2.1 maintenance; #266 review read` (haiku, session_01DnfY2GQZuxL1FSEJKBNgJz). User asked for the #260 PR body text.
* 2026-12-12: user posted the start-check issue as #267 (0.2.1 milestone assumed). Investigation worker told: branch 267-start-check-robust, notes prs/267-start-check-robust/.
* 2026-12-12 16:39: #266 reader (archived): Copilot reviewed cefc118: one low-severity comment (R/parameters.R): add the entry to NEWS.md per CONTRIBUTING. Not applied: NEWS goes in the PR body and the release-prep PR (ORCHESTRATION.md §5), as with #260 (Gemini 5.2). No other findings. Checks on a3256d7: selftest, pkgdown, test-coverage pass; R CMD check, timing-ab, memory still running at the snapshot.
* 2026-12-12: #266 NEWS entry in the PR draft: added that fits using the default SDs change because get_map() fixes them (Copilot's reasoning). PR body update command re-sent to the user.
* 2026-12-12: user updated #266 body and merged PR #260 (dev 8dd3186, after #264 0d4fc8a). Cherry-pick for 0.2.1: the #260 merge (8dd3186, -m 1). #232 worker asked to fast-forward the fork's dev, then archive. #267 worker told to base on 8dd3186+. #266 needs no rebase (different files).
* 2026-12-12 16:54: fork dev fast-forwarded to 8dd3186 by the #232 worker; #232 worker archived.
* 2026-12-12: user merged PR #266 (dev a856731). Cherry-picks for 0.2.1 so far: 8dd3186 (#260), a856731 (#266), each -m 1. #222/#224 worker asked to fast-forward the fork's dev, then archive. Next per plan: #221 (Opus); #267 investigation running.
* 2026-12-12 16:59: fork dev fast-forwarded to a856731 by the #222/#224 worker; worker archived.
* 2026-12-12 17:07: user: start #221 in parallel with #267 if it branches cleanly (checked: #221 files R/opal-residuals.R, R/opal-posterior.R untouched by milestone 1 merges and by #267's R/opal-object.R); orchestrator manages any conflict. Started `Worker: opal 0.2.1 maintenance; #221 implement` (opus, session_01DnfY2GBeXszpCnDgwyduJs; fork branch 221-pooled-composition-bins from dev a856731+; sandbox branch claude/opal-0.2.1-maintenance-221). Close commands for #222/#224 given to the user.
* 2026-12-12 17:13: milestone 1 orchestrator: no clash. Their PR #268 (#241) touches R/opal-config.R, R/opal-structure.R, CONFIG-SPEC, DESIGN; calls rebin_matrix() (R/rebin.R): #221 must keep its signature/behaviour (worker told). #243 (next wave) may touch R/composition-schemes.R and prep-lf.R; they will check with this orchestrator first.
* 2026-12-12 17:41: #221 ready: 221-pooled-composition-bins @ 260652d (3 commits) on dev a856731 (checked); R/opal-residuals.R (.opal_composition_rows() + .opal_composition_native_edges()), R/opal-posterior.R, 2 Rd, test-composition-schemes-reporting.R. Native rows with pooled tails get native-grid ends as outer edges (LF, WF; scheme and legacy paths); custom schemes unchanged; prep/scheme_edges/likelihood untouched (Opakapaka pooled: identical objective, lf_nll, OSA). New test fails 14/28 reverted; 2 existing tests updated. Suite 0 failures (8649); check 2 pre-existing NOTEs; cherry-picks onto main (reporting tests 170/170). rebin_matrix() untouched. Open: truncate tails asymmetry (pre-existing). Started `Worker: opal 0.2.1 maintenance; #221 pre-PR review` (opus; sandbox branch claude/opal-0.2.1-maintenance-221-review). Worker kept as fixer.
