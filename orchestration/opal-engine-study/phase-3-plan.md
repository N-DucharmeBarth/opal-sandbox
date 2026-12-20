# Engine study phase 3: do the pieces work together? (plan)

User-approved theme (via the parent, 2026-12-20): the stage 1b pieces must work together, not only one at a time. Sandbox only, standalone RTMB prototype (not opal). Branches below; every worker reports to the engine-study orchestrator (session_01DnfY2J5J6dvSoQcfPPtUSm).

## Order and sessions

| step | worker | model | branch (folder `orchestration/opal-engine-study/`) | wall cap | estimate |
|---|---|---|---|---|---|
| 0 | K skeleton + interface contract | Opus (interfaces decide everything after) | `claude/opal-engine-study-skeleton` (`skeleton/`) | 2 h | 6-8 USD |
| A | state-space module | Sonnet | `claude/opal-engine-study-p3a-state-space` (`skeleton/modules/state_ss.R`, `phase3-a/`) | 4.5 h | 7-10 USD |
| B | cap and catch modules | Sonnet | `claude/opal-engine-study-p3b-catch` (`skeleton/modules/catch_*.R`, `phase3-b/`) | 4 h | 6-9 USD |
| C | lean likelihood and dynamics modules | Sonnet | `claude/opal-engine-study-p3c-lean` (`skeleton/modules/obs_*.R`, `dyn_*.R`, `phase3-c/`) | 4 h | 6-9 USD |
| D | integration and compatibility matrix | Sonnet | `claude/opal-engine-study-p3d-integration` (`phase3-d/`), merging A-C | 5 h | 8-12 USD |
| | orchestration, index and notes | | `claude/opal-engine-study` | | 3-5 USD |
| | Fable revision of the report | Fable | | | 7-9 USD |
| | narrow Opus fact-check | Opus | | | 8-10 USD |
| | **total** | | | | **51-72 USD (central about 58)** |

The upper end exceeds the 45-60 guide, mainly through D and the two document passes; phase 2's actuals (P3 13 USD against 5-7, fact-check 9.6 against 6-8) suggest the upper half. Levers if needed: D on a smaller matrix (drop the Dirichlet column and the per-step selectivity dimension for one catch module), or A without the MCMC pilot.

A, B and C start only after K's interface contract (`skeleton/README.md`) and reference modules are pushed; each runs in its own container, one job at a time (timings matter), and adds files only under its own module names so D can merge the three branches without conflicts. Each must leave the reference modules and the exactness and cost harnesses unchanged (a fix to the skeleton goes back through the orchestrator).

## Engine baseline everyone uses

* R 4.6.2, RTMB 2.0, TMB 1.9.25 (`bash shared/setup/install-r-opal-fast.sh`; `--no-init-file`).
* Dimensions and biology from opal's bundled `io_yft_data` / `io_yft_parameters` at upstream `dev` b69f483b (28 ages, 17 fisheries in the study model; the bundled data's fishery count as it is; 256 quarterly steps; length compositions through a length-at-age key). Observations simulated from the skeleton's own operating model (seeded), as S and P2 did.
* A WCPO-like configuration (quarterly, 40 ages, weight compositions through a weight-at-age key, about 268 steps) is a second data set of the same skeleton, used by D (and by A-C only if cheap).
* Phase 1-2 numbers to compare against are in `sources-index.md` and `factual-notes.md` on `claude/opal-engine-study`.

## What "works together" is measured by (D's table, defined now so A-C produce it)

For each combination: builds; exact (objective and gradient equal to the plain reference composition of the same modules to 1e-10 relative, where a reference exists); sparse (state-space: inner Hessian bandwidth and nnz(L) linear in T); gains kept (tape and gradient time against the plain reference, each module's gain within 20% of its gain measured alone); estimation vs simulation/OSA build purposes both run; a Laplace fit converges (max gradient < 1e-3 after a Newton polish, pdHess) on io-yft-like, and on WCPO-like for the recommended combination. Verdict: works / works with caveat / conflicts, with the reason.

## After D

Fold A-D into `sources-index.md` and `factual-notes.md`; Fable revises the plan-first report with a "Compatibility with the stage 1b design" section built on D's table; narrow Opus fact-check; the parent updates the shared document; phase 3 devlog entry.
