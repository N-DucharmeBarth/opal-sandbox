# opal 0.2.3 maintenance: status

| Issue | Branch | State | Head | Upstream PR |
| --- | --- | --- | --- | --- |
| #322 | 322-biology-invalid-catch | ready to open (user) | a608de3 | |
| #328 | 328-fit-check-failure-paths | waiting for PR 324 | | |
| release | | not started | | |
| #320 scoping | | not started | | |

Findings by source (Claude pre-PR / fix check / Gemini / spec tests): none yet.

## Log
* 2026-12-17 06:50Z: orchestrator started; plan written; #322 worker briefed.
* 2026-12-17 07:35Z: #322 worker ready at 8f01760 (negative catch warns; NA/NaN/Inf fail, since the engine errors on them; validation version not bumped). Opus pre-PR review started.
* 2026-12-17 07:45Z: Claude pre-PR review: 0 blocking, 2 should-fix (S1 negative catch can flip a fleet's sum<=0 composition switch in R/model.R:265, so not always 'fished as zero'; S2 NA/NaN/Inf catch never reaches the check: engine errors unclassed), 3 nits, 2 design questions. Fixes: S1 fail when negatives flip a fleet's catch status, else warn; S2 classed error in opal_obj()/opal_update() naming the cell; nits; NEWS note on old v3 records. Fixer: Sonnet on tmp-322-review-fixes.
* 2026-12-17 08:20Z: fixes on tmp-322-review-fixes a608de3 (S1 conditional, S2 classed opal_catch_invalid in opal_obj/opal_update, nits, NEWS note). CONFIG-SPEC §9 row not added (catalogue test requires setup-message ids; opal_obj data error is not one). Full suite 0 fail. Sonnet fix check started.
* 2026-12-17 08:35Z: fix check (Sonnet) clean: S1, S2, N1-N3 resolved, no new findings. Fork 322-biology-invalid-catch fast-forwarded 8f01760 -> a608de3. pr-body.md and gemini-review-prompt.md written; open command to user. Findings by source on #322: Claude pre-PR 2 should-fix + 3 nits (all fixed); fix check 0.
