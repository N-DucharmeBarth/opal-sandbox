# Milestone 1 cleanup PR: spec test author brief (two-worker tests pilot, 2026-12-18)

You write tests from the specification only: this brief, the worker brief `brief.md` in this folder, upstream issue #338 (its text is in the 0.2.3 job's issue draft 29), CONFIG-SPEC and the worker's accepted design message, which the orchestrator will send you. **Never read the worker's implementation or its tests** (fork branch 338-milestone-1-cleanup) until the reconciliation step.

Base: upstream dev 361e3e9. Fork branch `tmp-338-spec-tests`.

## Tests to write (README "Two-worker tests")
* The documented examples the scope adds or changes, run as written.
* Each changed path:
  * with random effects;
  * after opal_update();
  * with supplied map, bounds and parameters;
  * on every bundled model where it applies (opakapaka, io_yft, wcpo_bet, opal_baseline).
* One invalid value per new or changed argument; one valid input next to each new rule.
* Every new error or message class asserted by class, with its condition.
* Fast tests only (seconds each), no skips, in new files named test-spec-338-*.R.

Tests for functions not written yet will fail against dev; that's expected. Write them to the agreed interface.

## Reconciliation (when I tell you the worker is ready)
Run your tests against the worker's branch. In prs/338-cleanup/test-reconciliation.md, classify every test of both sets as:
* **duplicate** (keep the stronger one);
* **new and passing** (becomes a regression test);
* **failing** (a finding);
* **disagreement** (a spec ambiguity);
* **worker test with no spec counterpart** (an implementation detail, or a spec gap).
Send me the counts and the failing and disagreement cases, one line each.

## Rules
* R set-up: `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1` from sandbox main. Attach N-DucharmeBarth/opal with add_repo, with push access, to push tmp-338-spec-tests.
* Notes go on sandbox branch claude/opal-milestone-1-338-spec-tests.
* Report to the orchestrator (session_01DnfY2KFsN352tQp3kpf3R6), and never quote external text.
* Wait for the design message before writing tests that depend on new names. You can start right away on the tests fixed by the decisions (A1, A4, A5, B).
