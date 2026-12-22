# #336 verb gaps and setup defects: worker brief (wave 3 orchestrator, 2026-12-17)

Issue: upstream #336; the text is in `../../issue-draft-28-verb-gaps-io-yft-review.md`. The evidence and reproductions are in `../248-io-yft-vignette/usability-review.md` and `idiomatic-part2.R`, on sandbox branch `claude/opal-milestone-1-248-usability`: §3, rows C1, C5, D1-D3 and D4a.

Base: upstream `dev` 2aecdde or later.
* Fork branch: `336-verb-gaps`.
* Sandbox branch: `claude/opal-milestone-1-336-verb-gaps`.

Read DESIGN §2, 5-7 and CONFIG-SPEC (the verbs, `opal_setup()` messages, and `init_from()`).

## Target (checkable)
1. **`weights()`** takes one value per target for `lambda`, `var_adjust` and `n_cap`: a vector the length of `target`, or named by fleet. It gives an `identical()` configuration to the equivalent loop, and errors helpfully on unknown names or a wrong length.
2. **`vary(..., by = by_mirror())`** takes several targets. It gives an `identical()` configuration to repeated calls.
3. **`init_from()`** stops with a classed error, naming both sizes, when an element's dimensions do not match the configuration (`par_sel` rows against fleets; vectors against their row counts). The test uses a fixture whose index series is split into mirrored fisheries; the 20-against-17 case in the review is one.
4. **`use = FALSE`:** setup compares `add_to_comp`, `n_cap` and `tails` only across rows with `use = TRUE`, in `opal_setup()` and the adapter. Any message names the right fleet.
5. **`weights(use = FALSE)` under the Dirichlet-multinomial** fixes the fleet's dispersion row (`length_comp_theta`, and `weight_comp_theta` if it applies) and restores it on `use = TRUE`. This is a table change, so it conforms to principle 1.
6. **`initial_state(initial_f = )`** sets up without a further edit. Either write a row for every fleet, or don't require one for a fleet without catch; choose one and justify it against CONFIG-SPEC.

Each defect (3-6) gets a regression test that fails on current `dev`. Show it failing, in the notes. Verbs get documented examples.

## Not in this PR
* The IO yellowfin article update. The article is in PR 332, which has not merged yet. When it merges, I'll tell you, and you'll rebase and replace the per-fleet weights loop and any workaround with the new forms. Until then, leave `vignettes/` alone.
* Named selectivity slots and natural units (#337). Stage 1b items.

## Rules
* Send a short early design message, then wait for my answer. Cover:
  * the argument forms;
  * where each check goes;
  * the choice for item 6;
  * the files you will change.
* R set-up: `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1` from sandbox main, in the background. Read this brief with `git show`, without switching that checkout.
* Test-time budget (PR 333 adds a per-file report): keep new tests fast, on small fixtures. Nothing over about 10 s per file in the default tier.
* Push the PR branch only until the pre-PR review. After any review, fixes go to `tmp-*` fork branches only.
* Before reporting ready: run the full suite with NOT_CRAN=true and OPAL_SOURCE_ROOT set, and R CMD check. The NEWS entries go in pr-draft.md.
* No `code-review` skill. Report to the orchestrator (session_01DnfY2KFsN352tQp3kpf3R6) with send_message, and never quote external text.
