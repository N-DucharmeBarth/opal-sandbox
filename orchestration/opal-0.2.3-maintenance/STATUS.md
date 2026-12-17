# opal 0.2.3 maintenance: status

| Issue | Branch | State | Head | Upstream PR |
| --- | --- | --- | --- | --- |
| #322 | 322-biology-invalid-catch | ready to open (user) | a608de3 | |
| #328 | 328-fit-check-failure-paths | waiting for PR 324 | | |
| release | release-0.2.3 | released (PR 335, 898a385); main into dev PR 339 | 2dc0f76 | 335 |
| #320 scoping | | not started | | |

Findings by source (Claude pre-PR / fix check / Gemini / spec tests): none yet.

## Log
* 2026-12-17 06:50Z: orchestrator started; plan written; #322 worker briefed.
* 2026-12-17 07:35Z: #322 worker ready at 8f01760 (negative catch warns; NA/NaN/Inf fail, since the engine errors on them; validation version not bumped). Opus pre-PR review started.
* 2026-12-17 07:45Z: Claude pre-PR review: 0 blocking, 2 should-fix (S1 negative catch can flip a fleet's sum<=0 composition switch in R/model.R:265, so not always 'fished as zero'; S2 NA/NaN/Inf catch never reaches the check: engine errors unclassed), 3 nits, 2 design questions. Fixes: S1 fail when negatives flip a fleet's catch status, else warn; S2 classed error in opal_obj()/opal_update() naming the cell; nits; NEWS note on old v3 records. Fixer: Sonnet on tmp-322-review-fixes.
* 2026-12-17 08:20Z: fixes on tmp-322-review-fixes a608de3 (S1 conditional, S2 classed opal_catch_invalid in opal_obj/opal_update, nits, NEWS note). CONFIG-SPEC §9 row not added (catalogue test requires setup-message ids; opal_obj data error is not one). Full suite 0 fail. Sonnet fix check started.
* 2026-12-17 08:35Z: fix check (Sonnet) clean: S1, S2, N1-N3 resolved, no new findings. Fork 322-biology-invalid-catch fast-forwarded 8f01760 -> a608de3. pr-body.md and gemini-review-prompt.md written; open command to user. Findings by source on #322: Claude pre-PR 2 should-fix + 3 nits (all fixed); fix check 0.
* 2026-12-17 08:10-08:50Z (user): PR 330 opened for #322; Gemini review requested. Wave 3 orchestrator agreed both design calls; asked for: wcpo_bet warn test, NEWS on non-finite stored objects, catalogue prefix with spec row in its own commit. PR 324 merged (dev 80a27ec): #328 started from dev; merge order 330 then #328.
* Follow-up on tmp-322-followup: class renamed opal_data_catch_invalid (id data_catch_invalid); spec row as separate last commit (release drops it); wcpo_bet warn test (skip_on_cran, ~40 s). opal_read(rebuild = TRUE) does NOT reach the new check (opal_build path); NEWS says so.
* Rebased onto 80a27ec: tmp-322-rebased e607b7a (opal_baseline now has 0, test expects no warning). Suite green.
* Gemini on 330 (a608de3): 3 should-fix (logical NA array bypass; warnings glued; all-negative catch fails reconstruction), 4 nits, 2 design questions (partitioned catch; catch likelihood NA vs 0, for stage 1b). Triage gemini-triage.md. Fixes tmp-322-gemini-fixes 0503bde (spec commit still last). Suite green.
* #328 worker: 0395c78 on 80a27ec, suite green. Opus pre-PR review: 1 blocking (B1 helper between opal_check() roxygen block and function: roxygenise drops export(opal_check)), 4 nits, 2 DQs.
* Findings by source so far. #322: Claude pre-PR 2 should-fix + 3 nits; fix check 0; Gemini 3 should-fix + 4 nits (none overlapping Claude's). #328: Claude pre-PR 1 blocking + 4 nits.
* 2026-12-17 ~09:30Z: Gemini fix check (Sonnet) clean. Fork 322-biology-invalid-catch force-updated a608de3 -> 0503bde (rebased on 80a27ec + Gemini fixes; spec commit last). #328 fixes d2920ec (B1 helper moved, N1-N3); diff checked by orchestrator. document.yaml had pushed 86795a0 "Update documentation" onto 328 (the B1 breakage: NAMESPACE lost export(opal_check)); replaced by force-with-lease with d2920ec. merge-tree 330 vs #328: no conflict. #328 pr-body and Gemini prompt written.
* 2026-12-17 17:10Z (user): Gemini on #328 (d2920ec): 1 blocking (legacy intern/integrate fits with random effects store shifted/NA parameters; snippet fails), 3 should-fix (model aliases dropped; raw legacy args checked before name validation; listed branch untested), 2 nits, 3 DQs. Triage gemini-triage.md. Fixes 5ece708 (Sonnet), fix check (Sonnet) clean; 328 fast-forwarded d2920ec -> 5ece708. No conflict with 330.
* Findings by source, #328: Claude pre-PR 1 blocking + 4 nits; Gemini 1 blocking + 3 should-fix + 2 nits (no overlap). Gemini again found classes Claude missed (legacy-file realism, aliases, mutation of untested branches).
* 2026-12-17 18:12Z (user): PRs 330 and 331 merged (dev 8a1ab74, 5911102). Devlog 2026-12-17-opal-prs-330-331-... pushed to sandbox main; fork dev synced. Release branch release-0.2.3 c9c1637 (Sonnet): cherry-picks cf592ca, adaf9db, release-only 45c3bfa, release commit c9c1637. Suite and check clean. Opus over-arching review started (user asked).
* Release review (Opus): 0 blocking, 2 should-fix (wording: NEWS -Inf claim; opal-io.R provenance), 3 nits (N2 NEWS half-sentence applied). Orchestrator fixed NEWS on release-0.2.3 (b3f880a, docs-only, checked myself) and the PR draft. pr-body.md and Gemini prompt written.
* 20:43Z (user): Gemini on the release PR: 0 blocking; 3 should-fix (S1 NEWS non-finite claims - fixed on release-0.2.3; S2 -Inf message text and S3 duplicate makeadfun_args abbreviations - code, left for a follow-up so 0.2.3 and dev keep identical messages: issue-draft-29), 3 nits (N4, N5 NEWS wording fixed; N6 test -> issue draft), 2 DQs -> issue draft. Release head 2dc0f76.
* 21:37Z (user): release PR 335 merged into main (898a385). Main-into-dev branch main-into-dev-0.2.3 fb4d3c5 (conflicts in the 3 predicted files -> dev's side; only DESCRIPTION/NEWS/README differ from dev). Release command pinned to 898a385 given to user.
* 22:16Z (user): PR 339 (main into dev) merged; fork dev synced. Job complete except optional #320 scoping (not done, budget) and posting issue draft 29 (milestone 1 cleanup).
