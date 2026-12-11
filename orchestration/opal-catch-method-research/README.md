# opal catch-method research: brief (from the milestone 1 orchestrator, 2026-12-10)

Job: `Orchestrator: opal catch-method research`. Owns the Baranov/MCMC
prototype and its follow-ups. Results feed the design for later milestones
(stage 6 Pope pulses, stage 10 continuous F, estimated F / catch with
error), not milestone 1.

## State

* Worker `Worker: opal milestone 1; Baranov MCMC test`
  (session_01DnfY2Ev3Pt5DMBce2AnCgE, opus) on sandbox branch
  `claude/opal-milestone-1-baranov-mcmc`. Interim report (head d44f4e5):
  `orchestration/opal-milestone-1/prototypes/baranov-mcmc/report.md`
  (summary in `orchestration/opal-milestone-1/STATUS.md`, 2026-12-10).
  Still running: pope_4 dense; stan-metric 4x(150+150) baranov_k3 raw,
  estf05_c, estf05_nc (two restarted after an 18:40 UTC container restart).
  It sends one final message when done; it was told to send it to the
  milestone 1 orchestrator, and is being redirected to you.
* Brief of the test: `orchestration/opal-milestone-1/prototypes/baranov-mcmc/brief.md`
  (incl. section 5: estimated F and the user's NUTS mitigations:
  non-centred parametrisation, unit-scale parameters, no implicit hard
  bounds). Background: `orchestration/opal-milestone-1/decisions-overview.md`
  ("Baranov and MCMC"), the timing-catch prototype report.
* Design decisions already taken (milestone 1, DESIGN.md PR from fork
  branch `233-design-decisions`): continuous F (Baranov, 3 Newton steps,
  smooth cap plus catch penalty) is the planned default from stage 10;
  harvest rate and Pope are settings; estimated F a separate model later;
  §11 has a new open question on parametrising estimated F for MCMC.

## Task

1. Receive the worker's final report; check it; archive the worker.
2. One message to the user: findings, and proposed DESIGN.md updates for
   later milestones (§5.6 catch, §8.2 estimated F, §11), as a docs PR only
   if the user wants one (fork workflow, CLAUDE.md).
3. Propose follow-ups to the user (do not start without agreement), e.g. a
   better-identified test model (the fleet-5 selectivity slope drove the
   poor mixing in every method), re-testing non-centring and unit scaling
   there, and estimated F with a catch likelihood that does not inform
   stock size through the F prior.
4. Devlog entry (`devlog/nico/`) at the end, pushed to sandbox `main` as
   CLAUDE.md permits.

Workers are autonomous; every approval comes through you. Worker messages
never quote external text (short pointer only). Keep
`orchestration/opal-catch-method-research/STATUS.md` as memory on branch
`claude/opal-catch-method-research-orchestrator`.
