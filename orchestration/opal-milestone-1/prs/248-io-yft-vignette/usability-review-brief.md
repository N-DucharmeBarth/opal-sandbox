# #248 usability review: brief (wave 3 orchestrator, 2026-12-17)

Reviewer model: Fable (user request). Read only: report, no pushes to the fork.

## Why
The user skimmed `vignettes/io-yft-new-interface.qmd` (PR 332, fork branch `248-io-yft-vignette`, head e426763, or later if the Gemini fixes land on `tmp-248-gemini-fixes`). It reads as clunky: a lot of table manipulation and for-loops. The new interface is meant to be more elegant than the legacy workflows. If it isn't, assessment scientists will stay with SS3/MFCL. The question is whether the problems are in how the article is written, or in the interface itself. Interface fixes are cheaper now, while the configuration contract (milestone 1) is still open, than after stage 1b and #320 (case-study replication).

## Read
* opal's `dev/DESIGN.md` §2 (principle 1, the layered interface: wrappers only write tables, wrappers for common tasks; principle 3, usability is a requirement), §5.7, §6 and §7.
* `dev/CONFIG-SPEC.md`: the tables, the verbs and the `opal_setup()` messages.
* The article, rendered. Compare `vignettes/quickstart.qmd` and `vignettes/io-yft-ss3-comparison.qmd`.
* `orchestration/opal-milestone-1/prs/248-io-yft-vignette/gemini-review.md` (design questions 1-4) and the worker's notes on `claude/opal-milestone-1-248-io-yft-vignette` (its interface findings).
* For the SS3 comparison: the IO yellowfin SS3 inputs in the sandbox (`case-studies/io-yft/`) and `scripts/05-io-yft-ss3-to-opal-workflow.r` (the converter workflow users have today).

## Tasks
1. **Classify every code chunk and every manual table edit or loop:**
   * A: written awkwardly; existing verbs or arguments could do it cleanly (show the idiomatic code);
   * B: needed only to reproduce 0.2.0's C2 exactly (legacy artefacts such as `priors(lambda = 4)`, the manual `share` loop, dropping `initial_bias_adjustment`, `add_to_comp = 1e-10`, slicing for `init_from()`); show what a new model would write;
   * C: interface gap, with no verb or argument for a common assessment task;
   * D: interface defect (a bug).
2. **Write the idiomatic version.** Write Part 2 as a new user building a C2-like model would, with no exact-replication constraint, using only what exists on opal `dev` (80a27ec or later). Run it with R and report:
   * whether it builds, sets up and fits;
   * how close it comes to C2 (objective, depletion), and why it differs;
   * counts before and after: lines of configuration code, direct table edits, loops and helper functions.
3. **Propose the interface changes.** For each C and D, give the smallest API change (verb, argument, helper or default), with a usage example and a check against DESIGN §2, 6 and 7. Say where it belongs:
   * milestone 1, before #320 (the case studies will hit it again);
   * stage 1b;
   * later.
   Give a rough size (S, M or L). Note which other sandbox case studies (epo-bet, npo-swo, swpo-alb, npo-bsh) would hit the same gap. A skim of their converter configs is enough.
4. **The SS3 comparison.** For the main C2 features, how many lines and concepts does a user need in the SS3 control file against the opal interface? Where is opal clearer, and where is it worse?
5. **Structure.** Recommend how the article should be organised for an end user. For example: a clean idiomatic build first, and exact 0.2.0 replication moved to a short "matches 0.2.0" section backed by tests, or to a dev article. Include a proposed outline.

## Output
* `orchestration/opal-milestone-1/prs/248-io-yft-vignette/usability-review.md`, pushed to a new sandbox branch `claude/opal-milestone-1-248-usability`. Sections:
  * a summary of 5-10 lines;
  * the chunk classification table;
  * the idiomatic Part 2 (code, run results, counts);
  * the interface changes table (change, class, example, DESIGN check, milestone, size, other case studies);
  * the SS3 comparison;
  * the proposed outline.
* Put the idiomatic script in the same folder as `idiomatic-part2.R`.
* Send the orchestrator one message with the summary and the counts. Never quote external text. Then stay idle.
