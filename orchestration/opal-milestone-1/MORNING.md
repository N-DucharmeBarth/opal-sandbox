# For the user's next session

The user wants: a short summary of what happened, then actions and decisions worked through together, one at a time, nothing overwhelming. Update this file as events come in; send it as one message when the user is back.

## Decisions, in this order (one per message)
1. Dirichlet-multinomial rounding: unrounded data in stage 1b? A message until then, and in which release?
2. Prior of a value shared by several fleets: count it once?
3. Penalty for infeasible catch: read the largest harvest rate at age, like the cap? (affects profiles and MCMC in 0.2.x too)
4. `A50` or `l50` for age-based selectivity (with #348).

5. #359, bias-adjustment helper: refit once, or repeat until the adjustment settles? Recommended: repeat (tolerance 0.001, at most 5 refits), under the correctness rule. One refit leaves the adjustment off by up to 0.06 (Opakapaka) and 0.14 (IO yellowfin), but B0 by only 0.02-0.06%. Settling takes 2-4 refits: seconds on Opakapaka, about 3 minutes each on IO yellowfin. The review reproduced them. Ask with it: with shared deviations the helper runs although B0 comes out 1.8% high (Opakapaka, pairs); under the correctness rule, refuse as it does for other lambdas? Table: `prs/359-bias-adjustment/refit-table.md` on `claude/opal-0.2.4-orchestrator`.

## Actions
1. Read and merge opal PR 367 (design); ENGINE-SPEC waits for it.
2. Then open the ENGINE-SPEC PR (branch 296-engine-spec at 7697b614, reviewed twice; use the standard open command with prs/296-engine-spec/pr-draft.md on claude/opal-stage-1b-orchestrator, milestone 'Stage 1b: new engine'). It does not wait for the decisions.
2a. Open the reference harness PR any time: `open-pr.sh 307` (schedule/), then its Gemini review (prompt in prs/307-reference-harness on claude/opal-stage-1b-orchestrator); a live run on the user's Windows machine is the most useful part. To confirm there: its CI job fails, not skips, when 0.2.1 cannot be installed. ENGINE-SPEC: `open-pr.sh 296`.
2a'. 0.2.4: `open-pr.sh 357` (#357 and #349) and `open-pr.sh 356` (#356 and #358), and `open-pr.sh 359` (#359 and #368), then their Gemini reviews (prompts in prs/<branch>/ on claude/opal-0.2.4-orchestrator). With 307 that is four Gemini reviews: 359, 356 and 307 first, 357 after.
2b. Merge PRs 353, 354, 355 once each is announced as ready.
3. Post the corrections on #351 and #364 (one command).
4. Delete the archived fork branches, as N-DucharmeBarth, if not done.

## Happened overnight

* ENGINE-SPEC second review: pseudocode reproduces 0.2.0 exactly on three models; 1 blocking finding (decision 3), 10 should-fix, 7 nits; fixes running.
* ENGINE-SPEC ready to open after 367. New small question for later, with #302: the default prior on the uncentred q also acts on B0 (0.13-0.27%); no decision needed yet.
* #307 reference harness: finished and reviewed (0d096b8b); all four models equal to opal 0.2.1.
* PR 355: READY TO MERGE. f8adf92b, all checks green (09:04).
* 0.2.4: a worker started on #359 and #368 (one PR); set-status.sh updated for the board.
* PR 354: READY TO MERGE (ad91297e, every check green, memory included). `gh pr merge 354 --repo N-DucharmeBarth-NOAA/opal --merge`
* PRs 353 and 355: MERGED 2026-12-22.
* 0.2.4: the first PR (#357 wcpo_bet inputs, #349 OSA flag) is reviewed and ready to open.
* PR 367 (design): READY TO MERGE. 52b9f1d4, all checks green.
* The PR monitor's messages wait for the user's approval in its session; I read its transcript instead, so nothing is lost. It is also very long (650k tokens): replace it with a fresh Haiku reader.
* 0.2.4: the second PR (#356 simulate() with random deviations, #358 message) is reviewed and ready to open. #359 and #368 are written and being tested.
* 0.2.4: the last PR (#359 bias-adjustment helper and warning, #368 warning for samples without catch) is reviewed and ready to open. All 0.2.4 code is written.

## Update 2026-12-22, for the user's return

Decisions, one at a time, in this order (recommendation first):
1. New engine: fit unrounded composition data with the Dirichlet-multinomial? (yes) Then: a setup message about rounding now, in 0.2.4? (yes, draft in issue-draft-dm-rounding.md)
2. Bias adjustment of a deviation fixed at a value other than 0: keep the value supplied for it? (yes) Needed by #359 and ENGINE-SPEC.
3. `opal_bias_adjust()`: repeat until settled? (yes) Refuse shared deviations for now? (yes) Needed by #359.
4. Prior of a shared value counted once? (yes)
5. Penalty for infeasible catch reads the largest harvest rate at age, as the cap does? (yes)
6. `A50` or `l50` in the outputs (with #348).
Later, not blocking: what blue shark needs from stage 9 in April; steepness on a limited scale before MCMC without bounds; penalty for Pope catch; order of spawning and settlement.

Merging: 354 when its checks are green. 367 stays unmerged until announced. 307, 356, 357 and 359 are being fixed after Gemini.

### 307: ready, one Windows check first (Git Bash, about 2 minutes)

```bash
cd ~ && git clone --branch 307-reference-harness https://github.com/N-DucharmeBarth/opal opal-307-check && cd opal-307-check && Rscript --no-init-file dev/install-reference-library.R ../opal-307-check-lib && OPAL_REFERENCE_LIBRARY="$(cygpath -m ~/opal-307-check-lib)" NOT_CRAN=true Rscript --no-init-file -e "testthat::test_local(filter = '^reference')"
```
Expected: 0 failures, 3 skips. Then `bash open-pr.sh 307`.

357 (with #349): ready to open at 8d05d4b9 (`bash open-pr.sh 357`). Merge 354 first, then wait for the rebase of 357.

356 (with #358): ready to open at 1261c5fb (`bash open-pr.sh 356`). No conflicts with 354 or 357.

359 (with #368): ready to open at 43feb98a (`bash open-pr.sh 359`). Merge 354 first; 357 and 359 are then rebased. To post: issue draft on init_from() and the bias adjustment (0.2.4 orchestrator, issue-draft-init-from-bias-adjustment.md; milestone Stage 1b).
