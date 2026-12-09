# Sandbox #17 status

Plan: `README.md`. Target opal `02a0ad2` (0.2.0, v6), R 4.6.2.

| PR | Branch | Worker | State |
| --- | --- | --- | --- |
| 1 env | `claude/sandbox-17-env` | sonnet session_01DnfY2GgFysywMDiKovCxdo | PR #23 open (`d74bb66`) |
| 2 io-yft | `claude/sandbox-17-io-yft` | opus session_01DnfY2HvoNcTQ9jWHgooDSy | working |
| 3 epo-bet | `claude/sandbox-17-epo-bet` | - | queued |
| 4 npo-bsh | `claude/sandbox-17-npo-bsh` | - | queued |
| 5 npo-swo | `claude/sandbox-17-npo-swo` | - | queued |
| 6 swpo-alb | `claude/sandbox-17-swpo-alb` | - | queued |
| 7 wrap-up | `claude/sandbox-17-wrapup` | - | queued |

## Log

* 2026-12-09: orchestrator started. Recorded target `02a0ad2` (upstream `dev` = `main` = `v0.2.0`). NEWS `b89f1ea..02a0ad2`: no numerical change for default one-phase fits. Plan written; plan message sent to the user.
* 2026-12-09: user: split and models OK; orchestrator opens the sandbox PRs when a worker's branch is ready, user reviews and merges. Workers do not write devlog entries (CLAUDE.md); orchestrator writes one per wave. Started PR 1 (env, sonnet) and PR 2 (io-yft, opus).
* 2026-12-09: io-yft worker defaults (accepted): cache `session` records `opal_sha` from RemoteSha, else env `OPAL_SHA` (R CMD INSTALL leaves RemoteSha empty; PR 7 or later PRs may reuse); inline v6 checks marked for PR 1's helper; 04 compared with opal `io_yft_*` then `opal-export/` restored; 00's `opal_data/` not committed; script 01 `laa_*` rows dropped and reported if the local `opal_model()` patch no longer applies.
* 2026-12-09: PR 1 worker reported `claude/sandbox-17-env` @ `3ef4b6e` (on main `644497b`; 5 files: renv.lock, tests.yaml, install-r-opal.sh, `check_opal_contract()` + test). Tests 0 failures locally. Open: tests.yaml installs FLCore/FLR4MFCL unpinned; helper to be called by case-study PRs. notes/pr-draft were gitignored on main: asked the worker to add the `orchestration/` whitelist to .gitignore in PR 1 and commit them; told io-yft worker the same.
* 2026-12-09: PR 1 head `d74bb66` (adds .gitignore whitelist, notes, draft). Opened sandbox PR #23; subscribed to its activity. User to review and merge.
* 2026-12-09 09:06: PR #23 CI green (testthat), mergeable. Waiting for user review/merge.
