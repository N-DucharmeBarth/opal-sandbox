---
date: 2026-12-30
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [recruitment, bias-adjustment]
issues: [377, 361, 373]
prs: [434]
title: opal_tune_sigma_r() is merged
---

## What happened
* opal pull request 434 merged, #377 closed. `opal_tune_sigma_r(fit, method = "update" or "ss3")` finds `sigma_r` for penalised fits between refits.
* Simulated Opakapaka data, 120 sets: 119 answers, on average 1 to 6% low with `"update"`, 1 to 11% with `"ss3"`. Bundled bigeye model: 0.786 and 0.784.

## Decisions (and why)
* Two points of #377 move to #361: a deviation shared by years counts once, and `init_from()` takes the bias adjustment along (#373).

## Gotchas / lessons
* A deviation at its bound has a bias adjustment of 0 there and not beside it. The function then goes to and fro, and one case gave 2.692 for 2.737 with a standard error far too small. It now stops and says to widen the bounds.
* The last faults were found by a reviewer who calculated the answer in another way, not by the tests.

## Open threads
* The port to the new engine comes with #361.
