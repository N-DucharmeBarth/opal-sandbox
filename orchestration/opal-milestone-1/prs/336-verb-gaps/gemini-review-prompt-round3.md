You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request branch. Report only; do not change the branch.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-336 && cd opal-review-336
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-336-round2-fixes
  git diff origin/dev...fork/tmp-336-round2-fixes     # issue #336
  git checkout fork/tmp-336-round2-fixes
Read the diff in full: R/ (weights, vary, init_from, the legacy adapter, opal_setup), tests/testthat/test-verb-gaps.R, the catalogue test, dev/CONFIG-SPEC.md, man/, and vignettes/io-yft-new-interface.qmd. If R is available, run devtools::test(filter = "verb-gaps|catalogue|io-yft") with NOT_CRAN=true and OPAL_SOURCE_ROOT set to the checkout, and reproduce any claim you make.

What the PR does (issue #336, from a usability review of the IO yellowfin article):
* weights() takes one value per target for lambda, var_adjust and n_cap: a vector the length of target, or named by fleet (a named subset leaves other fleets unchanged; without target, a vector longer than 1 must be named).
* vary(..., by = by_mirror()) takes several targets.
* init_from() checks the shape of a 0.2.0 parameter list against the configuration and stops with one classed error (legacy_shape) listing every mismatched element. Before, 20 rows of par_sel for 17 fleets silently scrambled selectivity.
* Compositions switched off with use = FALSE: settings that must be shared across a component (add_to_comp, n_cap, tails) are compared only across rows in use, in opal_setup() and the adapter, and messages name the right fleet.
* A composition dispersion parameter whose fleet's rows are all use = FALSE is not estimated: opal_setup() maps it off and says so (setup_dispersion_unused). The table is not changed.
* initial_state(initial_f = ): a fleet without catch no longer needs an initial_f row; the adapter fills a fixed engine default. A fished fleet without a row is still reported.
* The IO yellowfin user article uses the vector form of weights() in place of a loop.

Intended design decisions (made by the project lead; do not report them as bugs, but do report code that does not implement them):
1. The unused-dispersion rule lives in setup, not in the verb: verbs only write tables (DESIGN.md §2 principle 1), and the table stays as the user wrote it, so use = TRUE restores estimation with no extra state.
2. Fleets without catch need no initial_f row; a fixed default is filled. The default value itself is revisited in a later stage.
3. Named selectivity slots and natural-unit selectivity values are a separate issue (#337), not this PR.
4. NEWS entries are collected by the release PR, not added here.

Already found and fixed (do not repeat):
* init_from() stopping at the first mismatched element;
* the setup_dispersion_unused wording;
* all-unused rows with differing tails accepted by setup and rejected by the adapter;
* the fished-fleet check sitting in the extended test tier;
* unnamed vectors relying on table row order;
* a missing CONFIG-SPEC §9 line.

Also found and fixed in two later review rounds (do not repeat):
* round 1:
  * opal_from_legacy configurations kept a disabled dispersion estimated;
  * init_from() accepted reshaped par_sel, partly recycled single values, and gave an unclassed error without biology;
  * phase checks ignored the unused dispersion;
  * weights() named vectors on empty components;
  * zero-length vectors and duplicated targets;
  * print() overcounting;
  * the initial_f exemption now uses positive in-calendar catch, its check is in setup, and initial_f = 0 is allowed;
* fix checks: share labels scoped per (quantity, parameter);
* round 2:
  * a new composition row inherits the distribution and the add_to_comp, n_cap and tails of the fitted rows;
  * with target = NULL and named vectors, single values apply only to the named targets.
Focus on what remains, especially in the code added by those fixes.

Review areas (examples, not a checklist):
1. Bugs: weights() with duplicated or unknown names, NA values, a target given as a group, the distribution changed in the same call; vary() with the mirror source among the targets, or with non-mirror patterns; init_from() with matrices, random-effect vectors, and lists from older 0.2.x versions; use = FALSE combined with a later distribution change; weight compositions as well as length compositions; initial_f for a fleet with catch in only some years.
2. The objective: with the dispersion mapped off, is the objective (priors included) what a user would expect? Is the article's free-parameter count right, and is its stored fit the optimum?
3. Consistency: CONFIG-SPEC, roxygen docs and error messages against the code.
4. Tests: each test fails with its code change reverted; the default tier stays fast.
5. Forward compatibility (design questions, never blocking): partitions, several composition components per fleet, and stage 1b's engine.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
