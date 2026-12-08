---
date: 2026-12-08
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2FyQLnuBz1eTSPadfB
topics: [fit-roadmap, opal, multistart, phases, diagnostics]
issues: [171, 180, 184, 190, 199, 200, 213]
prs: [196, 197, 198, 201, 202, 203, 204, 205, 206, 208, 210, 211, 212, 214, 216]
title: Fit roadmap (#180-#195) merged into dev, with #199, #200 and #213
---

## What happened
* 2026-12-04 to 12-08: one orchestrator and four tracks (A fitting API, D diagnostics, P phases, Y IO yellowfin) delivered the roadmap, one PR per issue, from `f5698b4` to upstream `dev` `46c6456`. Status board: `opal-patches/fit-roadmap/STATUS.md`.
* Track A: `opal_fit(verbose =)` #195 (PR #196), `start =` / `opal_jitter()` #193 (#202), `opal_multistart()` #194 (#203).
* Track D: `opal_attach_fit(diagnostics =)` #181 (#197), gradient and KKT-masked gradient #183 (#204), elapsed time #182 (#205), and #200 (#201), the `chol()` to `eigen()` fallback.
* Track P: phases stored #185 (#198), fixed-effect phasing #186 (#206), random effects #187 (#208), `opal_phases()` and the Phased estimation article #188 (#211), then `opal_compare()` and friends #213 (#214).
* Track Y: IO yellowfin multistart generator #191 (#210) and the multiple-minima article section #192 (#212).
* #199 (Opakapaka second minimum) merged as PR #216; #207 (weekly development report) merged too.
* Copilot reviews found real points on several PRs and they were fixed in the PR (e.g. #206 phase-map level order, #203 reserved `summarise()` names).

## Decisions (and why)
* #200: CI on an Intel Xeon 6973P-C runner failed in `test-newton-polish.R`; diagnosis runs showed OpenBLAS 0.3.20's Cooperlake kernels make `chol()` fail on a positive-definite Hessian. User chose an `eigen()` fallback in code.
* #182: keep `elapsed$total` and add `elapsed$build`.
* #199: keep the higher minimum (1832.412) as bundled fit and golden reference; document the lower one as an `opal_multistart()` example.
* #188: Opakapaka as the example model. Phasing did not clearly help on IO yellowfin AGE (11/13 vs 12/13 better minimum, ~20% slower), so the article says so in one sentence.

## Gotchas / lessons
* Issue closing keywords never fire because PRs target `dev`, not the default branch `main`: the user closes issues by hand.
* NEWS.md conflicts made about half of all rebases; see the 2026-12-07 workflow entry.
* The workflow lessons (access, fork mechanics, CI diagnosis, reviews) are collected in the 2026-12-08 "Lessons from building the multi-session Claude workflow" entry.
* A CI failure on one runner type can be a library-kernel problem, not the PR (#196's first release run).

## Open threads
* Release decision continues in `opal-patches/release-0.2.0/` (see the release entries).
* Housekeeping on the fork (delete merged and `tmp-*` branches) needs the `N-DucharmeBarth` account; `HANDOVER.md` lists them.
