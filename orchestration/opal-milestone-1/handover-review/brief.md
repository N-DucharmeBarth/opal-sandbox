# Milestone 1 handover review: brief (wave 3 orchestrator, 2026-12-17)

Reviewer model: Fable (user decision). It is read-only: you report, and never push to the opal fork or upstream. It runs in two parts in one session. Part 1 runs after #336 and #337 merge and before #320 (case-study replication) starts. Part 2 runs at the wave 3 clean-up, when I send a message.

## Why
Milestone 1 ("Configuration contract and stage 1a") built the configuration interface: `opal_data()`, `opal_config()`, the verbs, `opal_setup()`, the legacy preset and adapter, and `init_from()`. Stage 1b builds a new engine on that contract. Design problems are cheapest to fix now, while the contract is still open and before the engine swap. The #248 usability review showed that a review asking "is this right for a user?", and running code to answer it, finds what diff reviews miss.

## Read (and only these, to start)
* opal `dev`: `dev/DESIGN.md` (all of it, especially §2 principles, §5-7, §7's forward-compatibility checklist and §8) and `dev/CONFIG-SPEC.md`.
* The merged code on `dev`, and the user articles: `quickstart`, `io-yft-new-interface`.
* The stage 1b issue list. Your session cannot read the upstream issues, so the orchestrator will put a snapshot in this folder (`stage-1b-issues.md`) before part 2.
* The sandbox case-study converter configurations and scripts (`case-studies/npo-swo`, `case-studies/swpo-alb`; CLAUDE.md describes them).

Do NOT read the orchestration notes (`gap-routing.md`, `cleanup-backlog.md`, `STATUS.md`, the `prs/` reviews or the usability review) until your findings are written. Then, in a final step, compare against them and mark each finding as new or already known. This keeps the review independent.

## Part 1: case studies and the design (before #320)
1. **Two builds from scratch.** Build NPO swordfish (the B7 bridge step, or its single-season variant) and SWPO albacore (M3, region 1) with the stage-1a interface only, as a user would: `opal_data()` from the sandbox's observation tables (or the converters' output tables), `opal_config()`, the verbs, then setup and a fit. Do not use the converters' direct table writes, the legacy adapter, or `opal_from_legacy()`. For each build, record:
   * every place that needs a direct table edit, a loop or a helper, classified as:
     * A: written awkwardly;
     * C: an interface gap;
     * D: a defect;
     * E: a design limitation;
   * whether it sets up and fits, and how close it comes to the sandbox's converted fit (objective or key quantities, with reasons for any gap).
   An exact match is not the goal.
2. **The design assessment.** Evaluate the design itself: gaps, deficiencies, risks. Each finding must cite evidence:
   * a build step from task 1;
   * a code path;
   * a 1b issue that cannot be done cleanly as designed;
   * or a stated goal the design misses: DESIGN §2 (usability, engine readability: "the engine reads like the model", user-facing code clear and correct), §7 forward compatibility, or performance.
   Judge against opal's own goals, not personal preference. For each finding, give:
   * the problem;
   * the evidence;
   * the smallest change that fixes it;
   * when: before #320, early 1b (before the engine builds on it), later, or accept as a known limitation;
   * the size (S, M or L);
   * whether it changes the contract version.
3. Include whether DESIGN.md or CONFIG-SPEC is out of date or contradicted by the code.

Output: `report-part1.md` in this folder:
* a summary of 5-10 lines;
* the build tables, one per case study;
* the design findings table, ranked by cost of change;
* doc drift;
* "new against known".
Put scripts in `scripts/`. Push to sandbox branch `claude/opal-milestone-1-handover-review`. Send the orchestrator one message with the summary, then stay idle.

