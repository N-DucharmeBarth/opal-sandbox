---
date: 2026-12-22
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [stage-1b, compositions, dirichlet-multinomial, catchability, bias-adjustment, release, workflow]
issues: [296, 300, 302, 307, 337, 347, 348, 350, 351, 356, 357, 358, 359, 361, 364, 365, 369]
prs: [353, 354, 355, 367, 370, 371, 372]
title: Engine decisions after the design review; wave 3 fixes merged
---

## What happened
* Merged: 353 (#337 follow-up), 355 (#350 attach retry), 354 (#347 setup and start messages). Opened: 370 (#356, #358), 371 (#307), 372 (#357, #349).
* Gemini reviewed 307, 356, 357, 359 and, for consistency, DESIGN with ENGINE-SPEC (6 blocking, 9 should-fix). No earlier decision was reversed.
* The user went through the open engine questions one at a time.

## Decisions (and why)
Default preset of the new engine; the legacy preset keeps its results.
* **Dirichlet-multinomial: unrounded data**, as Stock Synthesis. Rounding changes nothing for whole fish, but 1,000 fish scaled to 5 gave an SD of 1.6 instead of 4.0. 0.2.4 only says so where it matters (#369).
* **Its constant on the predictions only**, a documented difference from Stock Synthesis, which adds it to the data too (4.04-4.13 against 3.99-4.01 at the default constant; empty bins can be skipped, 26-39% off the gradient time). The other likelihoods keep both sides.
* **One function per likelihood** for fitting, simulation and residuals. A shortcut is a branch used for fitting only.
* **A recruitment deviation fixed at a value other than 0 keeps its bias adjustment**; at 0 it has none.
* **The prior of a shared value counts once** (it is one parameter).
* **The infeasible-catch penalty reads what the cap reads**: the largest harvest rate at age, summed over fleets. The old sum charges catch that can be taken.
* **Default prior on the uncentred q: lognormal SD 5, not 1.5.** It is also a prior on B0, and every index adds one. To be tested on real models in #302.
* **`a50`, `a95_minus_a50`** for age-based selectivity (#348).
* 0.2.4: `opal_bias_adjust()` refits once by default and refuses shared deviations until #361 treats them properly.
* **Credit**: borrowed code, equations and design ideas are credited where they are used (opal's CONTRIBUTING).

## Gotchas / lessons
* PR 354's memory check failed and the user saw it first. A branch is ready only when every check on its final head has been read.
* State costs, including speed, before asking for a decision. One was reopened because the cost came afterwards.
* My first rounding table was for samples scaled down, not for real samples of that size.
* An RTMB object that skips empty bins when fitting still simulates whole samples: the data class tells the function what it is doing. I had said the opposite.
* `Rscript` is not on the PATH of the user's Git Bash; scripts must find R.

## Open threads
* 359 and #369 to open; 296 opens after 367; Gemini is reviewing ENGINE-SPEC on its own.
* Penalty scale and sharpness of the cap: MCMC test in #351.
* What blue shark needs from stage 9 by April.
