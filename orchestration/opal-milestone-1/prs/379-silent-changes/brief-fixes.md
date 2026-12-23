# Brief: fixes of #379 after the Claude review and the test reconciliation

Fork `N-DucharmeBarth/opal`. Start from `379-silent-changes` (8c6d7bfc); push to a **new** branch `tmp-379-review-fixes`. Move no other branch, never write to upstream.

Read on sandbox branch `claude/opal-milestone-1-orchestrator`: `CLAUDE.md` (R set-up), and in `orchestration/opal-milestone-1/prs/379-silent-changes/`: `design-accepted.md` (rulings 1 to 31; later ones win), `review.md`, `test-reconciliation.md`. The first worker's `notes.md` and `pr-draft.md` are on `claude/opal-milestone-1-379`; you take both over.

1. Cherry-pick b2d53b80 (35 spec tests) and 4f8173ae (five finding tests) from `tmp-379-spec-tests`. Adapt a spec test only where a ruling changed what is right (22, 25, 26, 27); list each.
2. Fix B1 to B4, S1 to S6, S8, findings A to E and the nits as ruled. Reproduce first; each fix has a test that fails before it. Tests of a printed call run the call taken from the message.
3. Compare results with `dev` (b2fa93c0) by script: one-call and two-call forms, fixed at 0 and at other values, recruitment and initial ages, the bundled imports. Only deviations fixed at 0 (b now 0) and moved default priors may differ.
4. Every new test file under 60 s, `test-silent-changes.R` too.
5. Comments and messages short, for an assessment scientist. Help, CONFIG-SPEC, `pr-draft.md` (first line `# <title>`, blank line, then the text; NEWS inside) and `notes.md` true at your head.
6. Affected test files, then the whole suite in parallel parts, extended tests for what is touched, `R CMD check --no-manual --ignore-vignettes`. Report counts.

Sandbox files go to `claude/opal-milestone-1-379-fixes`. If a ruling is wrong or two conflict, do the rest and report it. One final message to the parent: head, a line per finding, changed tests, the comparison with `dev`, counts, open points.
