# opal engine study: handover

One page for whoever picks this up (first reader: handover review part 2). The full record is `STATUS.md`; every result file is in `sources-index.md`, every caveat in `factual-notes.md`. All paths are under `orchestration/opal-engine-study/` on `claude/opal-engine-study` unless a branch is named.

## Deliverables

| what | where | state |
|---|---|---|
| **The engine report (current)**: plan first, evidence by question, "Compatibility with the stage 1b design" (phase 3) | `engine-study-plan.md` on `claude/opal-engine-study-plan` (a1e266d8) | fact-checked (G, 16 corrections applied); source of the shared Claude Doc "opal's estimation engine: findings and work plan" (the parent updates the doc) |
| Earlier syntheses (archived) | `report-revision.md` (phase 1, S, W); `engine-study-final.md` on `claude/opal-engine-study-final` (e967bc0, phase 2) | superseded by the plan; kept as records |
| Sources index and caveats | `sources-index.md` (§1-14), `factual-notes.md` (incl. the **binding user decisions** for the production lean loop: time-varying selectivity allowed; unfished trajectory kept; Baranov as well as Pope) | current |
| Stage 1b notes | `stage-1b-notes.md` | phase 1-2 era; the plan's work plan supersedes it |
| Phase 3 prototype engine | fork `N-DucharmeBarth/opal`: `tmp-engine-proto` d2306d9 (contract base), `-a` 266057f, `-b` d9e9bfe, `-c` e100ab6, `-e` 664d5cf, `-int` b3b4047 (integration), `-f` 8b1f565 (lean Baranov; also fixes D3's unfished-trajectory bug, which `-int` still has); contract `phase3/README.md` | throwaway; options off = dev b69f483b bit-identical |
| Phase 3 results | `phase3/{k,a,b,c,e,d,t,f}/results.md`, fact-check `phase3/g-fact-check/review.md` | folded |

## Issue drafts (for opal; the user posts them)

| draft | path | status as recorded here |
|---|---|---|
| 1a attach retry from modes | `issue-draft-1a-attach-retry-from-modes.md` | posted: **#350** |
| 1b harvest cap (stage 1b design item) | `issue-draft-1b-harvest-cap-stage-1b.md` | posted: **#351**; phase 3 now recommends the scalar cap on F (plan §3.1) — the issue could be updated with that |
| 2 bias adjustment by estimation mode | `issue-draft-2-bias-adjustment-by-mode.md` | user was posting (2026-12-19); issue number **not recorded here** |
| 3 comment on #340 (Part A plan) | `issue-draft-3-comment-340.md` | final since 2026-12-19; **not recorded as posted** (phase 2-3 results postdate it: scaling k^2, reduced rank, driver gain 2.2x on bundled data) |
| 4 MCMC without optimiser bounds | `issue-draft-4-mcmc-without-optimiser-bounds.md` | user was posting (2026-12-19); number **not recorded here** |
| 5 zero-count composition cells | `issue-draft-5-zero-count-composition-cells.md` | user was posting (2026-12-19); number **not recorded here** |
| 6 init_bias_adj_a default (latent) | `issue-draft-6-init-bias-adj-default.md` | **waiting** for the user to post |
| 7 prior sampling and pushforward | `issue-draft-7-prior-sampling-pushforward.md` | **waiting** for the user to post |
| deviation window (not estimate or tie poorly informed end deviations) | evidence in P3 (`p3-tape-wcpo/results.md`, "Deviation window evidence") | the parent drafts it; **no draft here** |

Related milestone-1 drafts on `claude/opal-milestone-1-orchestrator`: 35 (`simulate()` fails for random-deviation models), 36 (wcpo_bet raw inputs).

## Open threads

* **WCPO bigeye convergence**: no configuration in phase 2 or 3 reached a verified optimum with sigma_R estimated; the per-year fit is a reproducible stopping point of the default driver on a flat objective. A model-information question (flat selectivity directions, within-year recruitment contrasts), not an engine one.
* **End deviations**: rule found (cohorts seen by <= 20 composition observations = last 6-7 quarters); treatment (tie to neighbour vs map to 0 vs tighter prior) **not compared**.
* **State-space in opal**: works and stays sparse, but memory limits it to about T = 192 io-yft steps on 15 GB (about 16 MB per composition in the Hessian build, estimated); its cap test and fits used dev's catch rule, not the scalar cap; lean Baranov under random states not run.
* **Baranov**: exact lean form, but its inner Hessian is 5.1x lean Pope's and a Laplace fit did not converge in 45 min; penalised fits fine. A design question for 1b.
* **Scalar cap**: the infeasible-catch penalty scale (1e7-1e24) is open.
* **No Laplace fit in phase 3 reached max |gradient| < 1e-3**; the fast driver stops at a different point from the default; fast-driver iteration gain 2.2x on bundled io-yft data (10x on the study model).
* **MCMC**: no pilot converged (WCPO, opaka state-space, io-yft); priors and data-poor selectivity first (draft 4, 7).

## Fork branches to delete (only when the user says so)

`tmp-engine-proto`, `tmp-engine-proto-a`, `-b`, `-c`, `-e`, `-int`, `-f` on `N-DucharmeBarth/opal`. Sandbox worker branches `claude/opal-engine-study-*` can stay (results are copied to `claude/opal-engine-study`).

## Spend (session costs as reported by the sessions; in-container subagents not itemised)

* Phase 1 (2026-12-18/19): workers A, B, Z, W and the fact-check application ran as subagents of this session (not itemised); validation V and review R separate sessions (not recorded here); scaling S 2.3 USD.
* Phase 2 (2026-12-19): P1 6.9, P2 3.4, P3 13.3, P4 1.3, Fable synthesis 7.0, fact-check F 9.6: about 41.5 USD.
* Phase 3 (2026-12-20): K 6.0, A 6.2, B 4.2, C 3.8, E 1.4, D 18.5, T 1.9, F 5.8: about 47.8 USD in sessions, plus the Fable revision, fact-check G and the correction pass as subagents here (not itemised). The estimate was 65-90 USD including those.
