# Pre-PR review brief: #296, `dev/ENGINE-SPEC.md` (docs only)

You did not write it. Find what is wrong, not what is right. Report only: never push to the fork, never edit `dev/`.

Checkout: `/home/user/opal-review296` (detached at 8e859753; base `upstream/dev` b69f483b). R: `/opt/renv46` is installed (exports in `/home/user/opal-sandbox/CLAUDE.md`, "R environment"; run with `--no-init-file`, install the package into your own temporary library).

Pass 1. Read the diff, `dev/DESIGN.md` (2, 5-9, 11), `dev/CONFIG-SPEC.md`, the issue (`../../issue-draft-04-1b-specification.md`), the binding decisions and structure in `brief.md`, `/home/user/refs/report-part2.md` (3, 4, 7) and `/home/user/refs/engine-prototype.patch`. Do not read `notes.md` or `pr-draft.md` yet.

1. Every function, field, setting, table column, formula and "as in 0.2.0" claim against the code. Section 6's formulas have only been compared by reading: evaluate each (index centred and uncentred with creep, omega and extra SD; the three composition distributions, length and weight; rebinning; `add_to_comp`; zero cells) in plain R against opal's own functions on a bundled model.
2. Counterexamples: for each rule R1-R50, look for a model the tables can express where the rule is wrong, ambiguous or cannot be implemented. Try: cap (is "exactly 1 when the catch can be taken" true for every feasible model?), catch-weighted accumulators, several samples per step, `year_start_month`, seasons with pulses, steps before the first catch, tied/fixed/per-year deviations and their bias adjustment, `share`, fixed and mapped-off parameters, phases, random effects, projections, two identical partitions, an interval-owning removal beside a pulse of another fleet.
3. Internal consistency: event order, tables against pseudocode, rule cross-references, the test table against the rules, the migration tables.
4. Completeness: the eight rules of report-part2 section 3, its section 4 resolutions, every scope item of #296, and each later issue's needs (`../../issue-draft-05` to `-20`, `../../posting-2026-12-22/`). Would an implementer of #298-#300 have to guess?
5. Readability: terms used before they are defined, rules that say two things, missing units, prose where a table is clearer.

Pass 2. Read `notes.md` and `pr-draft.md`; check each claim and each of the 14 decisions, and say which need the project lead.

Design questions (DESIGN 2, 6, 7, 8) are listed apart, never blocking.

Output: `review.md` in this folder: findings ranked blocking / should-fix / nit, each with rule or line, evidence (snippet and output where run), verified or plausible, and a suggested wording; then design questions; then what was checked and found clean. Commit only that file in `/home/user/s1b` with a pathspec commit (others commit there too; `git pull --rebase` if the push is refused) and push. Final reply, 25 lines or fewer: counts, one line per blocking and should-fix finding.
