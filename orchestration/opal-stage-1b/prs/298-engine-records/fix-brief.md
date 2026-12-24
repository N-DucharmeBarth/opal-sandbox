# Fix brief: #298 part 2, after the pre-PR review and the test reconciliation

Work on `tmp-298-records-fixes` from 16e32a2c. `298-engine-records` moves after the reviewer's check. First cherry-pick the orchestrator's specification commit from `tmp-298-engine-spec`.

From `review.md`:

1. **Should-fix 1, incomplete model years: build the warning, change no default.** `opal_config()` warns when the catch does not cover all months of the first or last model year it derived: name the year, the months covered and the remedy (`first_year`, `last_year`). Also for monthly and seasonal catch. Not when the user gave the years, not under an import. One warning for both ends. A new id in CONFIG-SPEC 9; a line in the PR text and NEWS. Whether the default years change is a question for the user; do not build it. Check which bundled models, articles and examples now give the warning, and list them.
2. **Should-fix 2, `creep_step`:** order by the `t` of `.opal_row_timing()`, with the reviewer's two examples as tests, values by hand. The 0.2.0 inputs stay as they are; where they have the wrong order, the test says so.
3. **Nits 1 to 4:** all. Nit 1: the legacy preset still requires `weight_bin_*`.
4. **Allocation:** `.opal_setup_composition_steps()` once, its result kept. Report `opaka_setup` after it.

From `test-reconciliation.md`: see the section "Decision" there, added when the author has reported.

Then the full checks as before (extended suite, R CMD check, reference models, captures against `dev`, 8 memory cases), and `pr-draft.md`, `notes.md` and the Gemini prompt brought up to date.
