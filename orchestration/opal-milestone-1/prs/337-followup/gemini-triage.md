# Gemini triage: opal PR 353 (2026-12-22)

Review: `gemini-review.md`. Checked against the code by the orchestrator: all findings accepted.

| Finding | Decision |
| --- | --- |
| B1 `opal_estimates(fit, cfg)` ignores the recorded `dt` and `length_units` | fix as suggested; compare fleets too; the "does not record dt" text only when it is not recorded |
| S1 stale `sel_versions` after `opal_update(map = , parameters = )` | fix: treat the versions as unknown when fleets that share one no longer share map and fixed values; profiles must keep their labels |
| S2 fallback rows: `version` not NA, malformed at-bounds label | fix as suggested |
| S3 `sel_versions` NULL for valid partition maps, and the length/age asymmetry | prefer recording the versions `opal_setup()` already computes in the adapter context over patching the second derivation (one place per fact); check the `opal_obj()` memory gate |
| S4 classed error for a `cfg` the adapter refuses | fix as suggested |
| N1-N3 | fix |
| Design question 1 (stored versions across stages 5 and 11a) | not here; in OPEN-ITEMS for stage 1b |
| Design question 2 (`A50` in `summary(cfg)`, `l50` in fit outputs) | not here; for the user, with #348 |

## How

* Reproduce each accepted finding first; if it does not reproduce, say so instead of changing code. Each code fix gets a test that fails without it.
* Work on fork branch `tmp-353-gemini-fixes` from 76106542. Do not move the PR branch; do not push to upstream.
* `Rscript`: R 4.6.2 (`shared/setup/install-r-opal-fast.sh` if the container was reset). Touched test files, then the full suite and R CMD check once at the end. Split slow suites into parallel parts.
* Update `pr-draft.md` (what changed, NEWS text) and add a "Gemini fixes" table to `notes.md`: finding, commit, test.
* Binding rule (user, 2026-12-22): statistical correctness before speed. Nothing here may change an objective, gradient or estimate; confirm it on the bundled models.
* One final message to the orchestrator: head sha, findings not fixed and why, test counts.
