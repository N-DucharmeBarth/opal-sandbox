---
date: 2026-12-18
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [verbs, setup, validation, legacy, performance, reviews]
issues: [336]
prs: [341]
title: PR 341 merged - verb gaps and setup defects from the IO yellowfin review
---

## What happened
* PR 341 (#336) merged into dev (361e3e9). It covers the gaps and defects found by the #248 usability review.
  * weights() takes per-fleet vectors, named or positional. With target = NULL, named vectors apply the whole call to the named targets only. New rows inherit the component's distribution and options from its fitted rows.
  * vary(by = by_mirror()) takes several targets.
  * init_from() checks shapes and recycles single values, listing every mismatched element in one legacy_shape error.
  * use = FALSE compares shared options only across the fitted rows.
  * Setup no longer estimates a dispersion parameter whose data are all switched off (setup_dispersion_unused), through one effective-estimate rule in setup, keyed by (target, group), with share labels scoped per parameter.
  * Fleets without positive in-calendar catch need no initial_f row, and initial_f = 0 is allowed.
* The IO yellowfin article uses the vector weights() call and a single vary() call for its mirrors.
* CI's R-side gates (#319) caught a +45% opal_setup() time regression on opakapaka: the fished-fleet check placed every catch row on steps, twice per setup. The fix (place catch only for fleets lacking an initial_f row) brought setup back to dev.

## Reviews, by source
* Claude pre-PR: 4 should-fix, 6 nits.
* Fix checks: one blocking share-label scoping bug.
* Gemini round 1: 4 blocking, 5 should-fix.
* Opus stand-in round 2 (fresh context): 3 should-fix in the new-row path.
* Gemini round 3: 2 new blocking bugs (legacy import with a fleet already off; calendar against model years with year_start_month = 10).
* All were fixed, with tests that fail before the fix.

## Decisions (and why)
* The unused-dispersion rule lives in setup, not in the verb, so the tables stay as written and use = TRUE needs no restore.
* Named vectors limit the whole call to the named targets (CONFIG-SPEC's "other targets unchanged").

## Gotchas / lessons
* Gemini kept finding entry-path bugs (legacy imports, calendar edge cases) that Claude rounds missed. The fresh-context round 2 found bugs in code the first fixes added. Both kinds of reviewer diversity paid off. This led to reviewer prompt v2.
* Each new setup check costs every setup call. Compute once, and skip when there's nothing to check.
