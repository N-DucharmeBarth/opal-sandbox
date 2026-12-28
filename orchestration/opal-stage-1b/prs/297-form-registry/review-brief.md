# Review brief: #297, form registry (before the PR opens)

Checkout `/home/user/opal-review297`, detached at `297-form-registry` ff5fcd28 (base 3c0a5322). Read only: propose fixes, do not push to the PR branch. Experiments in that worktree are fine; leave it clean.

Read: `design.md` (section 9 overrides), `notes.md`, `pr-draft.md` in this folder; the issue `../../issue-draft-05-form-registry.md`; DESIGN 2, 5.8, 6, 7, 8 (`git show upstream/dev:dev/DESIGN.md`); ENGINE-SPEC 3.3, R4, R51, R55 (`git show origin/296-engine-spec:dev/ENGINE-SPEC.md`); CONFIG-SPEC 5.9, 5.12, 5.12a, 7.2, 9.5; `.github/CONTRIBUTING.md`.

Check, by running things and not only by reading:

1. No behaviour change. Do not rely on the worker's `compare/` alone: choose cases it does not capture (say which) and compare 3c0a5322 with the branch.
2. One place per fact. Look for lists, slot counts and per-form branches that remain outside the registry, and whether the namespace test would catch a new one. Break it on purpose.
3. Toy forms: is any other code change needed, for a form of one slot, of eight slots, with options, and for an age basis? Is anything built once at load, so that a form added later is missed?
4. Fitness for #298, #299 and splines: `engine` with `options`, element counts from option rows, several versions with different counts.
5. Readability and size: 67 lines more in `R/`. Which fields or accessors can go or merge without making a caller worse? Is the entry understandable to someone adding a form?
6. Credit (user rule, 2026-12-22): borrowed code, equations and design ideas name the original source and where they were found, in the code and in the PR text. Check that the citations are right.
7. Conflict with #357 (`notes.md`): is the described fix right and complete?
8. PR text: correct, plain, with what was not run. No NEWS edit in the PR.

Write `review.md` here: findings by severity (blocking, should-fix, nit), each with file:line, evidence, and a proposed fix; then design questions; then what you ran. Commit it in `/home/user/s1b` (pathspec; `git pull --rebase --autostash origin claude/opal-stage-1b-orchestrator` first) and push to `claude/opal-stage-1b-orchestrator`. Credit any outside source you use. You stay available for the fix check until the merge, and for the test reconciliation table (`test-reconciliation.md`), which follows separately.
