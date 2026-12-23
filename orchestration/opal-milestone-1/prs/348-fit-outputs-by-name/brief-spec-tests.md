# #348: tests from the specification (brief)

Read only: the issue (`../../issue-draft-32-fit-outputs-by-name.md`) and its comment (`../../posting-2026-12-22/comment-348.md`), `design-accepted.md` here, and opal's `dev/CONFIG-SPEC.md` (sections 5.12a and 9) and `dev/DESIGN.md` on `upstream/dev`. **Do not read** the worker's branch, notes or messages until the reconciliation.

1. Write tests on fork branch `tmp-348-spec-tests` from `upstream/dev`, in `tests/testthat/test-spec-348-*.R`. Cover:
   * every column and label rule of the design, with values recomputed independently (back-transform, delta-method SE from the covariance, units);
   * io_yft (configured) and a legacy model with unchanged output; random effects; shared and mirrored selectivity; fixed rows; a parameter at a bound and one near a bound but not held;
   * several fleets, seasons and versions with labels that stay unique; fleet names with spaces, quotes or digits only;
   * age-selectivity names in every output and as input, the length names still accepted, `a50` for a length basis refused;
   * after `opal_update()`, `opal_read()` of a stored fit, `opal_from_fit()` and `init_from()`;
   * one invalid value per argument, and one valid input next to each new rule;
   * objective, gradient and stored values unchanged for the bundled models.
2. Fast tests (under 60 s per file), no skips. Say which fail on `dev` and why.
3. Send the orchestrator (session_01DnfY2KFsN352tQp3kpf3R6) one message with the head and any ambiguity or error you found in the design, then stop.
4. When the orchestrator gives you the worker's head: run your tests against it and write `test-reconciliation.md` (duplicate, new, finding, disagreement, worker-only) on sandbox branch `claude/opal-milestone-1-348-spec-tests`. A failing spec test is a finding for the code, not a test to weaken.
