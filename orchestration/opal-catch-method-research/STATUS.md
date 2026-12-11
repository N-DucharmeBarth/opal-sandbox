# opal catch-method research: status

Orchestrator: this branch (`claude/opal-catch-method-research-orchestrator`).

| Item | State |
|---|---|
| MCMC worker (session_01DnfY2Ev3Pt5DMBce2AnCgE, branch `claude/opal-milestone-1-baranov-mcmc`) | done, final report dddd2f8 (`orchestration/opal-milestone-1/prototypes/baranov-mcmc/report.md` on that branch); archived |
| Final report check | done: all tables filled; Pope 4 pulses dense never finished (chain 3 stuck, 3 attempts) |
| Message to user (findings, DESIGN.md §5.6/§8.2/§11 proposals, follow-ups) | sent 2026-12-11; user: docs PR only, no follow-ups |
| Docs PR | merged as opal #253 (6959b9d); fork dev fast-forwarded |
| Devlog entry | pushed to main (c039f4d) |

## Log
* 2026-12-10: brief written by the milestone 1 orchestrator; MCMC worker still running.
* 2026-12-10 ~20:30 UTC: orchestrator started; read interim report (d44f4e5); worker idle with 4 background runs (one Pope chain slow). Waiting for its final message.
* 2026-12-11 06:05 UTC: final report (dddd2f8). New vs interim: stan-metric estF c/nc 52 / 10.3 s/ESS depletion, unconverged (R-hat 2.1-2.2), both depletion 0.52; Baranov raw vs rescaled diag 12.5 / 11.3 s/ESS, ~28x dense, unconverged. Worker archived. DESIGN.md on upstream dev (after #250) already has k=3, smooth cap + catch penalty, catch-with-error and estimated F as separate models, §11 MCMC question.
* 2026-12-11: user chose the docs PR only (no follow-ups A/B). Pushed `design-catch-mcmc` (99f5943) to the fork; PR draft written.
* 2026-12-11: opal #253 merged into dev (6959b9d); fork dev fast-forwarded. Job complete; follow-ups A/B (better-identified test model, other estimated-F priors) on hold.
