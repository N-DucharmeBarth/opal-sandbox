# Kickoff: stage 1b, step 1 (specification) (2026-12-22)

You are the orchestrator of stage 1b's first step. Parent orchestrator (milestone 1): session_01DnfY2KFsN352tQp3kpf3R6. Report to it with send_message (session_id "@parent"). Never message the user directly. Send few and final messages.

Read first: CLAUDE.md, `opal-patches/ORCHESTRATION.md` (whole), `devlog/` per CLAUDE.md, then the inputs below.

Your branch: `claude/opal-stage-1b-orchestrator` (it exists: `orchestration/opal-stage-1b/` has the earlier stage 1b plan, STATUS and the drafts of the posted 1b issues). Continue there. Add a section "Restart 2026-12-22" to README.md and keep STATUS.md as your memory.

## Schedule (user decision 2026-12-22)

`orchestration/opal-milestone-1/schedule/README.md` on `claude/opal-milestone-1-orchestrator`.
- Step 1 (this job): 23 Dec - 13 Jan, in parallel with the 0.2.4 maintenance wave and, from 2 Jan, a short 1a wave.
- Step 2 (engine) starts 11 Jan. Stage 1b ends 26 Feb.

## Scope of step 1

- **#296 ENGINE-SPEC (`dev/ENGINE-SPEC.md`).** Docs only; closes the decisions #293-#295.
- **#297 form registry.** Code: the single source for verbs, setup, defaults, docs and the engine.
- **#307 reference harness.** Equality tests against opal 0.2.1 from a separate library. It must also compare reported quantities (ADREPORT), not only the objective and gradient: rule 8 below.

Order: #296 first. #297 and #307 can start once #296's structure is agreed.

## Inputs (read in this order)

1. `orchestration/opal-milestone-1/handover-review/report-part2.md` on `claude/opal-milestone-1-handover-review`: the reconciled 1b plan. §3 gives the rules that go into #296 before any code, §4 the conflicts and their resolutions, §6 the order, §7 the user's decisions of 2026-12-20. Also there:
   - `design-amendments.md` (DESIGN.md amendments, 11 entries);
   - `issue-drafts-part2.md` (comments extending #296, #298-#301, #305, #307-#309, #312, #314, #352, and new issues N1, N1b, N2, N3).
2. The engine report: `orchestration/opal-engine-study/engine-study-plan.md` on `claude/opal-engine-study-plan`. Read §2 (work plan), §3 (cap, state-space, Baranov) and §4 (compatibility with the 1b design).
3. The engine prototype: `orchestration/opal-milestone-1/fork-archive/engine-prototype.patch` (applies to opal `dev` b69f483b; see the README there). It holds the operator walk, lean Pope with the scalar cap, lean likelihoods, the deviation map, the random state and tests. ENGINE-SPEC should describe what the prototype showed works. Step 2 builds from it.
4. `orchestration/opal-milestone-1/references.md`: the papers for the cap's penalty scale and MCMC (Kim 2026; Kim and Neubauer 2025).
5. opal's `dev/DESIGN.md` and `dev/CONFIG-SPEC.md`.

## User decisions that bind step 1

From report-part2 §7, 2026-12-20:
1. Bias adjustment: the reset to b = 1 for random-effect and MCMC fits comes with v7, computed from the deviation map.
2. #305 is out of 1b.
3. MCMC without bounds comes after the cap.
4. The #351 penalty scale is settled inside #351, with an MCMC acceptance test (prior-only run, SBC, divergences; see references.md).
5. A recruitment deviation is indexed by its spawning step.
6. #308 uses `dt = 1` with pulses at `(s-1)/n_season`.

From earlier:
- Production loop: time-varying selectivity allowed, the unfished trajectory kept, works with Baranov as well as Pope.
- The harvest cap is a 1b item with a target of at most 5 % tape.

## Posting

The held stage 1b batch must be posted early, because step 1 refers to it:
- new issues N1, N1b, N2, N3, the zero-count-cells issue (D5), MCMC without bounds (D4), prior machinery (D7);
- 14 comments, including the refreshed #340 comment and the #351 comment.

The files are in `orchestration/opal-milestone-1/posting-2026-12-20/` (README, `round1.sh`, round 2 in the README). They predate the Kim notes and the wave split, so:
- regenerate a script for that batch only;
- add the Kim-based acceptance test to the #351 comment and to D4 and D7;
- add labels (`stage: 1b` and `enhancement`, or `documentation` for docs);
- add milestone "Stage 1b: new engine" (number 4) where report-part2 §2 places them;
- dry-run it against a stub gh.

Send it to the parent first, as the first deliverable.

## Process

Same as the 0.2.4 wave:
- fork workflow per CLAUDE.md;
- one Opus worker per PR;
- Opus pre-PR review with reviewer prompt v2;
- fixes on `tmp-*` branches with a fix check;
- PR text in `prs/<branch>/pr-draft.md`.

External review:
- #297 and #307 are code: Gemini on the user's desktop (up to three at a time; prompts state R 4.6.2); write `gemini-review-prompt.md`.
- #296 is docs only: Opus stand-in round instead.
- Copilot reviews again from 2027-01-01.

DESIGN.md amendments (`design-amendments.md`) go in a separate docs PR at the end of the 1a wave (the parent schedules it). #296 may cite them as pending.

Avoid conflicts with open PRs #353-#355 and the 0.2.4 maintenance branches (`git merge-tree --write-tree`).

Wave end: devlog entry, archive workers, final message to the parent.

## Workflow refinements (binding; added 2026-12-22)

Follow "Workflow refinements (user decision, 2026-12-17)" in `orchestration/opal-milestone-1/README.md`. Where it differs, it overrides the process above:
- **Two-worker tests for every code PR with a spec.** A Sonnet spec-test author writes tests from the issue, the spec and the accepted design message only, never from the implementation. It works on `tmp-<n>-spec-tests`, then writes `prs/<branch>/test-reconciliation.md`. The agreed spec tests go into the PR as their own commit. Record the pilot measure in STATUS.
- **Workers run on Sonnet by default.** Use Opus only for PRs with real design choices, and tell the parent which PRs those are.
- **Pre-PR reviewers stay on Opus** and check the reconciliation table.
- **One worker per PR**, archived at merge. Reviewers are kept until merge for fix checks.
- **After every merge:** conflict check (`git merge-tree`), with an immediate rebase on conflict.
- **Routine reading** of CI and review comments goes to a Haiku reader.

For this job:
- #296 is docs only, so it gets no spec-test author.
- #297 (form registry) and #307 (reference harness) get the two-worker tests.
- Their workers are Opus: these are real design choices, and the parent tells the user.

- **Project board (user rule, 2026-12-22):** an issue is "In progress" only once a worker is running on it or its PR is open. When you start a worker, tell the parent the issue number in one line, so it can give the user the board update.
