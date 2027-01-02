# Handover: opal stage 1b

State of 2027-01-01, 18:30 UTC (orchestrator: session_01DnfY2KUwgJr7JGMH87kaQa). **Later news: the end of `STATUS.md`, read it from the bottom up;** every choice of the project lead has the word DECISION there. How we work together: `WORKING-TOGETHER.md`.

**Planned handover: when #301 is finished** (the lead, 2026-12-30). The next session is started by the lead and takes the rest of the stage, to #309 and #306. Before it, this session:

1. publishes the pre-release 0.2.9003 with the lead (`README.md`, "Waves"); `dev` is then 0.2.9004;
2. brings this file up to date, and gives every line of `OPEN-ITEMS.md` an issue or an owner; what is only there and belongs to an issue goes to the issue as a comment (`post-issue-comment.sh`, first example #312);
3. writes the brief for the new session: first tasks, what runs, which sessions exist;
4. brings the records to `main` by pull request, writes the devlog entry, stays reachable.

If this session stops before that, a new one can go on from this file, `STATUS.md` and `OPEN-ITEMS.md`.

## 1. In one paragraph

Stage 1b replaces opal's 0.2.0 engine by a new one (`engine = "event_walk"`, contract v7), built beside it. On `dev` (ad188e19) the new engine goes from a configuration through fits, comparisons, profiles, grids and starts to MCMC, with biomass and its standard errors. Missing: plots and tables (#311), residuals and reference points (#312), projections (#310). When it becomes the default is the lead's to say: **parked, do not ask.** The 0.2.0 engine goes last (#309).

## 2. Read, in this order

1. `/CLAUDE.md`, `opal-patches/ORCHESTRATION.md`, `WORKING-TOGETHER.md`.
2. opal `dev/ENGINE-SPEC.md` (the truth about the engine; section 12: order and "done when", 13.2: open questions), `dev/CONFIG-SPEC.md`, `dev/DESIGN.md`.
3. `README.md` here (plan, pre-releases), `schedule/dates.tsv`, `OPEN-ITEMS.md`, the end of `STATUS.md`.
4. `prs/<topic>/`: brief, notes, reviews, `triage.md` (rulings), `pr-draft.md`, `walk-through.md`.

## 3. Where things stand

**Merged:** #293 to #300, #302, #303, #304, #307, #316, #377, #409, #410, #411, #427; of #301 everything but what stands below.

**Open pull requests of opal** (dev ad188e19, 2027-01-01 21:30 UTC)

| Pull request | What | State |
|---|---|---|
| 452 `361-bias-adjustment` 545ddb75 | #361, #373 | CI running |
| 453 `usability-fixes` 2e7a778b | Usability, last Newton steps | CI running |
| 454 `profile-plot-components` 553fce1a | Profile plots | CI running |
| 455 `301-processes-test` 7948b35f | Flaky test, draws in the error | CI running |
| 456 `390-selectivity-messages` 20e31f0e | #390; conflicts with 453 | CI running |
| 457 `312-gradient-weights` 25e26dbf | Gradient that decides, data weights | CI running |
| 458 `benchmark-heap-step` bb31cce5 | Peak-memory check in two steps | green |
| 459 `311-data-fit` ff6ea38e | #311 part 1, closes #389 | CI running; after 454 |
| 460 `312-osa` 32078bb4 | Residuals (#312, #415) | CI running; after 459 |

**Before a pull request** (heads and states in `STATUS.md`)

| What | Branch | Waits for |
|---|---|---|
| Likelihood per fleet | `tmp-likelihood-per-fleet` 4ab1481d | 454 |
| #444 averaging over catchability | `tmp-444-average-catchability` a4efceec | 452 |
| #311 part 1, fit to the data | `tmp-311-data-fit-fixes` | Gemini's points |
| #311 part 2, recruitment trend | `tmp-311-stock-tables` 48c05187, `tmp-311-recruitment-trend` 9c628ef0 | Gemini |
| #398 one-page report | `tmp-311-fit-report` fd226b73 | the parts above |
| #312 residuals | `tmp-312-checkpoints` 30bdc717 | Gemini |
| #312 prior and posterior, MSY | `tmp-312-prior-posterior` 86d871cf, `tmp-312-msy` a077c4fd | #311 part 2; Gemini (MSY) |
| Articles | `tmp-new-engine-article` bc581874 | #311 and #312 |

**Not started:** #433 (after #360), #308 (after #360), #281, #362 (default is the lead's), #351 (MCMC test), #310 with #397, rest of #312 with #390, #363 with #403, #314, #340 B, #380 (recovery), #309, #306. After the stage: #305, #384, #443; near it #406, #365.

**0.2.9003 waits (the lead, 2027-01-01)** for the plots of the fit (#311 parts 1 and 2), the residuals (#312, `opal_osa()`), the recruitment trend plot and the two articles; with 442 and 451 to 454. See `README.md`, "Waves".

## 4. Sessions

| Session | Work |
|---|---|
| session_01DnfY2KB9boEqVvwdadVyGp | CI monitor, reads upstream; never interrupt. Its reports are the final text of its turns (`list_events`, kind result): its messages need the lead's approval each time |
| session_01DnfY2KTmyX1Y4STRsU4tFS, reviewer session_01DnfY2FdT2nX7GwBsxmfJVH | #360 |
| session_01DnfY2H9fW7NCa9JeDH1MGu, reviewer session_01DnfY2HgH1YANBiHaajKxt9 | #302, #444 |
| session_01DnfY2Fa87rBtKGY4VUdVru, reviewer session_01DnfY2Hbtpimaky2VVErjgT | #361 |
| session_01DnfY2HVjjpKXaLJk2AGgfN, reviewer session_01DnfY2FpnvJ5ZPPsYqqA1GE | import, usability fixes |
| session_01DnfY2HY68tBcj9J14nytev, reviewer session_01DnfY2GWphbDmr6awwMbEuA | profile plots |
| session_01DnfY2HpcoiHBws3qZUnSRk, reviewer session_01DnfY2FJD9KTdqHyYoE1Yoy | MCMC check, follow-ups |
| session_01DnfY2Frx9SQtQ99vQBXqgc, reviewer session_01DnfY2JPQmRXcHhFL9cEVNd | article, usability |
| session_01DnfY2Kekmvr2TxAtC1ESCk | #311 |
| session_01DnfY2GkGazF6ojDRRQzUqS | #312 |

## 5. Traps

**Process**
* Workers and reviewers are sessions of their own (`create_session`), reached by message. What they know must be in `notes.md` all the same.
* `gh api` on upstream is refused; read upstream by git. Live texts of issues and pull requests come from the CI monitor session. A session cannot delete branches on the fork.
* The fork's own workflows can add a commit to a PR branch: `git fetch` before you name a head.
* A frozen branch (somebody reviews it) does not move, also not for a rebase. Fixes go to `tmp-*`; the PR branch moves after the reviewer's check.
* Stacked branches: put the lower one on the real merge commit with `rebase --onto` and compare the trees. Rebased copies of commits conflict.
* `git merge-tree` for each open branch after every merge.
* To save a wait: rebase on a local trial merge of the open pull requests and test there. If the real dev then has the same files (`git diff` empty) and the final rebase the same tree, the results count.
* Runs longer than two hours are stopped: save results in blocks.

**Checks that fooled us**
* `expect_equal()` compares absolutely when the expected value is smaller than the tolerance: a variance test could not fail (#300).
* A deliberate error that no test notices is a missing test. Count only hand-worked tests, written by somebody who has not read the code.
* A test that injects a failure may not hit it: a walk with growing steps jumped over the count.
* The reference job of PR 402 failed on one type of processor only (Xeon 8573C), always there: not chance. Rerunning until green would have hidden it.
* A result can be finite, smooth and wrong with nothing failing (M2 of #300, M of 0 in #412). Compare with integration or by hand in the corners: large effects, small errors, narrow curves.
* Changing `dev/DESIGN.md` or CONFIG-SPEC can fail tests that read them.
* Times measured beside other R runs vary by a factor of 2. Final timings need a quiet machine.

**Cost**
* 15 GB of memory: three heavy R runs at once at most.
* `tools/suite.sh`: about 80 min. `tools/touched.sh`: about 60 min. Install of R: a minute (`CLAUDE.md`). Building the 0.2.0 model: 37 to 48 s for the large ones; the new engine 2 to 5 s.
* Residuals with random effects on Opakapaka: 10 to 12 s per call before the first, then seconds each; hours for all.
* Memory gate: a case fails above 1.10 of its baseline. `opaka_setup` was at 1.1007 once; now 0.863 thanks to the last commit of #299 (`.opal_setup_check_shares()`), 1.085 without it. Look at it with every change of setup.
* When committing a new folder: `.gitignore` leaves out what it does not list, silently. Check with `git ls-files`.
* A test of a package that is missing must run in the library layout of the CI (packages outside `.Library`): a pull request failed twice on this (441).
* A pull request that needs a new memory baseline waits for the one that brings it (442 after 445), **and takes `dev` in afterwards:** the memory check reads the baseline of the branch, not of the merge (448).
* Answers to Copilot are given and resolved before each merge (`resolve-copilot.sh`).
* A worker's count of checks can be double: read the results file.

## 6. Standing rules of the lead

* **Statistical correctness comes before computing time**, unless the lead overrules it in a case. Models are judged on their statistical performance first.
* **Test integrity:** no test is skipped, loosened or rerun to get a pass; a failure is explained first.
* Nothing is written to upstream by a session. The lead opens, reviews and merges.

**Open with the lead:** default of #362; penalty scale of the cap after the MCMC test (#351); whether an issue is wanted for posterior predictive checks and PSIS-LOO (offered 2027-01-01).

## 7. Branches on the fork

**Keep:** those of section 3; `tmp-298-spec-tests` until stage 6; `tmp-340-reference-results` until just before #309. **Can go** (the lead deletes): branches of merged pull requests, and `tmp-301-benchmarks-runs`, `tmp-301-laplace`, `tmp-301-memory`, `tmp-301-c1-base`, `tmp-newest-packages*`, `tmp-427-windows`, `tmp-360-rss`, `tmp-benchmark-heap-step`.

The first session's handover of 2026-12-25 with details on #299 and #300 is in this file's history (before 2027-01-01) and in `../opal-stage-1b/`.
