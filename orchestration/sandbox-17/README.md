# Sandbox #17: case studies on opal 0.2.0 (`02a0ad2`) and R 4.6.2

Plan for opal-sandbox issue #17 and its 2026-12-04 comment. Memory:
`STATUS.md`. Per PR: `prs/<branch>/notes.md` and `pr-draft.md`. Workflow:
`opal-patches/ORCHESTRATION.md` (one worker per PR, one report each).

## Target (recorded 2026-12-09)

* opal upstream `dev` = `main` = **`02a0ad2ffcbdee4dafcd811474ed40319cb2b430`**,
  tag `v0.2.0`, `DESCRIPTION` 0.2.0, `.opal_model_scientific_version`
  `opal_model_contract_v6`. Stay on this SHA even if `dev` moves.
* R 4.6.2 (`shared/setup/install-r-opal.sh`, `OPAL_REF=02a0ad2`).
* Use this SHA in `renv.lock`, `tests.yaml`, `install-r-opal.sh`, each
  cache's session record, README/CLAUDE.md and NEWS.

## What changed in opal after the issue's baseline (`b89f1ea`, 0.1.5)

Read from opal `NEWS.md` `b89f1ea..02a0ad2`. **No numerical change to
one-phase fits with default arguments**; the contract stays v6.

* New, opt-in: `opal_fit(verbose, start, newton_steps)` (#195, #193, #178),
  `opal_jitter()`, `opal_multistart()` (#194), phases (#185-#188),
  `opal_compare()`, `opal_phase_records()`, `opal_par_index()` (#213).
  Use `opal_multistart()` (jittered starts) where a refit lands on a worse
  optimum (issue step 3); do not change the fit settings otherwise.
* Fits now store `fit$diagnostics$optimisation` (elapsed, final gradient,
  KKT-masked gradient; #181-#183): use these for the performance column.
* `opal_check()` / Newton steps: `chol()` -> `eigen()` fallback (#200);
  same results where `chol()` works.
* `opal_save()` migrates nested identities (#219); `opal_profile()` with
  `prior_mapped_only` and phased fits fixed (#223).
* Removed: `io_yft_fit_polished()` (#191); not used in the sandbox.
* The issue's earlier list still applies: #155 (v6, unrounded `lp_lf`/`lp_wf`),
  #166 (`compResidual` removed; not used here), #170 (R 4.6.2 `nlminb()`),
  #172 (atomic matmul).

## PRs (sandbox `main`), order and models

| # | Branch | Content | Model | Run time |
| --- | --- | --- | --- | --- |
| 1 | `claude/sandbox-17-env` | `renv.lock` (R 4.6.2, opal `02a0ad2`, extras), `tests.yaml` (R 4.6.2, `opal@02a0ad2`), `install-r-opal.sh` default `OPAL_REF`; a shared v6-contract check helper | sonnet | CI only |
| 2 | `claude/sandbox-17-io-yft` | scripts 00-03, 05 refit, 04 export check, 3 vignettes | opus | hours (AGE-type fits, possible second optima) |
| 3 | `claude/sandbox-17-epo-bet` | `EPO_BET_REFIT=true` 02, vignette; remove the "unreported" gap text (issue comment 3) | sonnet | ~1 h |
| 4 | `claude/sandbox-17-npo-bsh` | 03 refit (`NPO_BSH_REFIT=true`), vignette; check likelihood tables (O1 gap ~270 under 0.1.2) | sonnet | ~1 h |
| 5 | `claude/sandbox-17-npo-swo` | `NPO_SWO_REFIT=true` 02 for B7 and `sexavg`, vignette, cache test | opus | hours |
| 6 | `claude/sandbox-17-swpo-alb` | opal refits 03-06 (not the MFCL bridge), record opal in the cache, vignette | opus | hours (profiles) |
| 7 | `claude/sandbox-17-wrapup` | wcpo-bet scripts run check; README/CLAUDE.md versions; one NEWS.md entry | sonnet | short |

Order: 1 and 2 start together (2 sets `OPAL_REF=02a0ad2` itself and merges
`main` once 1 is in). Then at most two active: 3+4, 5, 6, 7 last. A worker
whose refit needs judgement it cannot settle reports; the orchestrator may
restart it on opus.

Rules for every case-study PR:

* No `NEWS.md` edits (NEWS text in `pr-draft.md`; PR 7 writes one entry).
  Top-level `README.md`/`CLAUDE.md` only in PR 7; case-study READMEs in their PR.
* SS3/MFCL bridges (`01-build-*`) are not re-run.
* `SWPO_ALB_REFIT=true` also refits MFCL in script 01: do not run 01.
* The PR body carries the comparison table: per fit, old vs new objective,
  relative change, max gradient, convergence / `opal_check()`, B0,
  SB/SB0 final, F final, elapsed (old where recorded), plus the
  opal-vs-SS3/MFCL tables. Changes beyond 1e-6 relative are explained
  (#170 `nlminb()` path, other optimum, #155 reporting). Worse optimum:
  `opal_multistart()` from jittered starts before accepting; say so in the
  vignette.
* Caches record opal `0.2.0` / `02a0ad2` (session record).
* Tests in `tests/testthat/` touching the case study pass; tolerance changes
  only with an explanation. Vignettes render (HTML, PDF where configured).

## Worker prompt (template)

> You are the worker for opal-sandbox issue #17, PR <n> (`<branch>`, case
> study <cs>). Read `CLAUDE.md` (devlog first), `opal-patches/ORCHESTRATION.md`,
> `orchestration/sandbox-17/README.md` and the issue
> (`gh api repos/N-DucharmeBarth/opal-sandbox/issues/17` and its comments).
> First start the R install in the background:
> `OPAL_REF=02a0ad2ffcbdee4dafcd811474ed40319cb2b430 bash shared/setup/install-r-opal.sh > /tmp/install-r.log 2>&1`.
> Work on `<branch>` from `origin/<base>`; push only that branch. Do not edit
> `NEWS.md`. Write `orchestration/sandbox-17/prs/<branch>/notes.md` and
> `pr-draft.md` (title, body with the comparison table, NEWS text) on your
> branch. Run long refits in the background and keep their logs. Verify
> once. Send the orchestrator (<session id>) exactly one message when the
> branch is ready or you are blocked (branch, head, base, verification,
> table summary, open questions), plus at most one early message with
> decisions and the defaults you are proceeding with. Then stop.
