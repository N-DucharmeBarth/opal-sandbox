# Gemini review of #298 part 1 (fb360819): the parent's view, 2026-12-24

No finding changes a number of a model that ran before. The 1b orchestrator reproduces each and may differ, with a reason.

| Finding | View |
| --- | --- |
| 1 corrupt empty `initial_removals` | accept; blocks |
| 2 `first_age` unrounded | accept; blocks: the K multiplier fix is half done where the new engine reads it. Look for every other `/ dt` |
| 3 biology by partition stops with an internal error | accept. Only reachable below setup today, but the table must hold it for stage 11: index by step and partition, or add the induced sets; #299 reads this table, so settle it with its design |
| 4 vector without a basis | accept, with Q1: a biology vector with more than one row must say its basis; a clear error at setup. 1 row may stay without |
| 5 length bins asked for by unused things | accept, with Q3: only what the model uses counts (inside the calendar, versions in use, `use = TRUE`) |
| 6 row order of partitions | accept |
| 7 equal reference ages with cessation | accept |
| 8 phases on fixed rows | accept |
| 9 bias adjustment message missing when `inputs` is NULL | accept |
| 10 tests that share the code they check | accept in full; it matters most (user: test integrity). The two mutations of step years and `random` must fail, and every table gets a hand-worked check |
| 11, 12, 13 | accept |
| 14 readability | a key helper and the "replaced by #299" comment now; leftover optional parameter rows: say what happens to them |
| Q2 | with 3 |

After the fixes: reviewer's check, extended suite, R CMD check, rebase on `dev` (PR 394, #379 and the credits merge first; #379 touches `R/opal-setup.R`, `R/opal-legacy.R` and `CONFIG-SPEC.md`), then the PR. Part 2 and #299 are rebased on it; part 2 then gets its own Gemini review.
