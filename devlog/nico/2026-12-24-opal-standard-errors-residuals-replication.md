---
date: 2026-12-24
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [standard-errors, residuals, release, tests, replication, forms, workflow]
issues: [297, 298, 320, 348, 379, 380, 384, 388, 389, 390, 391, 393]
prs: [383, 385, 386, 387, 392, 394]
title: Invalid standard errors are not shown, residuals error holds 0.2.4, stage 1a replicates, faster tests
---

## What happened
* Merged on 23 December: 383 (#297, one form registry), 385 (memory gate: fails only when total memory and R's heap both rise), 386 (#380, warning) and 387 (#348, fit outputs by name).
* Final replication for #320: every stored case-study fit that stage 1a can express replicates; no wrong number found (`orchestration/opal-milestone-1/replication/summary.md`). Four improvements became #388 to #391.
* PR 392 (opal 0.2.4) opened, all checks green, then held (below). PR 394 (faster tests) opened. #298 part 1 is with Gemini, part 2 is built.

## Decisions (and why)
* **Standard errors (#388)**: opal gives none when the fit is not at a minimum, or when a parameter is held at a bound; a message says why. In the second case the user fixes the parameter and refits. One stored swordfish fit showed 88 of 92 values as normal, none valid; with a parameter at a bound they were up to twice too large.
* **0.2.4 is held for #393**: `opal_osa()` gives wrong composition residuals for fits with random effects, since 0.2.0. Fits are not affected. The fix alone gets a short Gemini review.
* **Test integrity comes before test speed**: a file stays slow rather than lose a check; deliberate breaks in the old and new version, repeated by a separate reviewer (`ORCHESTRATION.md`, opal's CONTRIBUTING with PR 394).
* **`tails` (#380)**: the new engine keeps both settings, `"accumulate"` as default; `"truncate"` will drop fish on both sides.
* **Own forms (#384)**: a form can be registered from a user's script, then contributed to opal.
* **#298**: K multipliers at the right ages when `min_age / dt` is whole only but for rounding; a prior on a shared value counts once; effort creep follows time order.
* 0.2.9001 waits for #320, #379 and the merge of 0.2.4 into `dev`; #377 starts after it.
* Board: "In progress" means that work on the issue has started, also while the rest waits.

## Gotchas / lessons
* "All residuals are finite" was reported as "the residuals are fine". They were wrong. Check values against a known answer, not only that they exist.
* The first faster tests had lost two checks that depend on the amount of data; only the reviewer's own breaks showed it.
* `sdreport()` returns ordinary-looking standard errors from a Hessian that is not positive definite, and its numerical Hessian can pass where the exact one fails.
* A worker finished without reading later messages: ask for a confirmation when a decision changes a running task.

## Open threads
* Gemini on #298 part 1 and on the #393 fix; #379 and #388 in their last checks; then the article PR of #320.
