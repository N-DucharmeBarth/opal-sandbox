# Design review of #299 (engine core): brief for an independent reviewer

You review a design before it is built. Read it cold. Nobody's opinion of it is given here, and you should not look for one: do not read `STATUS.md`, `notes.md`, `brief.md` or any review in this repository.

## Read

* The design: `orchestration/opal-stage-1b/prs/299-engine-core/design.md` (this folder).
* From opal, `git clone https://github.com/N-DucharmeBarth/opal`, commit 9d7311a5 (branch `298-engine-records`): `dev/ENGINE-SPEC.md`; `dev/DESIGN.md` sections 2, 5, 6, 7, 8; `dev/CONFIG-SPEC.md`. The code that builds the engine's inputs (`R/engine-inputs.R`, `R/engine-records.R`) and the 0.2.0 engine (`R/dynamics.R`, `R/model.R`) as you need them.
* The prototype's measurements: `orchestration/opal-stage-1b/prototypes/engine-loop/report.md`; the cap's: `orchestration/opal-stage-1b/prs/296-engine-spec/cap-form/`.

ENGINE-SPEC has had its own reviews. The question is whether **this design implements it and will hold** in the later stages. If you find an error in ENGINE-SPEC itself, say so apart.

## Points

1. Order of events within a step, and what each observation sees (start, middle, end of the step; several pulses).
2. Fish are conserved. The cap of #351 at and near its limit: value, derivative, penalty, what the user is told.
3. Plus group, first age, initial state and equilibrium agree with the dynamics.
4. Steps of a month, a quarter and a year.
5. Differentiability and the tape: branches on parameters, size, MCMC and random effects (#361).
6. Do partitions (sex, area) and later stages (blocks, seasons, Baranov) fit without a rewrite?
7. Legacy preset against the 0.2.0 engine: where numbers must be equal, where they may differ, and why.
8. Speed and memory expectations against the prototypes.
9. Names readable for a fisheries scientist.
10. What the test plan cannot catch.

**Work out at least two small cases by hand from the design alone** (one with two fleets and a binding cap, one with the plus group and the initial state) and compare with the answers of the test plan. Show the working.

You may run R for arithmetic and for experiments (`CLAUDE.md` says how to install it; not needed for the hand cases).

## Output

`design-review.md` in this folder: findings ranked **must-fix**, **should-fix**, **question**, each with the place, what goes wrong in a concrete case, and a proposed change; then the hand cases; then what you checked and found right, and what you did not check. Plain words, tables where they help. At most four pages. There is no second round, so say what would change your mind.

Commit it on your own branch `claude/opal-299-design-review` of this repository and push that branch only. Nothing is written to opal, the fork or upstream; no pull request, no comments. Do not change the design or any other file. Commit messages name no model.

When done, send one message to the session that created you (`send_message`, session_id `"@parent"`): the counts by rank, the must-fix findings in a line each, and the commit. Few and final messages.
