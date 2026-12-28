# #379: tests from the specification (brief)

Read only: the issue (`../../posting-2026-12-23/issue-silent-changes.md`), `design-accepted.md` here, and opal's `dev/CONFIG-SPEC.md` and `dev/DESIGN.md` on `upstream/dev`. **Do not read** the worker's branch, notes or messages until the reconciliation.

1. Write tests on fork branch `tmp-379-spec-tests` from `upstream/dev`, in `tests/testthat/test-spec-379-*.R`. Cover:
   * each of the points P1 to P4: the case of the issue, one valid case next to it that stays silent, and the message class, once per call;
   * every printed call run as printed, and the message gone afterwards;
   * P1 for initial F, initial deviations, theta and index terms; some elements missing; a fit whose value equals the model's default; values still placed as today;
   * P2 element by element (zeros and other values mixed), freeing and fixing again, a ramp kept, a phase hold and a random deviation left alone; the numbers at age recomputed by hand, `exp(-b sigma_R^2 / 2)`;
   * P3 for a lognormal, a normal and a selectivity prior (each slot kind), a user prior that stays, two calls in a row, no move with `init_from()`;
   * P4 with a K multiplier, Richards and SD growth; map or bounds supplied; the bundled layout silent;
   * bundled and imported models: tables, inputs, objective and gradient unchanged.
2. Fast tests (under 60 s per file), no skips. Say which fail on `dev` and why.
3. Send the orchestrator (session_01DnfY2KFsN352tQp3kpf3R6) one message with the head and any ambiguity or error you found in the design, then stop.
4. When the orchestrator gives you the worker's head: run your tests against it and write `test-reconciliation.md` (duplicate, new, finding, disagreement, worker-only) on sandbox branch `claude/opal-milestone-1-379-spec-tests`. A failing spec test is a finding for the code, not a test to weaken.
