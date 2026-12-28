# #301, curves by partition (`301-curves-by-partition`): worker's brief

**Goal.** The new engine keeps every curve by partition, and an event or record uses the biology and selectivity of each partition, so that the sexes stage (11a) and the outputs still to be written (#301 B2 to D, #303, #310 to #312) find that shape. **No result of a model with one partition changes.** `opal_setup()` goes on refusing models with sexes or areas.

**Decided by the project lead (2026-12-28).**

1. Curves by partition now, before #301 B2 (not at stage 11a).
2. A fishery fishes in one area.
3. **Selectivity at length, default:** one curve per fishery, for all partitions in its area (sexes, growth morphs, both). **On request:** a user can give a fishery different curves at length for different partitions of any kind, not sex alone: any grouping that `by_partitions()` takes. Setup then says so in a message.
4. Selectivity at age may differ between partitions, by fishery.

Why: `idea-selectivity-by-partition.md` and `review-selectivity-idea.md` here.

**Read, in this order.** `../../../opal-engine-design-check/report.md` (sections 2, 3, 6) and its prototypes 01, 02 and 06 (README, then `run.R` of 01); opal's `dev/ENGINE-SPEC.md` 2 to 7 and 13.2, `dev/DESIGN.md` 5.1, 5.4, 5.5, 6, 7, CONFIG-SPEC on `version_map`, `by_partitions()`, joint compositions and groups within a version; the code `R/engine-*.R`; `.github/CONTRIBUTING.md`.

**To do.**

* `.opal_engine_curves()` returns weight, natural mortality, spawning potential, selectivity and selected weight as `[age, partition]`, also with one partition; keys and curves at length by partition, stored once where partitions share them.
* Events, removals, index records, accumulators, composition records and initial removals name what each partition uses. How they name it is yours to propose (the prototype has "sets", one row per combination): choose what is simplest to read, one place per fact, and no wider table than needed. Write the choice and what you rejected in `notes.md` **before** you build it, and send it to the orchestrator in at most 15 lines; go on without waiting.
* Compositions: the curve at length acts inside the sum over partitions when it differs, and once after the sum when all partitions share it (faster, as today). R58 holds for each partition with its own key. The plain and the batched form agree.
* Leave room for selectivity = curve at length x curve at age `[age, partition]` (stage 5, "combined"), and say in the spec that this is the meaning. Do not build it: a fishery still has one of the two.
* Nothing wrong in silence below `opal_setup()`: what the builder or the engine does not run (movement, spawning inside the step, the `spawning` shares W other than the default, areas of fleets, whatever else you find) stops with an internal error that names it, and not only in the tape builder. What the engine now runs right for partitions that differ is no longer refused by `.opal_engine_one_biology()`; what is left of that guard is called where the engine is entered, not only by the tape builder.
* Specs: ENGINE-SPEC (tables, curves, sections 3 to 6, 13.2: the cap per area is settled by one removal event per area, *(proposed)*), the rule that every public table or report at age or at length carries `partition` from its first version *(proposed)*, DESIGN 5.5 and the decision log (the four decisions above; section 7), CONFIG-SPEC where the default and the message belong (stage 11a). Text of the default and of the message now, the message itself with 11a if setup cannot reach it yet: say which.

**Not in this part.** Lifting setup's stage messages, W, joint samples by sex, offsets, movement, the initial state with movement.

**Tests.** Numbers first by hand or from another route, never copied from the new code. At least: every bundled model and the engine's test models give the same objective, terms and gradient as `upstream/dev` to the last bit, or to 1e-14 with the reason; two identical partitions equal one; partitions that differ in growth, M, weight, maturity, selectivity at length and at age, against values worked out in the test; one curve shared by two partitions and another for the third, with groups of sex, of morph and of both; the shared and the general path of the compositions agree; gradient against differences; each new error. Prototype 01 has checks to start from (say so in the test). No test skipped, loosened or given a new value to pass; a hand-made input of an existing test may get the new layout when its expected numbers stay.
Mistakes on purpose, at least 15 (partition 1 used for all, two partitions swapped, the curve after the sum, a key shared by mistake, ...): each noticed by a test.

**Speed.** Tape time, gradient time and number of operations on `io_yft`, `opal_baseline`, `wcpo_bet`, Opakapaka: `upstream/dev` against yours, alternating, at least three times each. Not slower beyond noise with one partition; if it is, say so and stop.

**Where.** Worktree `/home/user/opal-301p`, branch `301-curves-by-partition`, base `upstream/dev` 96d9bf53. Push only `tmp-301-partition` on the fork (`origin`); no other branch, no pull request; nothing is ever written to `N-DucharmeBarth-NOAA/opal`. Part B1 (`tmp-301-object`, 643c1c17) is not in the base and is frozen for a review: do not touch it, but merge it in a throwaway worktree at the end and run its tests with yours. It hashes the engine's inputs, so say what an object stored before this change does when read after it.

**Readability is a goal of its own** (R51): short functions, plain comments, names a stock assessment scientist understands.

**Machine.** `export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8 OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 NOT_CRAN=true`; `Rscript --no-init-file`, from `/tmp`; install into `/opt/lib301p` (new), never into `/opt/renv46`; base for comparison: make `/opt/lib96d9` from the base commit. At most three R processes. Commands near a minute, long ones in parts side by side or in the background: `/tmp/claude-0/s/001378285473/scratchpad/suite.sh <key> <lib> <checkout> <jobs>` runs every test file in its own process (make the folder `suite-<key>` beside it first). Stop only what you started.
At the end: whole suite, extended tests (`OPAL_EXTENDED_TESTS=true`), new test files on R 4.5.3 (`/opt/r45/bin/Rscript`) if they read stored files, `R CMD check`.
Commit messages and files name no model, apart from the last lines of a commit message: `Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>` and `Claude-Session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa`.

**Give back** (files in this folder, not committed by you): `notes.md` and `pr-draft.md` (title on line 1 as `# ...`, opal's template, NEWS entry in it if a user can see anything, else say that there is none). Then a report of at most 20 lines: commits, numbers, what is different from this brief, questions that need a ruling.

## Added by the project lead (2026-12-28, after the start)

> Add both now

1. **Which fish a sample covers.** Each composition record names a set of partitions, and its prediction sums over these alone: a sample marked "female" is compared with the females the fishery took (all morphs of that sex), an unmarked one with everything. The set comes from `compositions$sex` and the partitions; a sex that no partition has is an error. Samples of one accumulator may have different sets. Female and male rows of one fleet, time and type: read CONFIG-SPEC on joint compositions (reservation R9, stage 11a); fitting them as one joint sample is not in this part, and must not become two separate samples without a word.
2. **Length to weight bins by partition.** A weight sample's mapping uses the length-weight relationship of each partition: a rebinning matrix for each partition where they differ, one where they share it (fast path as today). The observed bins, their pooling and the size range stay one thing per sample: say in the spec what they are when the relationships differ. A relationship that changes over the steps stays an error (stage 8, ENGINE-SPEC 13.2).

Setup goes on refusing such models. Same rules for tests, mistakes on purpose and speed; for 2 a hand-worked case with two relationships whose bins differ.
