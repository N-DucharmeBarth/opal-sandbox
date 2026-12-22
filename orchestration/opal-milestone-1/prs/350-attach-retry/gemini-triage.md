# Gemini triage: opal PR 355 (2026-12-22)

Review: `gemini-review.md`. Checked against the code by the orchestrator. No blocking finding; accepted unless noted.

| Finding | Decision |
| --- | --- |
| SF1 `opal_compare()` fails on custom diagnostics, FALSE instead of NA | fix as suggested |
| SF2 retry ignores a custom `random.start` | fix: set the same slots as `.opal_runtime_reset_random()`, ideally by sharing its code; check `random_start` before the first attempt |
| SF3 input errors trigger a retry | fix with a dedicated condition class for the attach evaluation; catch only that |
| SF4 slow test file, no real failed solve, missing in `_test-times.csv` | fix: small model, one unmocked end-to-end test (check, save and read, re-attach), under 10 s |
| N1, N2, N4 | fix |
| N3 repeated checksum warning | no change; harmless |
| Design question 1 (refit or jitter around a retried fit fails at once) | document it in `?opal_fit`, with the way out (`opal_update(parameters = )` or `init_from()`) |
| Design question 2 (which start represents a minimum) | keep the objective order; no change |
| Design question 3 (catalogue of fit-time conditions) | not here; in OPEN-ITEMS |

## How

* Reproduce each accepted finding first; if it does not reproduce, say so instead of changing code. Each code fix gets a test that fails without it.
* Work on fork branch `tmp-355-gemini-fixes` from 3dd4f8a3. Do not move the PR branch; do not push to upstream.
* `Rscript`: R 4.6.2 (`shared/setup/install-r-opal-fast.sh` if the container was reset). Touched test files, then the full suite and R CMD check once at the end. Split slow suites into parallel parts.
* Update `pr-draft.md` (what changed, NEWS text) and add a "Gemini fixes" table to `notes.md`: finding, commit, test.
* Binding rule (user, 2026-12-22): statistical correctness before speed. Nothing here may change an objective, gradient or estimate; confirm it on the bundled models.
* One final message to the orchestrator: head sha, findings not fixed and why, test counts.
