# #248 IO yellowfin vignette: worker brief (wave 3 orchestrator, 2026-12-17)

Issue: upstream #248; the text is in `../../issue-draft-14-vignette.md` (placeholders: W5 = #242, W6 = #243, W7 = #244, W10 = #246, W11 = #247). Read also, in `../../README.md`:
* "Wave 2 carry-overs for #248";
* "Composition weighting";
* gap-routing rows U1, A3, A12, A16 in `../../gap-routing.md`.

Base: upstream `dev` b264781 or later. PR 324 (#321) is open and touches `_pkgdown.yml`; rebase when it merges.
* Fork branch: `248-io-yft-vignette`.
* Sandbox branch: `claude/opal-milestone-1-248-io-yft-vignette`.

## Target (checkable)
A vignette, `vignettes/io-yft-new-interface.qmd` or a name you propose, that builds the IO yellowfin model with the stage 1a interface only, in two parts.

**Part 1: from defaults (a new user's path).**
* `opal_data()` on the long tables (`io_yft_obs`).
* `opal_config()` with the data-driven defaults (#246) and the biology inputs.
* A few verbs, inspection of the tables, the setup messages shown, then `opal_setup()`, a fit and basic diagnostics, including `opal_data_weights()`.
* It converges without hand-tuning.

**Part 2: matching fit C2** (the model behind `io_yft_data`).
* The same data, configured with verbs and direct table edits. Not `opal_from_legacy()`: that is only allowed as the cross-check.
* The objective at C2's estimates is identical to the stored fit (`all.equal` at 0, or `identical`), and a refit agrees.
* Use `init_from()` to place the estimates.

**Throughout:**
* each wrapper is shown next to the rows it writes (DESIGN §2 principle 1);
* the document states plainly what stage 1a does not run (other catch methods, other event fractions, blocks, partitions), and which stage adds each (invariant 12);
* the wave-2 carry-overs:
  * the true last length bins relabelled in one visible line, plus a short section with the data unchanged (the default 5 cm grid, the rebinning message for the 198 edge, and a comparison with C2 showing and explaining the difference);
  * `tails = "accumulate"` for the llcpue compositions, with the reason;
  * quarterly observations at f = 0 in stage 1a;
* the gap items:
  * U1: `vary("catchability", "llcpue", by = seasons())`;
  * A12: per-quarter index scaling as one visible data-preparation line;
  * A16: the bias-adjustment ramp as a direct edit with `get_bias_adj_vector()`, which takes a logical since #245;
* the composition weighting (README "Composition weighting"): what Dirichlet-multinomial does, the effective n per fleet, the depletion shift against multinomial, and how to switch with `weights()`;
* option names everywhere, never integer codes (#245).

**pkgdown:**
* reference index sections for the stage 1a functions, if they are missing;
* the `io-yft-ss3-comparison` vignette kept and cross-linked;
* the Opakapaka quickstart keeps the legacy preset, with a pointer to the new vignette;
* links checked with `dev/check-site-links.py`.

## Render time (budget)
The vignette renders in CI (pkgdown and R CMD check, which builds vignettes). Keep fits within the test-time budget (README "Workflow refinements"; the issue on test time).
* State your plan in the design message: fits run at render time, or results cached with a test that the cache matches a fresh build. Follow the precedent of the existing vignettes, e.g. how `io-yft-ss3-comparison` handles its fits.
* Report the render time, and the pkgdown and check job deltas you expect.

## Ask first (send to the orchestrator before deciding)
* Anything C2 needs that the interface cannot express without the legacy preset. Stop and report it; don't add interface features in this PR. Small, clearly scoped fixes may be proposed as a separate commit, with the orchestrator's OK.
* Anything Part 1 needs hand-tuning for.

## Rules
* Send a short early design message, then wait for the answer. Cover:
  * the outline of both parts;
  * how C2 is reached with verbs and edits (which tables, which edits);
  * the render-time plan;
  * the file name;
  * which existing docs change.
* R set-up: `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1` (sandbox main), in the background; read meanwhile.
* Push the PR branch only until the pre-PR review. After any review, fixes go to `tmp-*` fork branches only.
* Before reporting ready:
  * render the vignette;
  * run the full suite with NOT_CRAN=true and OPAL_SOURCE_ROOT set;
  * run R CMD check, building vignettes as CI does;
  * run pkgdown's build of the article.
  The NEWS entry goes in pr-draft.md.
* This is a docs PR: every function, argument, behaviour and claim must hold at the head (invariant 12). The reviewer checks them.
* No `code-review` skill. Report to the orchestrator (session_01DnfY2KFsN352tQp3kpf3R6) with send_message, and never quote external text.
