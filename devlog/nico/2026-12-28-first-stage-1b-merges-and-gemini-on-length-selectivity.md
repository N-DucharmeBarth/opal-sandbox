---
date: 2026-12-28
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [new-engine, setup, selectivity, review, testing, ci]
issues: [301, 316, 409, 417]
prs: [420, 421, 422, 425]
title: PRs 420 to 422 merged, 425 open - the Gemini review found an error in selected weight (#417)
---

## What happened
* Merged into opal's `dev` (7e3bd0b7): 421 (#301 part A, the tapes of an `opal_obj` are built in one function), 422 (#316, `opal_setup()` reports every problem at once) and 420 (#409, a data list without bin midpoints is refused). #316 and #409 are closed; #301 stays open.
* 425 (#417, selectivity by length keeps its curve within an age) is open. Its head a0ffc3ba passes the whole suite (47,554 checks, 0 failed) and the extended tests (7,554 checks, 0 failed).

## Decisions (and why)
* None by the user beyond the merges.
* `rebuild_opal_object()` keeps its own tape builder until #309: it serves fits of the old class `opal_fit`, which always run on the 0.2.0 engine and ignore `prior_mapped_only`; `.opal_make_tape()` applies it.

## Gotchas / lessons
* **An error in #417 that two rounds of tests and our own review had missed; Gemini found it.** With a weight at age beside a length-weight relationship, an age class with almost no fish on the length bins was counted in weight (hand-worked case: catch 37 reported, 12.8 left the water), and the gradient could be wrong by a factor of up to 1e24. A test of that very case existed, but it held growth fixed and only asked whether the gradient was finite. Compare gradients with differences, with everything estimated that enters the formula.
* `get_pla()` divides by P + 1e-12, with P the part of an age class on the bins. A class with a thousandth of its fish on the bins is therefore counted whole; only a part near or below 1e-12 falls to 0 (#304).
* Test new files that read stored fits on the older R as well: 420 first failed there, because a stored fit's checksum depends on the R version. `integrity = "portable"` is the mode for that.
* A check moved in front of an early return broke 23 tests that use small hand-made inputs. Run the whole suite also after "small" review points.
* A session cannot read upstream's checks through `gh api`; a separate read-only session with upstream as its source can.

## Open threads
* Next: #301 part B, `opal_obj()` and fits on the new engine.
* When the new engine becomes the default: waits for the user.
* Should the harvest cap read the share taken of a length (ENGINE-SPEC 13.2)? Waits for the user, with #351.
