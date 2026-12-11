---
date: 2026-12-10
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2FX45B5usdpLYaHVot
topics: [docs, website, opal-documentation, vignettes, workflow, orchestration, review]
issues: []
prs: []
title: "opal-documentation #5: site on opal 0.2.0, IO yellowfin case study (PRs #6, #7)"
---

## What happened
* opal-documentation (Quarto site, deployed to Posit Connect on every push to `main`) #5 done in two PRs from the new fork `N-DucharmeBarth/opal-documentation`: #6 (`renv.lock` -> opal 0.2.0 + RTMB 2.0/TMB/RTMBdist/Matrix; 'opakapaka vignette on the 0.2.0 API with new caches in `cached/opakapaka-0.2.0/`) and #7 (IO yellowfin page from opal's `io-yft-ss3-comparison`, menu, home card, About refresh). Upstream `main` = `415c163`. Plan and log: `orchestration/opal-doc-5-opal-0.2.0-vignettes/` (branch `claude/opal-doc-5-orchestrator`).
* Opus worker D1 (~$12), Opus reviewer (~$4.60), Sonnet worker D2 (~$1.30), Sonnet reviewer (~$0.86), Haiku reader (~$0.02).
* Opal issue drafted (`issue-draft-opal-attach-fit-re.md`): `opal_fit()` on a random-effects model errors "obj does not reproduce opt$objective" because the fresh runtime is first evaluated at the start; D1's RE fit starts from the FE estimates instead (same optimum).

## Decisions (and why)
* SC22 working paper and presentation kept as submitted (WCPFC record): old caches untouched, WP reads the MCMC fit from the repository copy; before/after render showed identical text.
* R stays 4.5.2 in the deploy: pages render from saved fits; the worker runs each page's full code once with 0.2.0 so the shown code works, and pages state which opal made their stored results (the IO YFT bundle in opal 0.2.0 was made with 0.1.5).
* No PR CI in that repository, so each worker ran a render-only copy of the deploy workflow on a `tmp-*` fork branch.

## Gotchas / lessons
* Check the package's DESCRIPTION, not only "imports present": opal 0.2.0 needs RTMB >= 2.0.
* Reviewers caught over-claims in version and feature text twice (estimability not part of `opal_fit()`'s checks; "simulation-based model checking" and "Case studies use 0.2.0" both untrue). Text claims need the same checking as code.
* Homepage card backgrounds are set by position (`nth-child`) in `components.css`; a new card inherits whatever image is in that slot (the user spotted a bigeye photo on the yellowfin card).
* Do not push the fork's `main`: with Actions on, it would run the deploy workflow without secrets. Ref deletes are refused from sessions; the user deletes `tmp-*` branches.
* A garbled send-target in the reader prompt made it hold its report; read it from `list_events` instead.

## Open threads
* Post the opal issue draft (optional, user).
* The live site already installed RTMB 2.0 under the old lock; WP PPC panel uses an unseeded `sample()` (changes each render).
