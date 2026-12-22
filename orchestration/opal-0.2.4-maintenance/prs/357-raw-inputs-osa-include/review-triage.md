# Triage of review.md (orchestrator, 2026-12-22)

Head reviewed c418504d. Fixes on fork branch `tmp-357-review-fixes`, one commit; the PR branch moves after the reviewer's fix check.

| Finding | Ruling |
| --- | --- |
| S1 opakapaka called ready | Fix: only `"opal_baseline"` is ready; `"opakapaka"` is raw inputs too, see `opaka_quickstart_inputs()`. Test that what the text calls ready builds (watch its time and memory; an existing test that builds it is enough if named). The issue text has the same error: say so in the PR text. |
| S2 article link | Fix: name `dev/vignettes/bet.qmd` in the repository, or drop it. Check the other two help pages too. |
| S3 port to `main` | Not here. Goes to the release brief (`release/port-notes.md`). |
| S4 two untested behaviours | Add both tests. |
| N1 "no list that builds today changes" | Correct the PR text with the two exceptions. No code change. |
| N2 edge length against `n_len` | Fix: the classed error when `n_len` is given and differs from the length of the edges. |
| N3 help of `opal_update()`, `opal_build()` | Fix. |
| N4 `log_L2` | Fix. |
| N5 pr-draft | Fix: commits, counts at the final head, and the claim about reverted tests. |
