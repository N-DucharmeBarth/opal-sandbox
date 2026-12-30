# opal 0.2.4 maintenance: status

| PR | Branch | Head | State |
| --- | --- | --- | --- |
| A #356 #358 | `356-recruitment-deviations` | ed97863a | Opus pre-PR review running (`/home/user/opal-r2`) |
| B #357 #349 | `357-raw-inputs-osa-include` | a4654576 | READY, sent to the parent; wants Gemini |
| C #359, #368 | `359-bias-adjustment` | | Sonnet worker running (`/home/user/opal-c`); #359 first, #368 on #354 |
| D release | `release-0.2.4` | | waits for A-C and the parent's OK |

## Log
* 2026-12-22: plan and briefs written. #338 is already on dev through #346; it needs only the port to main at the release.
* 2026-12-22: create_session refused (lineage depth 8 of 8). Workers and reviewers run as Opus subagents in this container, as in the 0.2.3 wave; one worktree each (`/home/user/opal-a`, `-b`, `-c`). Workers A and B started.
* 2026-12-22: parent's correction (kickoff d6b522d): two-worker tests for every code PR except #357, workers Sonnet, reviewers Opus. A and B had started on Opus and are kept; C and the release worker will be Sonnet. One Sonnet spec-test author covers #356, #358 and #349 (`brief-spec-tests-ab.md`); #359 gets its own once its design is accepted.
* 2026-12-22: parent: up to 3 Gemini reviews at once; every Gemini prompt states R 4.6.2 (README, "Gemini prompts").
* 2026-12-22: user rule for the project board: an issue is "In progress" only once a worker runs on it or its PR is open. **Send the parent one line with the issue number(s) at every worker start.** Sent for #356, #358, #357, #349; still to send: #359, and #338 when the release port starts.
* 2026-12-22: spec tests written: tmp-356-spec-tests 8862da0a (#356 10, #358 13), tmp-349-spec-tests c3ef62d6 (10). The author found an error in #358's premise before review: `io_yft_age_sf_fit.rds` has fixed initial deviations and no vector, so a plain default of 1 breaks it (confirmed). Worker A had solved it independently; ruling in `prs/356-recruitment-deviations/design-accepted.md`. Tell the parent with PR A: this departs from the issue text.
* 2026-12-22: user rule on recording decisions (README, "Recording decisions"). DECISION (orchestrator) #358 default rule -> NEWS, help pages, devlog at PR A's merge.
* 2026-12-22: spec tests revised (tmp-356-spec-tests bf372e26: #356 11, #358 18).
* 2026-12-22: **#358 default change ON HOLD** (parent): user to decide. Parent recommends keeping 0 in 0.2.4 and adding only the message (estimated initial deviations, no vector); the rule by estimation mode goes to contract v7 (#361). #356 goes on alone; the default-change work is kept on tmp-358-default. If 0 is kept, #359's warning for random or sampled deviations must also cover an absent vector.
* 2026-12-22: DECISION (user) #358: absent `init_bias_adj_a` stays 0 in 0.2.x; message only; hold lifted. #359's warning covers random-effect and MCMC fits without the vector. Home: DESIGN §9 (opal PR 367), devlog (both done by the parent), NEWS in PR A.
* 2026-12-22: DECISION (user) new for 0.2.4: `opal_setup()` warns about composition samples without catch (`issue-draft-37-...`, number to come). Goes into PR C with #359. Home: CONFIG-SPEC catalogue and NEWS in PR C.

* 2026-12-22: samples without catch is #368 (posted; milestone 0.2.4); the #358 comment is posted. PRs 353-355 are getting Gemini fixes; build #368 on #354 once it merges. Board line at C's start: #359 and #368.
* 2026-12-22: DECISION (user) statistical correctness overrides computational gains unless explicitly over-ruled. Home: DESIGN §2, CONTRIBUTING (opal PR 367, parent); in `worker-rules.md` and the #359 brief for this wave. Every reviewer prompt includes it.
* 2026-12-22: PR B ready at a2658c7f (suite 0 failed, check 0/0/2 notes, merge-tree clean with 353-355). Rulings: `assessment_example.rds` is not refreshed (nothing reads the old `include`; NEWS says stored OSA results keep it until `opal_osa()` is re-run); `test-length-grid.R` (75 s) to be cut; `?wcpo_bet_data` corrected in the PR. LEFTOVER: refresh `assessment_example.rds` at its next regeneration (parent's OPEN-ITEMS). C started without waiting for A: #358 no longer changes what #359 builds on.

* 2026-12-22: #349 reconciled: tmp-349-reconcile da6593f0 (8 spec tests to add as their own commit once the worker has amended PR B).

* 2026-12-22: PR C design accepted with changes (`prs/359-bias-adjustment/design-accepted.md`): parameters at bounds follow `opal_check()`; error for a first fit that has not converged. Spec-test author next.
* 2026-12-22: PR B final for review: 19129c8b (#357), 81891f7a (#349), c418504d (8 spec tests). Touched files pass at that head (30 tests, 0 failed); full suite and check last ran at a2658c7f, so they run again in the review.
* 2026-12-22: PR A ready at 4fd4e8c5 (e1bfe9d8 #356, 4fd4e8c5 #358; suite 0 failed on 691e04c4, which differs by one `@param` line; clean with 353-355 and PR B). `simulate()` had also redrawn deviations fixed by the map: fixed. LEFTOVER (for the held `opal_simulate()` issue N2): random deviations that share a map level are drawn separately, and direct `MakeADFun` builds still redraw fixed ones; both documented.

* 2026-12-22: #356 and #358 reconciled, no failures: 659a8deb on the PR branch (11 spec tests). `test-simulate-random-effects.R` peaks at 5.1 GB: worker A lowers it before the review.
* 2026-12-22: PR A final for review: ed97863a (test memory 5.1 -> 1.1 GB; the io_yft spec test frees 2 deviations instead of 8, approved). Full suite and check run again in the review.

* 2026-12-22: #359/#368 spec tests written (tmp-359-spec-tests a3fe7846: 35 + 13). Rulings in `design-accepted.md`. OPEN for the user: refit once or iterate `opal_bias_adjust()`; the issue's "at most 0.002" is not reproduced on opakapaka (0.06); waiting for the B0 effect.
* 2026-12-22: refits measured (`prs/359-bias-adjustment/refit-table.md`): one refit is within 0.06 % of the settled B0. Asked the parent for the user's decision on the default of `max_refits` (recommended: iterate, 5, tolerance 0.001). Not blocking.

* 2026-12-22: #359/#368 spec tests updated: 4806832e (38 + 13, about 1 min per file). At the reconciliation: tighten the comparisons with first-fit b (now 0.1) to exact with `max_refits = 1`; add tests of `max_refits` and `tolerance`.
* 2026-12-22: PR B review: 0 blocking, 4 should-fix, 5 nits (`review.md`, `review-triage.md`); suite 13931, 0 failed; check 0/0/2 notes. The port of #357 to main needs hand work (`release/port-notes.md`).

* 2026-12-22: PR B fixes at tmp-357-review-fixes fef74b4b. My N2 ruling reversed (it refused lists that build today); worker corrects, then the fix check.
* 2026-12-22: PR B fix check clean (2 nits, done); PR branch at a4654576; sent to the parent. Findings by source: spec tests 0, Opus review 4 should-fix + 5 nits, fix check 2 nits.

* 2026-12-22: PR A review at ed97863a: 0 blocking, 3 should-fix, 5 nits (`review.md`, `review-triage.md`); suite 13738 passed, 0 failed; check 0/0/2 notes. S1 concerns `main` only (`release/port-notes.md`). Fixes by worker A on `tmp-356-review-fixes`, then the fix check. LEFTOVER (for the `opal_simulate()` issue N2, user's decision): `simulate()` draws deviations with `sigma_r` whatever `lambdas$rec` is; at lambda 0.25 the SD is half of what the density implies. Documented in PR A, behaviour unchanged.

* 2026-12-22: PR C pushed: a516c532 (#359), a5401d4a (#368). Worker's runs: suite 13808 passed, 0 failed, 21 skipped (before the commit split; the three affected files rerun after); check 0/0/2 notes; merge-tree clean with 353-355, A and B. Next: reconciliation by the spec-test author, then the Opus review.

* 2026-12-22: PR A fix check clean (1 nit, done by me: one help sentence). PR branch at bc545787; merge-tree clean with 353-355, B and C; full suite last run at ed97863a. Sent to the parent. Findings by source: spec tests 0, Opus review 3 should-fix + 5 nits, fix check 1 nit.

* 2026-12-22: #359/#368 reconciled: tmp-359-reconcile 255c6fbb. **2 bugs found by the spec tests, both #368** (samples counted from `lf_n` instead of the `lf_n_fi` the likelihood uses; the warning repeats at each refit of `opal_bias_adjust()`). Rulings in `design-accepted.md`; worker C fixes, then the Opus review.

* 2026-12-22: PR C bugs fixed: PR branch at aba5b31d (touched files 0 failed; check without tests 0/0/2 notes; 69 of 1,114 unchanged; merge-tree clean with 353-355, A and B). Opus review started. Note: worker C runs on Sonnet, but my rules gave it the orchestrator's co-author line; workers use the line of their own session from now on.

* 2026-12-22: PR C review at aba5b31d: 0 blocking, 3 should-fix, 5 nits, 2 design questions (`review.md`, `review-triage.md`); suite 13962 passed, 0 failed, 21 skipped; check 0/0/2 notes, its tests 13919 passed, 0 failed. S1: `opal_bias_adjust()` did not iterate with its default arguments. S3: refused when a recruitment lambda is not 1. Fixes by worker C on `tmp-359-review-fixes`. LEFTOVER (user, later): the corrected formula for lambdas other than 1 and for shared deviations.

* 2026-12-22: PR C review fixes at tmp-359-review-fixes 5ed4c82c (nine touched files 0 failed; check without tests 0/0/2 notes). The defaults now settle. Shared deviations: B0 1.8 % high for pairs on opakapaka (documented). Fix check with a full suite run started.

* 2026-12-22: PR C fix check clean (4 nits; 3 done by me, a prior of weight 0 is still refused); suite at 5ed4c82c 13986 passed, 0 failed, 21 skipped. PR branch at c6fe6d5f; merge-tree clean with 353-355, A and B. Sent to the parent. Findings by source: spec tests 2 bugs, Opus review 3 should-fix + 5 nits, fix check 4 nits. All three PRs now wait for the user (open, Gemini, merge).

* 2026-12-22: PRs 353 and 355 merged (dev 0163d856). A, B and C merge without conflicts. The parent asked for the full suite on each branch merged with dev; running, plus a fourth tree with all three and 354 (ad91297e).

* 2026-12-22: Gemini on PR B: 1 blocking, 3 should-fix, 4 nits, 3 questions (`gemini-review.md`, `gemini-triage.md`); all fixes accepted, on `tmp-357-gemini-fixes`. The suites of PR B and of the combined tree wait for the fixes; those of A and C run now.

* 2026-12-22: Gemini on PR A: 0 blocking, 3 should-fix, 5 nits, 4 questions (`gemini-review.md`, `gemini-triage.md`); fixes on `tmp-356-gemini-fixes`, rebased on dev. Its suite is rerun after the fix check.

* 2026-12-22: Gemini on PR C: 3 blocking, 5 should-fix, 6 nits, 3 questions (`gemini-review.md`, `gemini-triage.md`); fixes on `tmp-359-gemini-fixes`, rebased on dev. DECISION (orchestrator, from DESIGN 5.6; the reviewer checks it): b = 0 for a deviation fixed at 0, the supplied b for one fixed at another value, in both blocks. Home: `?opal_bias_adjust`, `?methot_taylor_ramp`, NEWS. All suites wait for the fixes.

* 2026-12-22: PR A Gemini fixes at tmp-356-gemini-fixes 7204ac15, rebased on dev 0163d856 (range-diff: the seven earlier commits unchanged). CONFIG-SPEC has no gap list: the catalogue of `opal_check()` conditions goes to the parent. Fix check and full suite running.

* 2026-12-22: PR B Gemini fixes at tmp-357-gemini-fixes 1b64fd0f (19 test files, 4156 expectations, 0 failed; check without tests 0/0/2 notes). Added: older wrong facts in the opakapaka help pages, one documentation commit. One conflict with 354 (a row of CONFIG-SPEC): rebase after 354 merges. Fix check running.

* 2026-12-22: PR A fix check 2 at 7204ac15: 1 should-fix, 2 nits. G1: the commands in the #358 message change row names, and the import's hash then recomputes the compositions (Dirichlet-multinomial io_yft: +58 units). Ruling: make the hashes ignore row names (the cause, already on dev). G2 (a legacy fit whose data are not those of its object now stops) accepted and stated in the PR text. PR B's tmp branch is at 53015712 (help pages corrected).

* 2026-12-22: full suite of PR A at 7204ac15 (on dev 0163d856): 95 files, 1342 tests, 13896 passed, 0 failed, 21 skipped. The G1 fix comes after it: the import and setup files are rerun then.

* 2026-12-22: PR B fix check 2 clean (2 nits, done by me): tmp-357-gemini-fixes 8d05d4b9. Its suite, merged with dev, runs at 53015712; the import and grid files pass at the head. The PR branch moves after the suite.

* 2026-12-22: PR B ready: PR branch at 8d05d4b9; suite merged with dev 0163d856 (at 53015712): 94 files, 1345 tests, 14056 passed, 0 failed, 20 skipped. Conflicts with 354 in one row of CONFIG-SPEC: whichever merges second is rebased. Sent to the parent. Findings by source, whole PR: spec tests 0, Opus 4 should-fix + 5 nits, Gemini 1 blocking + 3 should-fix + 4 nits, fix checks 4 nits.

* 2026-12-22: PR A G1 fixed at tmp-356-gemini-fixes 4bbf3e9a (import hashes ignore row names); last fix check by reviewer A running. Finding, older than this PR: recomputing a Dirichlet-multinomial import from unchanged tables can round half-integer sample sizes the other way (io_yft: 15 of 1114 samples, objective +53 to +58); listed as an exception in CONFIG-SPEC 8.5, now also stated in 8.3. Whether to fix it goes to the parent (dev only, not in 0.2.x).

* 2026-12-22: PR C Gemini fixes at tmp-359-gemini-fixes 83a30aec (rebased on dev 0163d856). Rule for b on fixed deviations implemented for both blocks; three spec tests of #359 changed to follow it, one of #368 corrected. Fix check 2 (reviewer C) and the full suite (103 files) running. merge-tree clean with 354, 356, 357.

* 2026-12-22: PR A ready: fix check 3 clean (1 nit, wording, done by me); PR branch at 1261c5fb, merge-tree clean with 354, 357 and tmp-359. Sent to the parent.

* 2026-12-22: DECISION (parent): homes of the PR A leftovers: half-integer rounding on recompute in OPEN-ITEMS under #300; catalogue of `opal_check()` conditions with the CONFIG-SPEC docs PR; conditional draws with stage 5. `_test-times.csv`: rows from each PR's CI artifact only together with a push the PR needs anyway (357: its rebase after 354); otherwise in the 0.2.4 release PR.

* 2026-12-22: full suite of PR C at 83a30aec (on dev 0163d856): 103 files, 1399 tests, 14204 passed, 0 failed, 21 skipped. Fix check 2 still running.

* 2026-12-22: combined tree (dev + 354 + 356 + 357 + tmp-359): only conflict is the known CONFIG-SPEC row (resolution tried: 354's `n_season` text in 357's row). With `init_bias_adj_a` absent: `opal_mcmc()` warns fitted and unfitted (Gemini Q1 of 356); a fit with `init_rdev_a` random gives #359's warning and not #358's message as well; with only `rdev_y` random both appear, each for its own block. Its full suite runs after PR C's fix check.

* 2026-12-22: PR C fix check 2 at 83a30aec: 0 blocking, 1 should-fix (setup message advises opal_bias_adjust() where another parameter is random), 6 nits. The rule for b is confirmed by the reviewer's own calculation (within 3e-8). Worker C fixes all seven; the combined-tree suite waits for that head.

* 2026-12-22: PR C G1-G7 fixed at tmp-359-gemini-fixes 8f0ec052; last fix check by reviewer C and the suite on the combined tree (dev + 354 + 356 + 357 + this) running. New conflict with 354 in `R/opal-validation.R`: keep 354's side (it holds `.opal_diagnose_start()`; the shared helper is identical).

* 2026-12-22: PR C fix check 3 clean at 8f0ec052 (1 nit, no change); check without tests 0/0/2 notes. The PR branch moves when the combined suite is clean.

* 2026-12-22: DECISION (user, through the parent): credit borrowed work; in worker-rules.md, permanent home `.github/CONTRIBUTING.md` (#367). PR C now credits SS3 and names r4ss (tmp-359-gemini-fixes 43feb98a, help text and a comment); PRs A and B borrow nothing.

* 2026-12-22: PR C ready: PR branch at 43feb98a. Combined tree (dev + 354 + 356 + 357 + 8f0ec052): 109 files, 1477 tests, 14712 passed, 0 failed, 20 skipped. Conflicts with 354 in `R/opal-validation.R`: rebase after 354. Sent to the parent.

* 2026-12-22: 356, 357, 359 given to the user by the parent. New PR D for 0.2.4 (user decision, through the parent): a message where the Dirichlet-multinomial's rounding noticeably changes the data. Brief: `prs/dm-rounding-message/brief.md`. DECISION (orchestrator): the message also comes from direct `prep_lf_data()`/`prep_wf_data()` calls, since `main` has no `opal_setup()`; home: brief, then the PR text. By fleet, 5% flags 10 of 16 `io_yft_obs` fleets and NP swordfish 4, 6, 7, 20; no bundled whole-fish data; `wcpo_bet_lf` fishery 9 is reported for one sample of 0.23 fish. Worker D and spec-test author D (Sonnet) started, on 354's ad91297e.

* 2026-12-22: PR D spec tests written (tmp-dm-rounding-spec-tests 50e7fe74): 24 tests, 16 fail at the base for the missing message, 8 controls pass. Three points clarified in the brief (item 7). Worker D still running.

* 2026-12-22: DECISION (user, through the parent): `opal_bias_adjust()` does one refit by default (`max_refits = 1`) and says in plain words when that has not settled and how to ask for more. Home: help page, PR text and NEWS of #359. Also confirmed: a deviation fixed at a value other than 0 keeps its adjustment. Shared deviations still open. Worker C makes the change on tmp-359-gemini-fixes; the PR branch moves with the rebase after 354.

* 2026-12-22: DECISION (user, through the parent): `opal_bias_adjust()` refuses fits with shared deviations for now (classed error with the reason and the way out); `opal_setup()` does not advise it there. My ruling: `methot_taylor_ramp()` refuses as well, as for a lambda other than 1; reviewer C judges it. Home: help page, CONFIG-SPEC, PR text and NEWS of #359. To check in the same review: whether the advice "integrated deviations need 1" holds with shared deviations.

* 2026-12-22: 354 merged (upstream dev 3c0a5322); #356/#358 is open as PR 370. Rounding message is #369: branch `369-dm-rounding-message`. PR B rebased: tmp-357-gemini-fixes 5908d4a2 (one row of CONFIG-SPEC; range-diff otherwise unchanged), affected files being rerun. PR C: the two user decisions made and rebased: tmp-359-gemini-fixes 5272f824 (`R/opal-validation.R` to dev's side); review of them running.

* 2026-12-22: PR B rebased and moved: 357-raw-inputs-osa-include at 5908d4a2; 10 affected files, 2765 passed, 0 failed, 5 skipped; merge-tree clean with 356 and the new 359. Sent to the parent.

* 2026-12-22: PR B is open as PR 372 (5908d4a2); the parent reads its CI. Its `_test-times.csv` rows go into the release PR unless it needs another push.

* 2026-12-22: PR C check at 5272f824: 0 blocking, 2 should-fix (texts), 2 nits; `methot_taylor_ramp()` refusing is agreed. Shared deviations integrated or sampled need 1/m, not 1 (the engine's prior counts each copy; checked by hand: mean recruitment 6.5% too low for m = 2 at sigma_R 0.52 with b = 1). The 1.8% given to the user assumed a true SD of sigma_R; under the model's own prior it is 6.2%: tell the parent. No bundled model shares deviations. Same nuance in PR A's `opal_check()` message ("need 1", PR 370): goes with a later push or the release text. Worker C on the texts.

* 2026-12-22: PR D (#369): worker D done, branch `369-dm-rounding-message` on dev 3c0a5322. Reconciliation: 3 of 24 spec tests had samples ten times too large; the code is right (131 passed after the correction). Rulings on the open questions: the message says only what applies (no "too narrow" and no "combine bins" for a left-out sample alone); the way out names the cap too; fleets with lambda 0 as in 354. The swordfish figures sent to the parent included `addtocomp`: 57, 42, 7.4 and 35% are right; same fisheries. Next: wording, then Opus review.

* 2026-12-22: PR C S4, S5, H2, H3 fixed at tmp-359-gemini-fixes 7a2cf362 (the warning compares with 1/m); short check by reviewer C and the suite at 5272f824 (89 of 106 files) running.

* 2026-12-22: #369 wording rulings done: branch at 80fb4402 (spec file 131, start messages 143, catalogue 12 passed; one spec test changed by the ruling). Opus pre-PR review (reviewer D) started; suite follows PR C's.

* 2026-12-22: PR C ready again: 359-bias-adjustment at d032b966 (user decisions in, rebased on 3c0a5322; dev has since gained only #367, documents). Suite at 5272f824: 106 files, 14351 passed, 0 failed, 21 skipped; check without tests 0/0/2 at the head; merge-tree clean with dev, 356, 357, 369. Sent to the parent.

* 2026-12-22: #367 merged (dev 2156b980). The `init_from()` draft is posted as #373; #369 is in the 0.2.4 milestone. 359 and 369 go on the new dev with their next push.

* 2026-12-22: #369 full suite at 80fb4402 (on dev 3c0a5322): 94 files, 1382 tests, 14061 passed, 0 failed, 21 skipped. Review still running.

* 2026-12-22: #369 Opus review: 1 blocking (setup stops on an old import that worked), 3 should-fix (each way out can fail the user), 6 nits. All accepted but one nit (`review-triage.md`); worker D fixes on tmp-369-review-fixes. Evidence on the 5% limit goes to the user through the parent.

* 2026-12-22: #369 review findings fixed at tmp-369-review-fixes 15c67344 (on dev 2156b980); fix check by reviewer D and full suite running.

* 2026-12-22: PR 370 (#356, #358) merged (dev 8a046d15); devlog entry on main; 357, 359 and tmp-369-review-fixes merge cleanly with it. 359 is PR 374.
* 2026-12-22 DECISION (user, through the parent; home: ORCHESTRATION "Current rules"): code PRs go to Gemini after the first Claude review and the same reviewer checks the fixes to both; the worker runs the memory cases and the extended tests its change can affect before any review; separate test authors stay.

* 2026-12-22: #369 full suite at 15c67344 (dev 2156b980): 94 files, 1390 tests, 14126 passed, 0 failed, 21 skipped. Extended tests of opal-setup and opal-legacy running; fix check pending.

* 2026-12-22: #369 extended tests of opal-setup and opal-legacy: 1714 passed, 0 failed, 1 skipped. Fix check: blocking fault fixed; one should-fix left (direct-call advice on theta) and nits; worker D does them with a shorter list of fleets. Then a short check by me (message text only), PR branch, Gemini.

* 2026-12-22: PRs 372 (#357, #349) and 374 (#359, #368) merged; 371 (#307) too; dev 1e212697. Devlog entry on main. #369 merges cleanly with it; worker D rebases on it with the last text fixes, then suite and reviewer's check on that head.
* 2026-12-22: release plan drafted (`release/plan.md`), with the measurement of `simulate()`'s sample sizes (`release/simulate-sample-sizes.md`: 0.4% lost for opakapaka, 5% for io_yft, 44% for `opal_baseline`).

* 2026-12-22: the parent confirmed the release plan (content, order, checks), steps 1 to 4 to go ahead. Open with the user: the help sentence on `simulate()`; a help sentence on estimated sigma_R in penalised fits. Random rounding is in OPEN-ITEMS for #300.

* 2026-12-22: the sigma_R issue is posted as #377: one help sentence in `?methot_taylor_ramp` and `?opal_bias_adjust` in 0.2.4 (`release/plan.md`), no change of behaviour. LEFTOVER for later, not 0.2.4 (from Gemini on 376, held by the parent): `opal_fit()` with random effects loses the class `opal_attach_eval_error` when the retry fails too; the `*_at_bounds` warnings lack `opal_condition`.

* 2026-12-22: #369 at tmp-369-review-fixes 21607e32 on dev 1e212697: finding A, nits and the shorter list done. Full suite and the reviewer's last check running.

* 2026-12-23: #369 last check clean; full suite at 21607e32 on dev 1e212697: 114 files, 1568 tests, 15303 passed, 0 failed, 29 skipped (9 are #307's comparisons with 0.2.1); check without tests 0/0/2. 369-dm-rounding-message moved to 21607e32; Gemini prompt sent to the parent.

* 2026-12-23 DECISION (user, through the parent; home: DESIGN 8.3 and 9, CONTRIBUTING, in `main-into-dev-0.2.4`): dev gets version 0.2.9000; stage 1a is a pre-release from dev, 0.2.9001; the next main release after 0.2.4 is 0.3.0, after stage 1b; 0.2.5 and up stay free for maintenance. Details in `release/plan.md`. PRs 375 and 376 merged; Gemini on #369 running, branch not to move.

* 2026-12-23: Gemini on #369 in (`prs/369-dm-rounding-message/gemini-review.md`, triage by the parent in `gemini-triage.md`): 1 blocking (the printed theta call can fail or skip a fleet; includes the exception B that I had let stand), 4 should-fix, 4 nits. Worker D fixes on tmp-369-gemini-fixes (dev b2fa93c0). OPEN with the user: name a fleet when a quarter of its samples lose more than 5%, instead of half.

* 2026-12-23 DECISION (user, through the parent; home: CONFIG-SPEC section 9 and the help, in #369; devlog at its merge): a fleet is named when at least a quarter of its fitted samples that are not left out lose more than 5% of their fish to rounding (before: the median). The 5% and the rule for samples left out stay. Sent to worker D.

* 2026-12-23: at the parent's request the port to `main` starts before #369 merges: worker R (Opus), branch `release-0.2.4`, brief `release/port-brief.md`. #369's direct-call message is added last; the version commit waits for the parent's word.

* 2026-12-23: #369 Gemini fixes and quarter rule done at tmp-369-gemini-fixes a175fbee (all findings reproduced, none wrong; extended tests of 7 files 0 failed). The quarter rule names one fleet more, `fishing_gi_4` in `io_yft_obs` (46% of its samples). Fix check by reviewer D and full suite running.

* 2026-12-23: #369 full suite at a175fbee (dev b2fa93c0): 114 files 1577 tests pass 15459 fail 0 err 0 skip 29 warn 44.

* 2026-12-23: #369 fix check: no blocking finding, 1 should-fix (imports whose sizes were scaled before the import), nits (`fix-check-triage.md`). Worker D does them; then the reviewer looks at A only.

* 2026-12-23: #369 fix check findings done at 9876db1d; the reviewer looks at that commit, R CMD check running.

* 2026-12-23: port to main done by worker R: `release-0.2.4` at ac98f987 (370, 372, 374, #338, help sentences; no version, no #369). Suite 6647 passed, 0 failed, 4 skipped; check 0/0/2; bundled models and stored fits identical to 0.2.3. No new refusals (`release/notes.md`). Rulings: ac98f987 (old model checksum accepted, values identical) stays, subject to the review; `-Inf` catch in stored objects stays a warning in 0.2.x and is an error from 0.3.0, as on dev. Opus release review of the port started; #369 and the version commit get a delta check.
* 2026-12-23: #369 last check: 1 should-fix (cap read from a fleet that is not fitted) and nits H, I; fixed by me on opal-d.

* 2026-12-23: #369 ready: 369-dm-rounding-message at 50dbdaaa (dev b2fa93c0); suite 15,500 expectations passed, 0 failed, 29 skipped (9 are the comparisons with opal 0.2.1 of #307, which need that version installed). Reviewer: clean. Sent to the parent.

* 2026-12-23: #369 open as PR 382 (head 50dbdaaa); the parent reads its CI; branch not to move.
* 2026-12-23: Opus review of the port: nothing blocking, 3 should-fix (Windows checksum, workspace `len_mid`, NEWS on warnings as errors), 6 nits; all accepted (`release/review-triage.md`). Worker R fixes them and prepares #369's message locally.

* 2026-12-23: port: review fixes done, release-0.2.4 at f378c5d4; #369 for main prepared on the local branch `local-369` b09765e2 in /home/user/opal-rel (not pushed). Suite on it, extended: 6876 passed, 0 failed, 4 skipped; check 0/0/2. The class `opal_setup_dm_integerization` stays on main (scripts keep working later). Delta check by the release reviewer started.
* 2026-12-23: found by the port: PR 382's direct-call advice "with lf_var_adjust = 1" stops with an error when there is more than one fishery (one value per fishery; confirmed on dev). One-line correction on `tmp-369-direct-text` (a commit on 50dbdaaa; 551 passed, 0 failed); the parent decides whether it goes into 382 or into main-into-dev.

* 2026-12-23: PR 382 moved to 7a2d6e0a on the parent's word (the direct-call correction). No further change to the branch without asking.

* 2026-12-23: delta check of the port (b09765e2): nothing blocking; T1 (multinomial needs tau fixed) and T2 (workspace warning with an own optimiser) and three nits accepted; worker R fixes them.

* 2026-12-23: T1 to T5 done: release-0.2.4 at 7d29525c (pushed), local-369 at f06ac44b (one commit on it, not pushed). Full suite with extended tests on f06ac44b: 6885 passed, 0 failed, 4 skipped. dev: only the direct-call text has the T1 gap (`release/dev-t1.md`), for main-into-dev. Waiting for the merge of PR 382.

* 2026-12-23: NEWS entry of #369 says that 0.2.4 keeps the rounding and the new engine will not round by default (#300), as the parent asked.

* 2026-12-23: PR 382 merged (dev 8e71f5f1). release-0.2.4 fast-forwarded to f06ac44b (= tested local-369) and pushed; devlog entry on main. Running: R CMD check with tests, last pass of the release reviewer with the 0.2.3 comparison. The parent gave its word for the version commit once these are clean.
* 2026-12-23: DECISION (user, through the parent): opal 0.2.4 and dev warn when tails = "truncate" meets fish outside the size range (#380, stays open for the new engine). Home: issue #380, CONFIG-SPEC section 9. PR 380-truncate-warning from dev 8e71f5f1, one Claude review, no Gemini of its own; into release-0.2.4 before the version commit.

* 2026-12-23: third check of the port (f06ac44b): clean, no result differs from 0.2.3; NEWS wording fixed.

* 2026-12-23: R CMD check with tests of release-0.2.4 (f06ac44b): 0/0/2 of main, 6803 passed, 0 failed, 7 skipped.
* 2026-12-23: #380 warning implemented (380-truncate-warning); specification tests: 17 of 18 passed at once, 1 corrected (brief wrong). Full suite, review and the port to local-380 run in parallel.

* 2026-12-23: #380: full suite at 032bb70a 15,653 passed, 0 failed, 29 skipped; review: 1 should-fix (V1), 3 nits, all accepted (`prs/380-truncate-warning/review-triage.md`); fixes on `tmp-380-fixes`. Port on local-380 ba06fa53, not concerned by V1, V2 and V4.

* 2026-12-23: V1 to V4 fixed on `tmp-380-fixes` d1969e0b; port ba06fa53 unchanged; release branch locally at 8012cb8d (with #380 and the version commit), final suite and check running; reviewer confirms both.

* 2026-12-23: reviewer: fixes and port clean. #380 ready: 380-truncate-warning at d1969e0b; sent to the parent.

* 2026-12-23: release-0.2.4 pushed at 8012cb8d (version commit, #380). Suite with extended tests: 6940 passed, 0 failed, 4 skipped; R CMD check with tests 0/0/2, 6897 passed. Gemini prompt ready (`release/gemini-review-prompt.md`); sent to the parent. Next: Gemini triage, one fix check, then the user opens the release PR.

* 2026-12-23: Gemini review of release-0.2.4 (8012cb8d) started by the user: branch not to move until the parent sends the report. #380 open as PR 386 (d1969e0b); the parent reads its CI.
* 2026-12-23: main-into-dev-0.2.4 prepared (`prs/main-into-dev/brief.md`): texts on fork branch `tmp-main-into-dev-docs` (audit rows, versions, decisions on #377, #380, #384; no other branch changes DESIGN); code and help by a worker on the local branch `mid-content`. Plan for the merge: `git merge -s ours` of main into dev, then NEWS, README, DESCRIPTION 0.2.9000 and these commits. Made only after the release and PR 386 are merged.

* 2026-12-23: Gemini review of 8012cb8d: numbers identical, Windows right; 1 blocking (a composition check stops `opal_fit()` on a fractional step index), 3 should-fix, 6 nits, 3 questions; all accepted (`release/gemini-review.md`, `release/gemini-triage.md`). Worker R fixes on `tmp-024-gemini-fixes`; then the release reviewer, suite, check and the 0.2.3 comparison at the head.

* 2026-12-23: DECISION (user, through the parent): 0.2.4 is released as soon as it is ready; NEWS gets the date of the hand-over. Commands for the whole order in `release/user-commands.md`.

* 2026-12-23: main-into-dev, code part done on `mid-content` 8d7ec16f: suite with extended tests 16580 passed, 0 failed, 13 skipped; no result changes; dev's `opal_model()` is textually that of 0.2.4 (after #297).
* 2026-12-23: DECISION (orchestrator): dev gets `main`'s fallback for legacy fits whose map fixes random deviations. It replaces the ruling G2 of 2026-12-22 ("stops with an error"), which missed that such a fit can return other values without a warning. Home: the PR text of main-into-dev-0.2.4 and CONFIG-SPEC section 9.
* 2026-12-23: under 0.2.9000 every legacy fit would warn about its version; removed where the model code is the same (208cfddf). README on dev says "current release 0.2.3": update in the merge.

* 2026-12-23: main-into-dev: legacy-fit fallback (ac9540e8) and "can help" in setup's message (423d2353) added; code on fork branch `tmp-main-into-dev-content`. Next there: the reviewed fixes of the Gemini findings; then also shorten the 90 s import test of `test-truncate-tails.R` (first 5 samples per fishery, same assertions).

* 2026-12-23: Gemini fixes on `tmp-024-gemini-fixes` 3cd56619: all 10 findings reproduced and fixed, question 1 added (no bundled case gets it). A sweep with bad input: 8 of 187 calls that ran in 0.2.3 stopped at 8012cb8d, none now. DECISION: the warning class `opal_bias_adjust_below_one` becomes `opal_bias_adjust_random` before its first release, on dev too (main-into-dev). Fix check, suite and package check running.

* 2026-12-24: **release-0.2.4 at a582724a, ready to open.** Fix check clean (3 small points fixed); suite with extended tests 9009 passed, 0 failed, 4 skipped; R CMD check with tests 0 errors, 0 warnings, 2 NOTEs of main; results identical to 0.2.3. NEWS dated 2026/12/24. The warning class ended as `opal_bias_adjust_value` (`opal_bias_adjust_random` was an error already).
* 2026-12-24: PR 386 (#380 warning) merged into dev (bd820ddc). Dev also has PR 385 and 387 now: `mid-content` needs a rebase onto 59bd47ab.

* 2026-12-24: release PR is upstream #392 (a582724a into main); the parent reads its CI and says when it is merged. main-into-dev is rebased onto dev 59bd47ab; #379 (`tmp-379-on-dev` 2c475f9f) may merge at the same time.

* 2026-12-24: main-into-dev-0.2.4 assembled as a trial on fork `tmp-main-into-dev` (dev 59bd47ab, main side a582724a) with `prs/main-into-dev/assemble.sh <main merge commit> <dev tip>`; code identical to `mid-content` ed770ace: suite 19126 passed, 0 failed, 13 skipped. Review by the release reviewer started. With #379: two trivial conflicts (notes). For the parent: #379's `init_from()` stops on 10 of 468 bad inputs, and `.opal_init_lost()` has its own rule for fitted fleets.

* 2026-12-24: main-into-dev reviewed (`prs/main-into-dev/review.md`): good; M1 (warnings once per profile or grid call, in 0.2.4 but not on dev) to be added by the worker; texts fixed. **For the parent / 1b orchestrator:** ENGINE-SPEC line 1338 still asks the #377 question as proposed, and the new meaning of `"truncate"` (#380) has no rule or preset row there.
* 2026-12-24: new defect (parent, `prs/osa-random-effects/issue.md`): composition residuals of fits with random effects wrong since 0.2.0. Fix on `tmp-024-osa-random-effects` from a582724a, NOT in the release unless the parent says so (user decides whether PR 392 waits). Spec tests b5bb9e06 (/home/user/opal-tosa): 11, 5 fail today. The Dirichlet is wrong too (54 of 56).

* 2026-12-24: main-into-dev M1 and M5 done (`mid-content` cac328b9). Nit in 0.2.4 found there: with `options(warn = 2)` the once-per-call rule lets the third of three equal grid scenarios pass while two stop. Only if the release is changed anyway: take the condition from d68ddca3.

* 2026-12-24: DECISION (user, through the parent): 0.2.4 waits for the residuals fix. After the reviewer's go: fast-forward release-0.2.4, suite and check there, NEWS and PR text ("no result changes" is no longer true for these residuals), issue number from the parent, `gh pr edit 392` command, the same fix in main-into-dev. Then also the `warn = 2` nit (d68ddca3).

* 2026-12-24: the residuals issue is #393. main-into-dev comes after #379 and PR 394 (clean-up: test times table, attach-error class).

* 2026-12-24: DECISION (user, through the parent): Gemini reviews the #393 fix before the release (`release/gemini-review-prompt-393.md`). Order: spec tests, reviewer's go, push of the tmp branch, head and prompt to the parent, suite on the tmp branch meanwhile, Gemini fixes, then release-0.2.4, texts, `gh pr edit`.

* 2026-12-24: #393 fix 6d0d2710 pushed (`tmp-024-osa-random-effects`); 11 spec tests pass; in review. New finding: index residuals of fits with random effects are capped near 3.7 (`prs/osa-random-effects/index-residual-cap.R`); fix prepared on `tmp-024-osa-index`, recommended for 0.2.4, user decides.

* 2026-12-24: #393, how wrong today: Dirichlet-multinomial 344 of 454, Dirichlet 460 of 504, multinomial 19 of 476 (whole) and 182 of 476 (fractional) outside; `prs/osa-random-effects/how-wrong-today.md` replaces the first, too mild table. For the message to the parent with the head.

**2026-12-24, #393: reviewer's go on 6d0d2710.** `prs/osa-random-effects/review.md`: no blocking finding; no residual outside its exact range in any realistic case, nothing else changes. Sent to the worker: help and reason for Dirichlet bins with almost no expected share (M1), limits and times in the notes, one more expectation. For the new engine's issue: a failed inner optimisation inside the walk would give a finite wrong value (M2, never seen in an opal model); `parallel = TRUE`. "Since 0.2.0" in the issue text corrected to 0.1.0.

**2026-12-24, #393: Gemini review started by the user** on `tmp-024-osa-random-effects` 6d0d2710 (prompt: the parent's `orchestration/opal-milestone-1/prs/osa-random-effects/gemini-review-prompt.md`, which replaces `release/gemini-review-prompt-393.md`). That branch is frozen until the report is in. Follow-ups: `tmp-024-osa-index` on top of it, index commit last. Index residuals: the user has not decided.

**DECISION 2026-12-24 (user, through the parent): the index residual fix goes into 0.2.4 with #393.** Own last commit on `tmp-024-osa-index`; tests against exact values (3, 4, 5, 6, 8, both signs, several indices, a real random effect), reason "extreme outlier" where the value cannot be reached, NEWS and help with the run times. The reviewer checks the follow-up only after the Gemini report, which also tests `ytol = 50`. Permanent home: NEWS 0.2.4. dev: PR 394 merged (e7439181); 395 (#379) and 396 (credits) open; main-into-dev waits for them.

**2026-12-24, #393 follow-up ready: `tmp-024-osa-index` 1076f05f**, four commits on 6d0d2710 (spec tests; extreme outliers; reasons for blank ones; index residuals, last). Full suite and R CMD check running on it. Waits for the Gemini report, then the reviewer.
Points for the reviewer: (a) the index call keeps RTMB's default first and repeats only residuals above 2: can a cut-off value of a very extreme observation (exact 10 to 100) land below 2? (b) `get_cpue_like()` now reads `.opal_osa_scale$index_shift`: stored fits, signature, objective; reset after an error; (c) the walk of 25 instead of 50 and the own random draw: same seed gives the same residuals, the caller's random state kept although `seed = 1L` goes to RTMB; (d) NEWS and help say about 24 for the index, checked to 20; (e) wrapping of the changed help lines.

**2026-12-24: PRs 394, 395 (#379) and 396 are merged into dev (tip abd9c282).** `mid-content` and `mid-docs` are rebased once, after #393 is final and 0.2.4 is merged; #388 and the #320 article may also come before that.

**2026-12-24, full suite on 1076f05f: 9254 passed, 1 failed, 4 skipped (89 files); R CMD check: the same 1 failure, main's 2 NOTEs.** The failure comes from the #393 fix (already in 6d0d2710): `opal_globals()`, the list for parallel MCMC workers, lacks `.opal_dcounts_osa`; `.opal_osa_scale` is missing too, which the test cannot see. With the worker. After it: the `warn = 2` nit (d68ddca3), then suite and check again.

**2026-12-24: `tmp-024-osa-index` is at 8d4e4465.** 7e014c14: `opal_globals()` lists `.opal_dcounts_osa` and `.opal_osa_scale`, its test also covers objects; two-core `opal_mcmc()` ran with and without the entries, so nobody was hit. 8d4e4465: with `options(warn = 2)` no warning of a profile or grid is held back (test fails with the old code). Full suite and check running again.

**2026-12-24: Gemini review of #393 (6d0d2710) in: two blocking findings, all accepted by the parent** (`prs/osa-random-effects/gemini-review.md`, `gemini-triage.md`). (1) A bin that holds as many fish as the stream's largest sample gets a finite wrong residual; also in 8d4e4465. Missed by the spec tests, the worker's tests and the reviewer: all chose cases instead of sweeping every count. (2) `opal_osa()` stops when every residual of a stream fails. Index residuals: `method = "cdf"`. With the worker on `tmp-024-osa-index`; then the reviewer (with the sweep over every count), suite and check, head to the parent, who decides with the user on a second Gemini look. The suite on 8d4e4465 was stopped.

**DECISION 2026-12-24 (user, through the parent): Gemini takes a short second look in the morning**, only at what changed since 6d0d2710. Ready with the reviewed head: `release/gemini-review-prompt-393b.md` without placeholders (diff from 6d0d2710; sweep over every count; both tails of the index residuals and the switch between methods; the error path; times; decisions so far; R 4.6.2 with the RTMB and TMB of renv.lock). Then `tmp-024-osa-index` is frozen, and the parent gets one message. `release-0.2.4` stays untouched until that report is answered.

**2026-12-24: Gemini findings fixed, `tmp-024-osa-index` d3bab2d8.** Sweep over every count: wrong in 58 of 64 cases on 8d4e4465, 0 after. A stream whose residuals all fail is blank with reasons.
**DECISION: the index does not use `method = "cdf"`** (against the triage, reported to the parent): ordinary residuals are wrong where the index error is small next to the random effect (exact 0.5 comes out as 0.70 at an error of 0.2, 1.34 at 0.02; reproduced, `prs/osa-random-effects/check-cdf-ordinary.R`). Permanent home: comment above `.opal_osa_index()` and a test. Reviewer (own sweep), full suite and R CMD check running on d3bab2d8.

**2026-12-24: small observation errors tested** (afdec32b, tests and help, local). Index: right to 8.3e-6, both sides of the switch at 2. Counts: Laplace error up to 0.009 at SD 1 and 0.031 at SD 2 on the logit, first bin of the first sample only; stated in the help. Dirichlet: at a concentration of thousands with a strong random effect an ordinary residual can be blank (up to 12 of 72 in a small model at 20,000; 0 of 96 in an opal model), because RTMB's unused mean integral fails; no wrong finite value.
**DECISION: a blank Dirichlet residual is not called an extreme outlier**, but "could not be calculated: an extreme outlier, or a failure of the integration", because the two cannot be told apart. Permanent home: help of `opal_osa()`.
For the new engine (#300 / the issue): Dirichlet by longer walks until two agree (23 of 31 blanks recovered, errors below 0.001); a failed inner optimisation inside a walk is reachable in a small model (1.3 for -0.34).

**2026-12-24: 0e4240d7 (local): new reason for blank Dirichlet residuals.** Draft of the second Gemini prompt written (`release/gemini-review-prompt-393b.md`, @HEAD@ to fill). Open: reviewer, suite on the final head.
* 2026-12-24: `tmp-024-osa-index` at d3bab2d8: full suite 89 files, 9394 passed, 0 failed, 4 skipped; R CMD check 0 errors, 0 warnings, main's 2 NOTEs (9351 passed, 0 failed, 7 skipped).
* 2026-12-24: follow-up review of 6d0d2710..0e4240d7: **no go**. F1: Dirichlet-multinomial, wrong finite residuals where all remaining bins have almost no expected share (new since 6d0d2710). F2: ordinary index residuals blank with a curved mean and a small index error. F3-F6: numbers and reasons in help and NEWS. Back to the fix worker with tests for each; the same reviewer checks the change. Not pushed, prompt 393b not final.
* 2026-12-24: parent's question on `simulate()` with a fleet switched off: 0.2.4 has it, and so have 0.2.3 and dev 59bd47ab. All lengths (or all weights) are missing without a message as soon as one sample is left out of the likelihood: `removal_switch_f` = 1, or one sample of size 0. Same for the three likelihoods (`prs/simulate-partial/check-versions.R`). Cause: RTMB returns a data vector only if every element was drawn. Idea: give the elements left out their observed values under `simulate()` (works in a toy). Recommended: own issue, not 0.2.4.
* 2026-12-24: fix worker's last round: head 287b8461 (local). F1: walk length from a bound (`25 + lambda * log(n / (4 max(a, b)))`), 1399 wrong of 86,254 before, 0 now. F2: step 0.3 and walk lengths closer together; no blank in 380 curved and 84 linear cases or in the opal models; index residuals now to about 31. DECISION: the slower step stays (one outlier of 20: 7 s to 42 s in a small model), correctness before speed; permanent home: comment in `R/opal-residuals.R`, help, NEWS. Suite, R CMD check and the reviewer's check are running on 287b8461.
* 2026-12-24: 287b8461: full suite 89 files, 11043 passed, 0 failed, 4 skipped, 35 warnings; R CMD check 0 errors, 0 warnings, main's 2 NOTEs (10640 passed, 0 failed, 8 skipped; the new skip is the extended F1 sweep). Reviewer's check still running.
* 2026-12-24: reviewer's **go for 287b8461** (no blocking finding; own sweeps: 9984 Dirichlet-multinomial and 529 toy index residuals, 0 wrong; 637 index residuals of opal models, 0 blank). C1 (help: larger error after an outlier) and C2 (comment: why the step is 0.3) done in 58750fe7, text only, parsed code identical. **`tmp-024-osa-index` pushed and frozen at 58750fe727288927d649fd7f2c9ffcb42e7e5cca.** Prompt 393b filled in. Left for the round after the report: C4 (test for lambda in the bound), the proposal to move one slow test to the extended tests.
* 2026-12-24: the parent has the prompt and gives it to the user; `tmp-024-osa-index` stays frozen at 58750fe7. DECISION (parent, user's rule "test integrity before speed"): the slow test ("residuals of simulated data have mean 0 and SD 1") moves to the extended set only if a fast known-answer test of the same rule stays in the ordinary set and a deliberate break shows that the ordinary set still notices it; the PR text says which test moved and why. Permanent home: PR text.
* 2026-12-24: Gemini's second look at 58750fe7 has started. Prepared meanwhile: `release/pr-draft.md` rewritten for #393 (open: `@FINAL@`, `@SUITE@`, `@GEMINI2@`, `@MOVEDTEST@`), `release/user-commands.md` step 1 now updates the text of PR 392 and stops at a placeholder. NEWS at 58750fe7 is complete; only its date (2026/12/24) becomes the hand-over day. Trial of main-into-dev on dev c4926d37 with the dev worker.
* 2026-12-24: trial of main-into-dev on dev c4926d37 with 58750fe7 as the release: head 1e13e0dd, fork branch `tmp-main-into-dev-0.2.4-trial` (from `mid-content-2` f0d98c61, `mid-docs-2` 5fb89f54). Conflicts in five files, all resolved (`prs/main-into-dev/notes.md` section 10); I read the three that needed a second look (opal_build(), test-truncate-tails, test-model-weight-integration): right. #393 ported, same residuals as 58750fe7 in five models. PR 404 (d7964147): no text conflict, nine test files pass with it. Affected test files pass; full suite running.
* Open, for the parent: `dev/vignettes/bet.qmd` line 1552 calls `oneStepPredict()` itself for the index (outliers shown near 3 to 4); `dev/ENGINE-SPEC.md` line 178 plans one `oneStepPredict()` call for all count cells, which the fix of #393 shows is not enough (#300, #312).
* 2026-12-24, parent: PR 404 (#388) merges soon and goes into the final main-into-dev. DECISION: `dev/vignettes/bet.qmd` gets `opal_osa()` for the index in its own small PR on dev after main-into-dev; first state how long its cache or render takes, and compare the residuals before and after. ENGINE-SPEC line 178 is corrected with #300 (its design note has it).
* 2026-12-24: trial of main-into-dev (1e13e0dd): full suite with extended tests, all 144 files, 21603 passed, 0 failed, 13 skipped, 35 warnings. R CMD check not run on it.
* 2026-12-24: trial of main-into-dev brought up to dev b5d3d735 (PRs 402, 404): 720b171a. Two text conflicts and one silent one (`prs/main-into-dev/notes.md` section 11), resolved. Full suite running.
* 2026-12-24: **second Gemini review: nothing blocking** (`release/gemini-review-393b.md`, triage by the parent `gemini-triage-393b-parent.md`). Done in 1fe78a25, tests and one NEWS line, R/ unchanged. Put back on purpose: `ystep = ytol / 300` fails at the new point 18; `25 + gap` fails at the new lambda 4. The left point (y = -0.21034, exact -12) is right with 0.3, ytol / 300 and ytol / 100 alike (also -4 to -22): the curve is flat there. It stays as cover of that side, but does not guard the step. DECISION: the slow test "mean 0 and SD 1" stays in the ordinary set.
* 2026-12-24: **`release-0.2.4` at 1fe78a25** (fast-forward from a582724a; PR 392 updates itself). Full suite and R CMD check running on it.
* 2026-12-24: trial of main-into-dev on b5d3d735 (720b171a), full suite with extended tests: 150 files, 25773 passed, 0 failed, 13 skipped, 35 warnings.
* 2026-12-24: DECISION (user, via the parent): 0.2.4 is released first; the start values of `opal_mcmc()` are a known problem, repaired separately. `release/known-problem.md` is added to the notes of the GitHub release by step 3 of `user-commands.md`, not to NEWS; the issue link follows. Confirmed with the sampler alone (`prs/mcmc-starts/check-inits.R`): StanEstimators 0.4.0 with bounds (0, 10) and (0, 40) and start values 9 and 2 starts at 9.9988 and 35.23, the inverse logit; without bounds at 9 and 2. The same holds for start values that the user gives, not only for the default.
* 2026-12-24: **1fe78a25 is ready for the merge**: full suite 89 files, 11047 passed, 0 failed, 4 skipped, 35 warnings; R CMD check 0 errors, 0 warnings, main's 2 NOTEs (10644 passed, 0 failed, 8 skipped). PR text final, no placeholder left. CI of PR 392 cannot be read from here (upstream refuses this session). Waiting for the user: steps 1 to 4 of `release/user-commands.md`, then main-into-dev.
* 2026-12-24, parent: CI of PR 392 at 1fe78a25 is green. The user releases with the parent's script (`orchestration/opal-milestone-1/schedule/release-0.2.4.sh` and `known-problems-0.2.4.md`, branch claude/opal-milestone-1-orchestrator), which replaces steps 1 to 4 of `user-commands.md`. `release/pr-draft.md` and `release-0.2.4` are frozen. Next: main-into-dev when the parent sends the merge commit; PR 405 (#298 part 2) may come into dev before.
* 2026-12-24: trial of main-into-dev on dev 3a12ea7d (PR 405): 132939a5, `tmp-main-into-dev-0.2.4-trial` (`prs/main-into-dev/notes.md` section 12). Full suite running; reviewer reads the merge. The merge of PR 392 is refused by a rule of main, which the parent looks into. Issue of the `opal_mcmc()` starts: #406.
* 2026-12-24: **0.2.4 is released**: PR 392 merged, `main` and tag `v0.2.4` at 9e5a9587 (tree equal to 1fe78a25, checked). The parent wrote the devlog entry. Final merge into dev made on 3a12ea7d: 6f2a74f9 (`/home/user/opal-mtf`; branch of the same name to be pushed after the check, the suite and R CMD check). DECISION: DESIGN section 9 gets two rows from here, the version scheme and #393's choice; permanent home DESIGN. Text: `prs/main-into-dev/pr-draft.md` (open: `@VERIFICATION@`).
* 2026-12-24: at the parent's request DESIGN section 9 also gets the decisions of 2026-12-24 on #388, #300/#363 (five rows) and #398; the row of 2026-12-22 on simulated sizes points to its replacement. Final merge remade: 9a2262a4; it differs from the tested 132939a5 in `dev/DESIGN.md` only.
* 2026-12-25: merge into dev, full suite with extended tests on 132939a5: 153 files, 42361 passed, 0 failed, 13 skipped, 38 warnings. R CMD check running on 9a2262a4, the reviewer's check too.
* 2026-12-25: review of the merge into dev: **go**, nothing of #379, #388 or #298 lost (`prs/main-into-dev/review.md`). N1 (reproduced; also on dev before): `len_mid` can still come from the workspace without a message when `n_len` is damaged: `issue-draft-len-mid-workspace.md`. N2: NEWS heading now also names the grid of the list; the rest (length of `log_cpue_q`, `makeadfun_args` twice, `model = "baseline"` without a map: 294 against 270 parameters) is for the notes of 0.2.9001. Head 4a95fe00, only NEWS and DESIGN differ from the tested trees.
* 2026-12-25: R CMD check of the merge into dev (9a2262a4): 0 errors, 0 warnings, 2 NOTEs, 41611 passed, 0 failed, 70 skipped. **`main-into-dev-0.2.4` pushed at 4a95fe00**, PR text final (`prs/main-into-dev/pr-draft.md`); to the parent for the user's command. Next after its merge: `dev/vignettes/bet.qmd`, wave end.
* 2026-12-25 02:40Z: parent asks for the pre-release **0.2.9001** (closes stage 1a), branch `pre-release-0.2.9001` (worktree `/home/user/opal-mtf`) on 4a95fe00, to be rebased when PRs 407 and 408 are in dev. Done locally: DESCRIPTION, README (what a pre-release is, install by tag), `pkgdown.yaml` without the `release` trigger. NEWS: Opus writer (`/home/user/opal-news`). Script `pre-release/release-0.2.9001.sh` (HEAD to be filled in), tested against a stand-in for gh (`pre-release/dry-run/`): normal order, every step twice, wrong order, wrong login, moved head, failed checks, missing texts, open milestone. Article run times being measured.
* 2026-12-25 02:55Z: article run times on 4a95fe00 from an empty library: all 8 render, 13 min together (io-yft-new-interface 8.3, phased-estimation 1.9, assessment-tools 1.4, the rest under a minute). `dev/vignettes/bet.qmd` **does not render** (also without our change): chunk `fig-init-catch` stops at `plot_catch(assessment)` with "Initial parameters are outside the bounds"; its own bounds are set only in the next section. So the `opal_osa()` change there is not a short one: after the pre-release, with the repair.
* 2026-12-25 03:10Z: NEWS of 0.2.9001 written (on the local branch; coverage of all 71 PRs in `pre-release/news-coverage.md`). 294 against 270 parameters, run on both: other bundled model since #321 (4 catchabilities instead of 1) and its map with 21 free selectivity parameters. Review by the independent reviewer running (`pre-release/review.md`); PR text drafted.
* 2026-12-25 04:10Z: review of 0.2.9001: **go** after text fixes S1-S6 (`pre-release/review.md`); all in, with the small ones, on the local branch: 04000b94. New draft `issue-draft-false-lambda-warning.md`. Trial of the final tree (dev 3a12ea7d + PR 407 + PR 408 at 43333a9d + our four commits): 7043d89c, **tree 8899a98f**; suite, articles and R CMD check running on it. If the final head has this tree, the checks stand. Clean install: README example as printed works, a fit stored by 0.2.4 reads without warning, same objective 1832.41212838113.
  OPEN for the user: the version of `dev` after the tag (0.2.9001 stays, or 0.2.9001.9000, so that a later `@dev` can be told from the pre-release).
* 2026-12-25 05:10Z: all checks passed on the trial 7043d89c: suite 154 files, 42373 passed, 0 failed, 13 skipped; 8 articles; R CMD check 0 errors, 0 warnings, 2 NOTEs, 41611 passed. Since then only NEWS.md changed (#409, mortality by length). Local branch 1ee4bfc8. PR text final. **When 407 and 408 are merged: `pre-release/finalize.sh`** (rebase, compare with the trial, push, head into the release script), commit, tell the parent.
* 2026-12-25 07:40Z: DECISION (user, 2026-12-24 Hawaii, by the parent): version of `dev` after the pre-release is **0.2.9002**. Even last numbers are development, odd ones pre-releases (0.2.9003 the next one, if any), then 0.3.0 on `main`. Permanent home: CONTRIBUTING and the version row of DESIGN section 9, by the small PR after the pre-release (with DESCRIPTION, a NEWS heading, and the repair of `dev/vignettes/bet.qmd` with `opal_osa()`), on dev with #299 merged; ready for after the user's break of 24 to 36 hours. The pre-release itself is not touched. 407 and 408 expected tonight.
* 2026-12-25 07:45Z: 407 and 408 merged, dev is 62620643. **`pre-release-0.2.9001` pushed at e8afbd077efef79beb58185ce82acd042a0b78bb**; differs from the tested trial in NEWS.md only. Release script filled in. Local branch `dev-9002-bet-article` (`/home/user/opal-news`, 20fa0364): the PR after it, test render of bet.qmd running.
* 2026-12-25: `bet.qmd` renders (6 min); index residuals of `opal_osa()` equal the old ones within 7e-6. PR text drafted: `prs/dev-9002-bet-article/pr-draft.md`. Next: rebase it on dev when the pre-release and #299 are merged, checks, push.
* 2026-12-25 17:00Z: **0.2.9001 is published** (PR 413, tag v0.2.9001 = c03ff47a, same files as e8afbd07), 0.2.4 stays latest; #299 merged (PR 414). dev is ca85ff29. `dev-9002-bet-article` rebased on it: 86588745 (one conflict in the version row of DESIGN section 9), with the two NEWS entries of #299, compared with the code. Full suite, R CMD check, articles and bet.qmd running. No questions to the user until the evening of 26 December, Hawaii time.

* 2026-12-25: small PR `dev-9002-bet-article` = 86588745 on dev ca85ff29 pushed to the fork. Suite 167 files, 44,853 passed, 0 failed, 13 skipped; R CMD check 0/0/2 NOTEs; 8 articles and bet.qmd render (index residuals within 7e-6 of the old call; the document's fit has max gradient 0.74 and 10 parameters at bounds). Text: `prs/dev-9002-bet-article/pr-draft.md`. The user opens it after the break (from the evening of 26 December, Hawaii time).

* 2026-12-27: **wave closed.** PR 416 merged (dev e8630ead, tree equal to 86588745), then 418 (not this wave), tip 31d9c9fb. Devlog entry `2026-12-27-opal-0.2.4-wave-end.md` on sandbox main. This folder (only files of this wave, no conflict with main) goes to sandbox main with the parent's collected PR. Workers and reviewers ran inside this session; no sessions to archive. Leftovers handed to the parent: the fit of bet.qmd is not converged; head()/tail() without import; this wave's branches on the fork can be deleted by the user.

## Pilot measure (two-worker tests)
| Issue | Spec tests | Failed on the worker's branch (bugs found) | New and passing | Duplicates | Disagreements |
| --- | --- | --- | --- | --- | --- |
| #349 | 10 | 0 | 8 | 2 | 0 |
| #356 | 11 | 0 | 5 | 6 | 0 |
| #358 | 14 | 0 | 6 (and 5 guards dropped) | 3 | 0 |
| #359 | 40 | 0 | 29 | 11 | 0 |
| #368 | 15 | 3 (2 bugs) | 7 | 5 | 0 |
| #369 | 24 | 3 wrong tests (0 bugs) | - | - | 3, the tests were wrong |
| #380 | 18 | 1 wrong test, because of the brief (0 bugs) | - | - | 1 |
| #393 | 11 | 0 (pointed out the Dirichlet case alpha < 1) | - | - | 0 |

Blocking findings by the other steps, for comparison: #369 the pre-PR reviewer 1, Gemini 1; #393 Gemini 2 that all others had missed, the reviewer 2 more in the follow-up, second Gemini review 0 (one gap in the tests). "-": not counted.
