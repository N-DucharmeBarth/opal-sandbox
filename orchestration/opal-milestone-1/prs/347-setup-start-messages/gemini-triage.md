# Gemini triage: opal PR 354 (2026-12-22)

Review: `gemini-review.md`. Checked against the code by the orchestrator: all findings accepted.

| Finding | Decision |
| --- | --- |
| B1 `opal_diagnose()` loses its usual list under the Dirichlet-multinomial; bad tolerances are swallowed | fix as suggested; it is the default preset, so test that case |
| S1 fallback switches on a disabled component | fix: only change switches above 1, rebuild only if one changed |
| S2 zero-weight terms are blamed | fix: judge by the weighted terms, print the plain names |
| S3 median n includes rows outside the model years | fix; share the row filter with the samples check |
| S4 integerisation message for unused fleets; test skipped on CRAN | fix both |
| S5 infinite `B0` hides the `B0` line; non-finite gradient not named | fix both |
| S6 #352 note missing in user-facing help | fix in all three places |
| S7 mixed sexes in the example; wording | fix |
| N1-N4 | fix |
| Design questions 1 and 2 (survival deviations by age and step; `years` under per-year deviations) | not here; in OPEN-ITEMS for stage 1b (#361) |

**Also, a user decision of 2026-12-20:** a recruitment deviation is indexed by its **spawning** step. In `dev/CONFIG-SPEC.md`, 5.9 calls this "a stage 1b question" (about line 874) and the `deviations` row says "one per settlement step" (about line 721). Correct both.

## How

* Reproduce each accepted finding first; if it does not reproduce, say so instead of changing code. Each code fix gets a test that fails without it.
* Work on fork branch `tmp-354-gemini-fixes` from c32965f4. Do not move the PR branch; do not push to upstream.
* `Rscript`: R 4.6.2 (`shared/setup/install-r-opal-fast.sh` if the container was reset). Touched test files, then the full suite and R CMD check once at the end. Split slow suites into parallel parts.
* Update `pr-draft.md` (what changed, NEWS text) and add a "Gemini fixes" table to `notes.md`: finding, commit, test.
* Binding rule (user, 2026-12-22): statistical correctness before speed. Nothing here may change an objective, gradient or estimate; confirm it on the bundled models.
* One final message to the orchestrator: head sha, findings not fixed and why, test counts.
