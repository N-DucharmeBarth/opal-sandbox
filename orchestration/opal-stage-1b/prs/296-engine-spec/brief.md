# Worker brief: #296, `dev/ENGINE-SPEC.md` (docs only)

Branch `296-engine-spec` (checked out in `/home/user/opal`, from `upstream/dev` b69f483b). Notes and draft go to `/home/user/s1b/orchestration/opal-stage-1b/prs/296-engine-spec/` (branch `claude/opal-stage-1b-orchestrator`).

## Task

Write `dev/ENGINE-SPEC.md`, the stage 1b counterpart of `dev/CONFIG-SPEC.md`: how `opal_setup()` turns the tables into engine inputs, and what the engine computes. Step 2 is implemented and reviewed against it. It describes what the prototype showed works; it does not invent beyond the inputs. Closes #293, #294, #295.

## Read, in this order

1. `/home/user/opal/dev/DESIGN.md` §2, 5-9, 11; `dev/CONFIG-SPEC.md` (§4.4, 5, 8.5, 9.5, App. A closely).
2. `../../issue-draft-04-1b-specification.md` (scope of #296), `../../spec-outline.md`, `../../issue-draft-01` to `-03` (decisions; the "Decision" paragraph on top wins), `../../posting-2026-12-22/comment-*.md` and `issue-N*.md`, `issue-D5*.md`. For the later issues' scope: `../../issue-draft-05` to `-20`.
3. `/home/user/refs/report-part2.md` §3 (the eight rules, all go in), §4 (conflicts and resolutions), §6, §7 (decisions).
4. `/home/user/refs/engine-study-plan.md` §2, 3, 4.
5. `/home/user/refs/engine-prototype.patch`: check every claim about the prototype against this code.
6. `../../prototypes/engine-loop/report.md` (prototype P1: event list, accumulators, batched compositions).
7. `/home/user/refs/design-amendments.md`: pending DESIGN.md amendments. Cite them as "pending amendment to DESIGN.md §x"; do not edit DESIGN.md.

## Binding decisions

* #293 option 1 (new engine replaces `opal_model()`; contract v7), #294 option 1 (`catchability_unit`), #295 option 3 (downstream functions ported, no 0.2.0 view).
* Bias adjustment: reset to b = 1 for random-effect and MCMC fits comes with v7, from the deviation map.
* #305 (splines) is out of 1b. The spec-outline and #296's body still have it: leave it out.
* MCMC without bounds comes after the cap (after 1b).
* The infeasible-catch penalty scale is settled in #351 with an MCMC test: state the penalty's place and interface, no number as final.
* A recruitment deviation is indexed by its spawning step.
* 0.2.0's seasons import as `dt = 1` with pulses at `(s - 1) / n_season`.
* Loop: time-varying selectivity allowed; the unfished trajectory kept on the tape; serves Baranov as well as Pope-type removals. Cap: target at most 5 % tape.
* Use DESIGN's setting names for catch methods (`"harvest_rate"`, `"continuous"`, `"pope"`), see report-part2 §4.10.

## Structure

1. Scope and status (what 1b runs, stage messages lifted and kept, contract label)
2. Layers and objects (config, setup, engine inputs, object; stored configuration; build purpose; tape settings per build)
3. Engine inputs (every table: columns, types, units, example rows; event order; interval flag; versions; biology versions; observation records and accumulators; deviation map M; cap bound; parameters, map, bounds, priors, random set, phases)
4. The walk (state, operators, order, pseudocode of one step; initial state; unfished numbers; terminal record; taping mode; random-state slot)
5. Catch and the cap
6. Observations and likelihoods (row-local reference forms, lean and batched forms, zero cells, objective = reported terms)
7. Recruitment deviations and bias adjustment
8. Catchability
9. Settings and `config_format` 2 migration; seasonal import; `min_age`
10. Outputs (`get_*()` table shapes, ADREPORT set, projections at 0.2.0's scope)
11. Removal of the 0.2.0 engine and contract v7 (the bundle of numerical changes, legacy behaviour of each)
12. Tests that define done (per issue #297-#304, #307-#312, #351, #352, and the held ones by name)
13. Decisions recorded (#293-#295 and 2026-12-20) and open questions

Rules numbered (R1, R2, ...) so issues and reviews can cite them. Short: about 6,000 words or less; tables and pseudocode over prose; plain, precise English for fisheries scientists, in CONFIG-SPEC's style. Do not duplicate CONFIG-SPEC; point to it.

Settle here, each with a proposed answer and one line of reason: annual index and composition rows in a model year split by `year_start_month`; `parameters.share` across versions after 1b (io_yft's shared selectivity levels must keep working).

The held issues are posted (2026-12-22): #360 `min_age` (N3), #361 deviation map (N1), #362 deviation window (N1b), #363 `opal_simulate()` (N2), #364 zero-count cells (D5), #365 MCMC without bounds (D4), #366 prior machinery (D7). Cite these numbers; use no `{{...}}` placeholder.

Also in the PR: one-line pointers in CONFIG-SPEC §9.5 and Appendix A, placed so that `git merge-tree --write-tree` is clean against `origin/337-followup` and `origin/347-setup-start-messages` (both edit CONFIG-SPEC). Nothing else. The DESIGN.md §9 and §11 entries of #296's acceptance (the decisions, the stock-recruit question) go in the later amendments PR; say so in the draft.

## Checks

* Every field, function, table column and setting named as existing: grep it in the code at the base. Mark anything new as new.
* The event order and pseudocode reproduce 0.2.0's sequence: trace them against `opal_model()` / `do_dynamics()`.
* Every number quoted is in a source file, with the source named in `notes.md`, not in the spec.
* R is not needed unless you want to verify a behaviour (`CLAUDE.md` has the set-up).

## Deliver

* Commit on `296-engine-spec` (message without model names; trailers as below) and `git push -u origin 296-engine-spec` to the fork only. Never push to `dev` or `main`, nor to upstream.
* `notes.md` (base, head, sources of numbers, decisions you made, merge checks) and `pr-draft.md` (line 1 `# <title>`, body from line 3, following `.github/PULL_REQUEST_TEMPLATE.md`; "NEWS: none"; "Closes #293, #294, #295, #296"). Commit them in `/home/user/s1b` and push that branch; touch no other file there.
* Final reply, 25 lines or fewer: head SHA, word count, the decisions you made where the inputs were silent or disagreed (with your default), open questions for the project lead, anything unverified.

Commit trailers:

    Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
    Claude-Session: https://claude.ai/code/session_01DnfY2HxAj7oAisPXT19tb8
