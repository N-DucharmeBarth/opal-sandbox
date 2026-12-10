# opal-documentation #5 (vignettes on opal 0.2.0, IO YFT case study): status

Plan: `README.md` in this folder. The orchestrator keeps this file.

| Item | State | Branch @ head | PR | Notes |
| --- | --- | --- | --- | --- |
| D1 renv -> opal 0.2.0, opakapaka vignette | in progress | `5-opal-0.2.0` | | Opus worker session_01DnfY2KY1UVtvsNNQirrWfw |
| D2 IO YFT case study vignette | planned; after D1 merges | `5-io-yft-vignette` | | Sonnet worker |

## Log

* 2026-12-09 23:41: orchestrator started (session_01DnfY2FX45B5usdpLYaHVot). Upstream `main` = `3f9bca5`.
* 2026-12-09 23:42: reader (Haiku, upstream source, session_01DnfY2FXiWWFUPjTBjHKe9C; ~$0.02) read #5; my prompt had a garbled target id, so it did not send; output read from its transcript; archived. Snapshot in `issue-draft-doc-5.md`.
* 2026-12-09: user forked to N-DucharmeBarth/opal-documentation; attached with push and cloned. Plan written (two PRs, D1 then D2); waiting for the user's decisions on the open questions.
* 2026-12-09 23:48: per the #228 orchestrator (user-approved layout), moved this folder from `opal-patches/doc-5-opal-0.2.0-vignettes/` to `orchestration/opal-doc-5-opal-0.2.0-vignettes/`; .gitignore rules dropped (main whitelists `orchestration/`).
* 2026-12-10: correction: opal 0.2.0 needs RTMB >= 2.0 (site locks 1.9); D1 also bumps RTMB, TMB, RTMBdist, Matrix. User approved the plan and all defaults: SC22 WP/presentation kept as submitted; IO YFT page from opal's `io-yft-ss3-comparison`; two PRs D1 then D2; Actions on the fork (user enables); R stays 4.5.2 (pages render from saved fits; the worker runs the full code once with 0.2.0 and the page states the versions). D1 worker started (Opus, session_01DnfY2KY1UVtvsNNQirrWfw; notes branch `claude/opal-doc-5-worker-d1`).
* 2026-12-10 00:11: user enabled Actions on the fork.
