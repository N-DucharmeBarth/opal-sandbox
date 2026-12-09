# Sandbox #17 status

Plan: `README.md`. Target opal `02a0ad2` (0.2.0, v6), R 4.6.2.

| PR | Branch | Worker | State |
| --- | --- | --- | --- |
| 1 env | `claude/sandbox-17-env` | sonnet (archived) | merged (#23) |
| 2 io-yft | `claude/sandbox-17-io-yft` | opus (archived) | merged (#24) |
| 3 epo-bet | `claude/sandbox-17-epo-bet` | sonnet (archived) | merged (#26) |
| 4 npo-bsh | `claude/sandbox-17-npo-bsh` | sonnet (archived) | merged (#25) |
| 5 npo-swo | `claude/sandbox-17-npo-swo` | opus (archived) | merged (#27) |
| 6 swpo-alb | `claude/sandbox-17-swpo-alb` | opus (archived) | merged (#28) |
| 7 wrap-up | `claude/sandbox-17-wrapup` | sonnet (archived) | merged (#29) |

## Log

* 2026-12-09: orchestrator started. Recorded target `02a0ad2` (upstream `dev` = `main` = `v0.2.0`). NEWS `b89f1ea..02a0ad2`: no numerical change for default one-phase fits. Plan written; plan message sent to the user.
* 2026-12-09: user: split and models OK; orchestrator opens the sandbox PRs when a worker's branch is ready, user reviews and merges. Workers do not write devlog entries (CLAUDE.md); orchestrator writes one per wave. Started PR 1 (env, sonnet) and PR 2 (io-yft, opus).
* 2026-12-09: io-yft worker defaults (accepted): cache `session` records `opal_sha` from RemoteSha, else env `OPAL_SHA` (R CMD INSTALL leaves RemoteSha empty; PR 7 or later PRs may reuse); inline v6 checks marked for PR 1's helper; 04 compared with opal `io_yft_*` then `opal-export/` restored; 00's `opal_data/` not committed; script 01 `laa_*` rows dropped and reported if the local `opal_model()` patch no longer applies.
* 2026-12-09: PR 1 worker reported `claude/sandbox-17-env` @ `3ef4b6e` (on main `644497b`; 5 files: renv.lock, tests.yaml, install-r-opal.sh, `check_opal_contract()` + test). Tests 0 failures locally. Open: tests.yaml installs FLCore/FLR4MFCL unpinned; helper to be called by case-study PRs. notes/pr-draft were gitignored on main: asked the worker to add the `orchestration/` whitelist to .gitignore in PR 1 and commit them; told io-yft worker the same.
* 2026-12-09: PR 1 head `d74bb66` (adds .gitignore whitelist, notes, draft). Opened sandbox PR #23; subscribed to its activity. User to review and merge.
* 2026-12-09 09:06: PR #23 CI green (testthat), mergeable. Waiting for user review/merge.
* 2026-12-09 09:24: io-yft worker reported `claude/sandbox-17-io-yft` @ `0e18076` (on main `644497b`; checked). All 10 fits same optimum, max rel change 7.6e-10 (C/C2: R 4.6.2 `optim()` in `ss3_seed_par_sel()` moves fixed seeds <= 8.8e-7); `lp_lf` -1.3% (#155); elapsed 1.6-4x faster; 04 export matches opal `io_yft_*` (no opal update needed). Opened sandbox PR #24, subscribed.
  Open: (1) swap the inline v6 checks for `check_opal_contract()` after #23 merges (ask the io-yft worker then). (2) `simulations/timing/01-om-inputs.r` reads v5 `opal-export/.../io_yft_c2_fit.rds`: add to PR 7 (e.g. read opal's installed fit at `02a0ad2` instead).
* 2026-12-09 09:25: started PR 3 epo-bet and PR 4 npo-bsh (sonnet), both from `claude/sandbox-17-env`; they merge `origin/main` after #23 merges. Convention: caches record `opal_sha` (RemoteSha, else env `OPAL_SHA`).
* 2026-12-09 09:32: PR #24 CI green (testthat; on main's tests.yaml, i.e. opal@dev = 02a0ad2), mergeable.
* 2026-12-09 10:05: npo-bsh worker reported `114cdb5` (on env `d74bb66`; checked). O1, O1-noLF, O1-mid same optima (1e-11); O2 (never converged) 1442.48 -> 1444.60, stops in 8 s (R 4.6.2 nlminb); multistart 8 jitters: 6 objectives 1423.0-1444.6, none verified (best depletion 0.158). #155 gap 269.2 -> 0, asserted. Kept plain O2, multistart reported in vignette; asked user whether to adopt best start (default: keep). Opened PR #25.
* 2026-12-09 10:14: PR #25 CI green (testthat on pinned 4.6.2 + 02a0ad2), mergeable.
* 2026-12-09 10:56: epo-bet worker reported `a63793d` (on env; checked). O0, O1, O1-noComp reproduce (<=2e-14); O2 default start landed worse (6180.923 vs 6169.839); script now fits O2 from default + 6 jitters (scale 0.05, seed 11), keeps lowest: 6169.818 (-3.4e-6 rel, B0 +4e-5), fails opal_check() as before (grad 0.2). Issue comment 3 done (unreported assertion, README/vignette text). lp_lf ~+2.3k (#155). Rule kept: lowest objective (alternative jitter_5 grad 3e-3 at +3e-5). Opened PR #26. Started PR 5 npo-swo (opus) from env.
* 2026-12-09 11:04: PR #26 CI green, mergeable.
* 2026-12-09 11:28: npo-swo worker reported `5c3120b` (on env; checked). Both variants: every fit reproduces its 0.1.3 optimum (max 2.3e-8 rel, D); B0 within 7.2e-6; same check/Hessian outcomes; lp_lf unchanged (already 0.1.3); elapsed 1.1-8x faster; O2b flat fixed params moved up to 0.33 (explained in draft). Tests pass, no tolerance changes. Opened PR #27. Started PR 6 swpo-alb (opus) from env; told not to run 01/MFCL.
* 2026-12-09 11:30: swpo-alb worker defaults (accepted): SWPO_ALB_REFIT=true for 03-09 only (01 never run); only O1/O1-mid are opal_fit objects (contract check + opal_check()), others bare MakeADFun+nlminb (report code, max grad, bounds, PD Hessian); session_record() helper adds R/opal/opal_sha to every cache; jittered restarts on a worse optimum.
* 2026-12-09 11:37: PR #27 CI green, mergeable.
* 2026-12-09: user: #25 O2 keep the fit from SS3's curves (recommendation); no change to #25.
* 2026-12-09 18:37: swpo-alb worker reported `1776c1d` (on env; checked). O1, O1-mid, profiles, O1i/O1q/O2 family, O4q(-fix) unchanged (<=2e-10; O2-SD2 -1.1e-6). Default start now stops higher on knife-edge O2 fits, so opal-selectivity fits run default + 24 jitters, keep lowest (`fit_multistart()`): O2 family back on old points. New lower minima: O2-split -721, O3 -1255, O3-SD2 -1305, O3-all -47, O4/O4-fix -24.7 (5/25 starts), O4-all -3.0; old points were local minima (default start reproduces them). O4-fix: 886 -> 487 kt 2022, depletion 0.76 -> 0.64 (MFCL 860/0.75); vignette claims rewritten, new 'Several starts' section. O2-split/O3 best from 1/25 starts. Opened PR #28; asked user: accept lower O4 minimum as headline (recommended) or keep old point.
* 2026-12-09 18:46: PR #28 CI green, mergeable.
* 2026-12-09: user accepted the lower O4-fix minimum as swpo-alb headline (#28 unchanged; no extra starts). Started PR 7 wrap-up (sonnet) from env: wcpo-bet check, simulations/timing v5 fit, README/CLAUDE.md versions, one NEWS entry.
* 2026-12-09 23:06: user merged #23. Env worker archived (cost ~$0.89). Asked io-yft worker to merge main into #24 and swap inline checks for `check_opal_contract()`. #25-#28 already contain #23's commits; their diffs shrink to their own changes.
* 2026-12-09 23:13: io-yft worker pushed `3279799` to #24: merged main (`.gitignore` blank-line conflict), `check_opal_contract()` in 00/04/05, 00 and 04 re-run, workflow guide re-rendered; PR body updated. simulations/timing item is in PR 7.
* 2026-12-09 23:14: user merged #25 (npo-bsh); worker archived.
* 2026-12-09 23:18: user merged #26 (epo-bet); worker archived.
* 2026-12-09 23:20: user merged #27 (npo-swo); worker archived.
* 2026-12-09 23:25: wrap-up worker reported `8862c43` (main merged). wcpo-bet scripts need no opal; rtmb/00, ss3/00-02 run (ss3 run() stubbed, Windows exe; html script ends at browseURL); outputs equal committed. timing/01 now reads io-yft workflow fit (v6 after #24) with check_opal_contract(); om-inputs.rds not regenerated (<=2.3e-8). README/CLAUDE.md versions; one NEWS entry with both decisions. Tests 195 exp, 0 failures. Opened PR #29 (merge after #24, #28). #24 CI green on `3279799`.
* 2026-12-09 23:30: user merged #28 (swpo-alb); worker archived. #24 still open (wanted before #29).
* 2026-12-09 23:32: user merged #24 (io-yft); worker archived. Only #29 left.
* 2026-12-09 23:35: user merged #29 (main `c4a1ee6`); wrap-up worker archived; issue #17 closed. Devlog entry `nico/2026-12-09-sandbox-17-case-studies-opal-0.2.0.md` pushed to main (`f85ae8d`). **Complete.** Costs: orchestrator ~$12, workers ~$24.
* 2026-12-09: user asked to put the plan/status on main (PR from this branch) and delete the merged `claude/sandbox-17-*` branches; deletion refused from this session (API 403, git push --delete blocked), command given to the user.
