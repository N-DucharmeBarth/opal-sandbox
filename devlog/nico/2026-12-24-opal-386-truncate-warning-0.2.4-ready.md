---
date: 2026-12-24
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2JqmnMX5ckE6WEs1Fo
topics: [compositions, release, review]
issues: [380, 359, 368, 369]
prs: [386]
title: PR 386 merged - warning about truncated composition tails; 0.2.4 ready after the Gemini review
---

## What happened
* PR 386 (#380, stays open): opal warns when `tails = "truncate"` meets fish outside the size range. 0.2.x adds these fish to the end bins of the data only, not of the prediction. No result changes. Also in 0.2.4.
* Gemini review of the whole release: numbers identical to 0.2.3, stored fits read on Windows without needless warnings; 1 blocking finding, 3 to fix, 6 small. All fixed. `release-0.2.4` is at a582724a: 9009 passed, 0 failed, 4 skipped; package check clean.

## Decisions (and why)
* User, 2026-12-23: the new engine keeps both settings, `"accumulate"` the default; `"truncate"` drops the fish on both sides. The old behaviour stays under the legacy preset only.
* opal warns when integrated or sampled deviations share a value and the bias adjustment is above 1/m: mean recruitment is then too low (6.5 to 12.6% in the examples). No bundled model gets the warning.
* User, 2026-12-23: 0.2.4 is released as soon as it is ready.

## Gotchas / lessons
* A new check that only informs stopped `opal_fit()` on a time step of 12.5, which 0.2.3 fitted. Our test replaced the inner function by an error, so the code after it never saw bad data. Test such checks with real bad input and compare with the released version: 8 of 187 calls stopped, none now.
* Look for an existing use before you rename a condition class: the first new name was already an error's.
* `R CMD check` in a cloud container needs `_R_CHECK_FORCE_SUGGESTS_=false` (`quarto` is not installed).

## Open threads
* The user opens, merges and tags the release; then `main-into-dev-0.2.4`, which also brings the fixes to dev.
