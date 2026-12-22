# Engine study phase 3: do the pieces work together? (plan, revised 2026-12-20)

User-approved theme (via the parent): the stage 1b pieces must work together, not only one at a time. **Revision (user, via the parent): the skeleton is opal itself**: current upstream `dev`, patched behind options, on throwaway fork branches; not a standalone RTMB model. Every worker reports to the engine-study orchestrator (session_01DnfY2J5J6dvSoQcfPPtUSm).

## Where the code lives

* Engine: the user's fork `N-DucharmeBarth/opal` (workers: `add_repo` N-DucharmeBarth/opal with push). Throwaway branches only: `tmp-engine-proto` (base), `tmp-engine-proto-a`, `-b`, `-c` (module workers, from the base), `tmp-engine-proto-int` (integration). **Never** push to the fork's `dev` or `main`; **never** write to upstream `N-DucharmeBarth-NOAA/opal` (no PRs, comments, labels, dispatches). Base: upstream `dev` b69f483b (its tip on 2026-12-20). Before every push: `git fetch origin` and `git merge --ff-only origin/<branch>` (the fork's `document.yaml` may push to it; report an "Update documentation" commit).
* Text, measurements and results: this sandbox, `orchestration/opal-engine-study/phase3/` on per-worker sandbox branches (below).
* Each module is **one commit (or a short series) gated by an option, off by default**. With every option off the objective must be bit-identical to `dev` on opakapaka, `io_yft_data` and `opal_baseline` (the identity test, run by every worker before pushing).

## Order and sessions

| step | worker | model | fork branch | sandbox branch (folder `orchestration/opal-engine-study/phase3/`) | wall cap | estimate |
|---|---|---|---|---|---|---|
| 0 | K: contract + base assembly | Opus (the contract decides everything after) | `tmp-engine-proto` | `claude/opal-engine-study-p3k` (`README.md`, `k/`) | 2.5 h | 7-9 USD |
| A | state-space states | Sonnet | `tmp-engine-proto-a` | `claude/opal-engine-study-p3a` (`a/`) | 5 h | 8-12 USD |
| B | catch and cap | Sonnet | `tmp-engine-proto-b` | `claude/opal-engine-study-p3b` (`b/`) | 4.5 h | 7-10 USD |
| C | lean likelihoods and dynamics | Sonnet | `tmp-engine-proto-c` | `claude/opal-engine-study-p3c` (`c/`) | 4 h | 6-9 USD |
| D | integration, compatibility matrix | Opus (user decision: must tell design conflicts from patch artefacts) | `tmp-engine-proto-int` | `claude/opal-engine-study-p3d` (`d/`) | 5 h | 9-13 USD |
| | orchestration, index and notes | | | `claude/opal-engine-study` | | 3-5 USD |
| | Fable revision of the report | Fable | | | | 7-9 USD |
| | narrow Opus fact-check | Opus | | | | 8-10 USD |
| | **total** | | | | | **55-77 USD (central about 63)** |

Working inside opal costs more than a standalone skeleton (parameter plumbing, the identity test, real models), so the estimate is above the 45-60 guide; phase 2 ran in the upper half of its estimates. Levers: D runs two-way pairs plus the recommended cell only (its fallback already); C drops the Dirichlet form; A drops its MCMC pilot; A or B take the smallest in-opal fallback early when a patch is not feasible in the time box.

A, B and C start when K reports (contract and base pushed), in their own containers, one job at a time. Each adds commits only for its own options and its own new functions/files, so D can merge the three branches; edits to shared functions (`do_dynamics()`, `get_harvest_rate()`, parameter handling) follow the contract's rules for where hooks go, to keep merges mechanical.

## Models

* io-yft: the study model (`orchestration/opal-milestone-1/prototypes/io-yft-re-mcmc/scripts/00-setup.R` on `claude/opal-milestone-1-io-yft-re-mcmc`) and the bundled `io_yft_data` (length compositions).
* WCPO bigeye: `opal_baseline_*` with the SC22 bounds (weight compositions, quarterly, 268 steps).
* Synthetic long series for state-space scaling: S's mirror-tiled io-yft (`s-scaling/scripts/00-build.R`, k = 512-2048).
* opakapaka (`opaka_quickstart_inputs()`): identity test and quick checks.

## What "works together" means (D's table; A-C produce the inputs)

For each combination of options: builds; with options off, bit-identical to dev; exact where the option is meant to be exact (lean forms, zero-cell skip, cap when slack: objective and gradient to 1e-10 relative); sparse (state-space: inner Hessian bandwidth, nnz(L) linear in T); gains kept (each option's tape and gradient gain within 20% of its gain alone); estimation and full (simulation/OSA) build purposes both run; Laplace fit converges (max gradient < 1e-3 after a Newton polish, pdHess) on io-yft, and on WCPO for the recommended combination. Readability: lines changed and whether the dynamics still read like the model (DESIGN §2 principle 2: plain form kept beside each optimisation). Plus one row on the DESIGN §5.1 tension (state without a time dimension vs the N history as the random effect under state-space). Verdict: works / works with caveat / conflicts, with the reason. All workers follow DESIGN §2 principle 2 and §5 (no parameter-dependent branching, fixed iteration counts, precomputation in R, no large copied arrays, state-space capable) and mirror the 1b operator and event architecture (inflow/survival/record/transition hooks, per-step event list). A patch that was not feasible in the time box, and its fallback, is itself a result.

## After D

Fold A-D into `sources-index.md` and `factual-notes.md`; Fable revises the plan-first report with a "Compatibility with the stage 1b design" section built on D's table; narrow Opus fact-check; the parent updates the shared document; phase 3 devlog; the fork's `tmp-engine-proto*` branches are listed, and deleted only when the user says so.