## Part 2: the 1b plan (at wave clean-up, on my message)
Read the 1b issue snapshot as a whole, using your part 1 findings. Report:
* the sequencing and dependencies, including what must finish before the engine swap (e.g. #340 Part A);
* gaps: work the design or part 1 implies that no issue covers;
* what could wait or be cut, to keep 1b lean (the user's priority);
* a recommended order.
Output: `report-part2.md`, with one message.

## Rules
* R: `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1`, then the exports in CLAUDE.md. Run R with `--no-init-file`. Use opal `dev` at its latest merge (it must include #336 and #337).
* Attach `N-DucharmeBarth/opal` read-only with add_repo, for the code. Never push there.
* Never quote external text in messages.
* Budget: part 1 about 4-6 hours, part 2 about 1-2 hours. If a build hits a blocker, record it as a finding and move on; don't force it.

## Additions (2026-12-18, at the start of part 1)
* opal dev is at 12864ad3: #336, #337 (selectivity by slot name in natural units) and #342 (plots of configured models) have merged. Use it.
* Two user principles to judge the design against, in addition to DESIGN.md:
  * **Diagnostics-forward:** opal's purpose is to help analysts find and diagnose problems on the way to a statistically sound model. In your builds, look at data, fits and diagnostics first (fits to indices and compositions, residuals, convergence, opal_check(), opal_diagnose()), and stock status second; in your report, findings about diagnosing a model come before findings about management quantities. Missing or weak diagnostics are design findings.
  * **Simulation and OSA for every model:** every model must be able to simulate and give OSA residuals; try both on your two builds and report anything that prevents it.
* Orchestration rule unchanged: do not read the orchestration notes until your findings are written; this includes `orchestration/opal-engine-study/` and the `prototypes/` folders (an engine study is running in parallel; random effects and MCMC are its scope, not yours).

## Part 2 scope, widened (user decision, 2026-12-20)
Part 2 is now the reconciled stage 1b plan, where the interface stream and the engine stream meet. The earlier rule against reading the engine study no longer applies to part 2: read it.
Inputs, in addition to the 1b issue snapshot and your part 1 report:
* The engine report: `orchestration/opal-engine-study/engine-study-plan.md` on sandbox branch `claude/opal-engine-study-plan` (work plan: now / stage 1b / optional; the two design questions), and its phase 3 revision with the compatibility table when it exists (the orchestrator will tell you the path).
* The phase 3 interface contract and results: `orchestration/opal-engine-study/phase3/` (branches `claude/opal-engine-study-p3k`, `-p3e` and the integration branch), fork branches `tmp-engine-proto*` (read only).
* The #320 replication: `orchestration/opal-milestone-1/replication/summary.md` on `claude/opal-milestone-1-orchestrator`, and the per-case-study reports it names.
* The engine study handover summary: `orchestration/opal-engine-study/HANDOVER.md` on `claude/opal-engine-study` (deliverables, issue status, open threads).
* Posted issues the orchestrator lists in `stage-1b-issues.md` (including #347-#352 and the engine drafts).
Report (`report-part2.md`):
1. One reconciled stage 1b plan: sequencing and dependencies across both streams (e.g. the derived-table builder and event schedule vs the catch equation and cap, the deviation map, state-space readiness, build purpose, priors), what must precede the engine swap, what can wait or be cut (keep 1b lean), and a recommended issue sequence (existing issues plus drafts for gaps, as short issue texts in an appendix).
2. Conflicts between the streams and how to resolve them (for example DESIGN 5.1's state without a time dimension vs state-space random states; the fixed per-step walk of the prototypes vs the schedule-driven operator walk).
3. **Proposed DESIGN.md amendments** (a separate file, `design-amendments.md`): for each, the section, the current text, the proposed text, and the evidence. At least: the per-step state vs state-space random effects (5.1); recruitment deviations as a linear map with a density (per step, per year, basis; windows); the build purpose (estimation vs full likelihood: OSA and simulation invariant); bias adjustment by estimation mode; the catch equation and harvest-cap requirements (known catch, cost target); proper priors and prior predictive machinery (MCMC without bounds); whatever the operator-walk prototype shows. Keep DESIGN's principles (section 2) and style; these go to the user for review and then into the end-of-wave DESIGN proposals PR.
Budget for part 2: about 3-4 hours. The orchestrator sends the start message when the phase 3 results and the revised engine report exist.
