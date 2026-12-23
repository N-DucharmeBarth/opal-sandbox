# Worker brief: #307, reference harness against opal 0.2.1

Checkout `/home/user/opal-307`, branch `307-reference-harness` from `upstream/dev` b69f483b. Only this worktree; `/home/user/opal*` others belong to other workers. Notes and draft: this folder on `claude/opal-stage-1b-orchestrator` (`/home/user/s1b`).

Read: `/home/user/opal-sandbox/CLAUDE.md`; the issue, `../../issue-draft-15-reference-harness.md`, and its comment `../../posting-2026-12-22/comment-307.md`; ENGINE-SPEC (draft, under review: `git show origin/296-engine-spec:dev/ENGINE-SPEC.md`), R50 and section 12; `dev/DESIGN.md` 5-7; `dev/run-benchmark-ab.R`, `tests/testthat/helper-performance.R`, `helper-benchmark.R`, `test-io-yft-matches-0.2.0.R`, `test-golden-opaka.R`, `_reference/`, `.github/workflows/`. Later users: #298-#300, #308-#312 (`../../issue-draft-06` to `-08`, `-16` to `-20`).

Binding points:

* Reported quantities are compared, not only objective and gradient: spawning biomass, the unfished trajectory, both depletions, recruitment, predicted catch and the ADREPORTed values, at the start values and at a perturbed vector, for every bundled model.
* The reference is tag `v0.2.1` in its own library, evaluated in a child R process. Reuse the benchmark's two-library mechanism; do not duplicate it.
* A comparison that cannot run (no reference library, CRAN) skips with a message that says why, and falls back to stored values where they exist. It must not look like a pass: a contributor running plain `devtools::test()` sees what was not compared.
* The harness must be shown to fail: a test that perturbs only a reported quantity (the unfished trajectory) and leaves the objective unchanged is caught.
* No change to package behaviour. No NEWS edit in the PR (NEWS text goes in `pr-draft.md`).
* Avoid the files of the open PRs `337-followup`, `347-setup-start-messages`, `350-attach-retry` where possible; `git merge-tree` clean against each.

## Phase 1: design message only (now)

Write no package or test code yet; small experiments in a temporary folder are fine (e.g. that 0.2.1 installs in its own library from a git tag, and which model inputs both versions accept). Write `design.md` here (one to two pages) with: files; function signatures, arguments and return values; error and skip behaviour with the message texts; the list of quantities and how each is read in both versions (names in the report and in ADREPORT); models and parameter vectors; tolerance (bit for bit, or why not); the stored fallback's format, size and generator script; the CI job and its cost; what later issues call. State open questions with your default. Commit that file (pathspec commit) and push. Then stop; final reply 20 lines or fewer. You are resumed for phase 2 (implementation) once the design is accepted. An independent author writes tests from the issue, ENGINE-SPEC and `design.md` only, so signatures and messages there must be exact.
