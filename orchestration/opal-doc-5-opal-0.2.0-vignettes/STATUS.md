# opal-documentation #5 (vignettes on opal 0.2.0, IO YFT case study): status

Plan: `README.md` in this folder. The orchestrator keeps this file.

| Item | State | Branch @ head | PR | Notes |
| --- | --- | --- | --- | --- |
| D1 renv -> opal 0.2.0, opakapaka vignette | open | `5-opal-0.2.0` @ `fc95d22` (base `3f9bca5`) | #6 | reviewed + fixed; worker archived |
| D2 IO YFT vignette + About/home text | ready to open (after #6 merges) | `5-io-yft-vignette` @ `cf1a27e` (on `fc95d22`) | | reviewed + fixed; worker archived |

## Log

* 2026-12-09 23:41: orchestrator started (session_01DnfY2FX45B5usdpLYaHVot). Upstream `main` = `3f9bca5`.
* 2026-12-09 23:42: reader (Haiku, upstream source, session_01DnfY2FXiWWFUPjTBjHKe9C; ~$0.02) read #5; my prompt had a garbled target id, so it did not send; output read from its transcript; archived. Snapshot in `issue-draft-doc-5.md`.
* 2026-12-09: user forked to N-DucharmeBarth/opal-documentation; attached with push and cloned. Plan written (two PRs, D1 then D2); waiting for the user's decisions on the open questions.
* 2026-12-09 23:48: per the #228 orchestrator (user-approved layout), moved this folder from `opal-patches/doc-5-opal-0.2.0-vignettes/` to `orchestration/opal-doc-5-opal-0.2.0-vignettes/`; .gitignore rules dropped (main whitelists `orchestration/`).
* 2026-12-10: correction: opal 0.2.0 needs RTMB >= 2.0 (site locks 1.9); D1 also bumps RTMB, TMB, RTMBdist, Matrix. User approved the plan and all defaults: SC22 WP/presentation kept as submitted; IO YFT page from opal's `io-yft-ss3-comparison`; two PRs D1 then D2; Actions on the fork (user enables); R stays 4.5.2 (pages render from saved fits; the worker runs the full code once with 0.2.0 and the page states the versions). D1 worker started (Opus, session_01DnfY2KY1UVtvsNNQirrWfw; notes branch `claude/opal-doc-5-worker-d1`).
* 2026-12-10 00:11: user enabled Actions on the fork.
* 2026-12-10 03:33: D1 worker reported: `5-opal-0.2.0` @ `9567213` (1 commit on `3f9bca5`; checked ancestor, head; 6 files: renv.lock, opakapaka.qmd, 3 new caches in `cached/opakapaka-0.2.0/`, WP 7 lines compat-only). Tmp render run 48444465782: before/after both OK; WP and presentation text identical, one image differs (unseeded `sample()` in the WP's PPC panel; changes every render). Decision: RE fit starts from FE estimates (from the original start `opal_fit()` errors "obj does not reproduce opt$objective"; possible opal issue). Live site already installs RTMB 2.0 (main locks 1.9). `tmp-5-render` needs deleting by the user. Notes merged here. Pre-PR reviewer started (Opus, session_01DnfY2JoQ9z9qSRViSa7Ub7, branch `claude/opal-doc-5-review`). Worker kept alive as fixer.
* 2026-12-10 03:56: reviewer reported (archived; ~$4.60, ~22 min): 0 blocking, 2 should-fix (S1 opal_fit() checks attribution: estimability not in `passes`, biology checks omitted; S2 cache-miss path can save a failing RE fit, warnings hidden), 6 nits. WP compat-only, MCMC rds identical, lock coherent on R 4.5.2, RE-start explanation reproduced and correct. Sent to the D1 worker as fixer: S1, S2, N1-N3; N5 skipped; N4 -> opal issue draft `issue-draft-opal-attach-fit-re.md`; N6 (tmp-5-render delete) to the user with the open-PR command.
* 2026-12-10 04:03: fixer (D1 worker) pushed `fc95d22` (ff on `9567213`, opakapaka.qmd only; checked): S1, S2, N1-N3 done; opal issue draft `issue-draft-opal-attach-fit-re.md` (reproduction re-run with 0.2.0). Local render OK (cache hit). Worker archived. Open-PR command, tmp-5-render delete and the opal issue sent to the user.
* 2026-12-10: user widened D2: also refresh About (`assets/about.qmd`) for 0.2.0 and add a 'Case studies use opal 0.2.0' line on the homepage (plan updated). D2 waits for D1's merge.
* 2026-12-10 19:22: D2 worker started (Sonnet, session_01DnfY2Gn3F4EHUW4No7XsDu), branching from D1's final head `fc95d22` (plan default), notes branch `claude/opal-doc-5-worker-d2`.
* 2026-12-10 19:57: user opened D1 as upstream PR #6. Sent the user the gh command for the opal issue draft.
* 2026-12-10 20:00: D2 worker reported: `5-io-yft-vignette` @ `8f1953f` (1 commit on D1's `fc95d22`; checked; 4 files: new io-yft.qmd, _quarto.yml, index.qmd, about.qmd; also fixed About's broken WP link). Tmp render run 48632223168 OK. `tmp-5-render-d2` needs deleting by the user. Notes merged. Pre-PR reviewer started (Sonnet).
* 2026-12-10 20:03: D2 reviewer (Sonnet, archived; ~$0.86, ~2 min) : 0 blocking, 3 should-fix (io-yft callout says stored results made with 0.2.0 but cache records 0.1.5; About claims simulation-based model checking, not in 0.2.0; homepage 'Case studies use opal 0.2.0' wrong for SC22/IO YFT caches), 3 nits (none needed; sandbox repo is public). Could not read the tmp render run (fork not attached for API); the worker's artifact check stands. Fixes sent to the D2 worker.
* 2026-12-10 20:05: D2 fixer pushed `138eb6a` (ff on `8f1953f`; checked: 3 files, no 'simulation-based' or 'Case studies use' left). Worker archived. Checklist sent to the user: merge #6, open D2 (after #6), delete both tmp branches.
* 2026-12-10: user noticed the IO YFT card would show `bet.png` (card backgrounds are by position in components.css). User supplied an IO regions map; orchestrator committed it as `assets/images/io-yft.png` + CSS for card 4: `5-io-yft-vignette` @ `cf1a27e` (ff on `138eb6a`). PR draft updated; open command unchanged.
