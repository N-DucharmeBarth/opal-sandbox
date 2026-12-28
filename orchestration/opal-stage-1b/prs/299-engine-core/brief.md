# Worker brief: #299, engine core with the cap of #351

**Model: Opus.** The walk is what #300 to #310 and stages 5 to 11 build on, and its numbers must be right. The spec-test author is Sonnet, the reviewer Opus.

**Start (user, relayed by the parent, 2026-12-24):** as far as it does not depend on the Gemini review of #298. The user is away for some hours: no question goes to the user. Collect each choice that would need one in `notes.md`, "For the user", with your proposed default, and build the default. No PR.

**Base.** Checkout `/home/user/opal-299`, branch `299-engine-core`, from `298-engine-records` 9d7311a5. It will be rebased when #298 changes. So: **a change to the input tables or their builders (`R/engine-inputs.R`, `R/engine-records.R`, setup) is its own commit, separate from the engine**, with the reason in the message. Avoid such changes; prefer to say what is missing.
Notes and drafts: this folder (`/home/user/s1b`, branch `claude/opal-stage-1b-orchestrator`; pathspec commits, `git pull --rebase --autostash` first).
R: `export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8`, `Rscript --no-init-file`; `NOT_CRAN=true` for the tests.

## Read

* `/home/user/opal-sandbox/CLAUDE.md`. The issue: `../../issue-draft-07-engine-core.md`, `../../posting-2026-12-22/comment-299.md`, `../../posting-2026-12-22/comment-351.md`, and `../../issue-draft-comment-351.md` (the decided cap; it replaces the "bound" of the earlier comment). Where they differ from ENGINE-SPEC, ENGINE-SPEC holds.
* `dev/ENGINE-SPEC.md`: sections 1 to 5 in full; 6 to 8 for what #300, #302 and #361 will need from the walk; 10.1 and 10.3 for what the numeric pass must be able to give; the #299 and #351 rows of 12; 13.
* `dev/DESIGN.md` 5.1 to 5.6, 6, 7, 9; `.github/CONTRIBUTING.md`.
* `../298-engine-inputs/design.md` and `notes.md`, `../298-engine-records/notes.md` ("For other issues").
* Code: `R/engine-inputs.R`, `R/engine-records.R`, `R/dynamics.R`, `R/model.R`, `R/opal-forms.R`, and what `opal_model()` calls for growth, selectivity and the initial state. Tests: `helper-engine-inputs.R`, `helper-reference.R`.
* Prior art, not the design: `../../prototypes/engine-loop/` (`report.md`, `engine-loop.R`, `equality-seasonal.R`); `../296-engine-spec/cap-form/`, `../296-engine-spec/one-function/`.

## What it implements

| Rule | Here |
|---|---|
| R4 | the engine reads `engine_inputs` and the parameters only; never a preset |
| R20 to R22 | state `N[age, partition]` and `N0`; the unused slot for a random effect per step |
| 4.2, R10 to R13 | the walk over the event table, one function per operator |
| R23, R24 | initial state; one survivorship function for the initial state and the unfished state, usable by `opal_msy()` and projections later |
| R15, 3.3 | biology per version once, selectivity per version once; no length grid when none is needed |
| R25 | taping mode and numeric pass, the same operators |
| R26 to R29, R53 | the cap, the penalty (both demands), catch not taken |
| #384 | the engine calls the function that a form's registry entry names and has no list of forms; one documented set of arguments per quantity for growth, stock-recruitment and natural mortality |
| R7, last part | the internal tape builder for the tests |
| R51, R55 | readable, and correct before fast |

**Not here:** likelihoods, priors and the objective (#300), `opal_obj(setup)` (#301), uncentred q (#302), length-grid tails (#304), pulses within a step (#308), the deviation map beyond the identity (#361), `get_*()` (#303, #311), the penalty's scale, the cap's sharpness and the MCMC test (#351, later; `eps` stays 0.001 and is written in one place). `opal_model()` stays as it is and keeps running every user model.

## Binding points

* **Expected values come first by hand.** For every operator (removal, cap, survival, ageing with the plus group, settlement, spawning, initial state, records) a small case worked out on paper or in plain arithmetic in the test, with the working shown; then the comparison with 0.2.0. Agreement with 0.2.0 alone is not proof: both could share an error. If the specification and 0.2.0 disagree, stop at that point, write it down, and do not make one fit the other.
* **Equality with 0.2.0** at the start values and at a perturbed vector, for the four reference models: numbers at age, spawning output, unfished output, recruitment, harvest rates, predicted catch, index and composition predictions, penalty. Identical where the operations are the same, otherwise 1e-10 relative with the reason. The legacy preset throughout; the default preset where the two should agree, with each difference named by its rule.
* **Gradients** before #300 has an objective: a scalar made in the tests. Say in the design what it is (for example a fixed weighted sum of all records and the penalty, or 0.2.0's own likelihood functions fed with the engine's predictions). Compare the gradient with 0.2.0's for the same scalar if possible, and with finite differences.
* **Cap.** Every item of the #351 row of section 12 except the MCMC test: blue-shark-like case (`sum(u)` about 1, small rates at age), two fleets that share no ages at 55% each, infeasible catch finite and positive also at `hmax` 1e13 and 1e200 and at sharpness 20, the factor exactly 1 at 0 and 1e-13. Tape against the engine without the cap.
* **Tape and time** against `opal_model()` on Opakapaka, `io_yft` and `opal_baseline` (R28; the figures there are from an earlier form, so measure again). If the clear form is slower than the limit, report both; do not trade clarity or correctness for speed alone.
* **Nothing assumes** one partition, one season, annual steps, six slots, `min_age = dt`, or a length grid (DESIGN section 7).
* **0.2.0's growth errors in setup** (short length grid; `growth_plus_group = "ss3_approximation"` with Richards or cessation; reference ages between model ages): say which of these the new engine can run and which it refuses, by name. Do not swallow an error.
* **Starts of growth and catchability forms** (comment-299 of 2026-12-23): propose the rule; build it only if it is small.
* **No result changes for users.** Every existing test, message, objective and gradient stays as it is.
* Statistical correctness before speed. Credit borrowed code, equations and ideas where they are used and in the PR text (for example Kim 2026 for the hinge, Methot and Wetzel 2013, TMB's `logspace_add`).
* Never write to upstream; push only `299-engine-core` or `tmp-299-*`, to the fork. No NEWS edit (its text goes in `pr-draft.md`). No model names in commits. Others at work: #379 (setup, verbs, legacy).

## Phase 1: design only

Write `design.md` here, at most three pages: functions with signatures and one line each; what the engine returns in taping mode and in the numeric pass (names, dimensions, units); how the walk dispatches; how versions and partitions index; what is reused from `dynamics.R` and what is written again, with the reason; the internal builder; the fixed set of arguments per process function; the known-answer cases (a table: case, rule, how the expected value is found); the equality tests and tolerances; the gradient scalar; a first tape measurement from a rough version if quick; whether it should be two pull requests; what #300 will read; open questions with your default. Commit, push, stop. Final reply in 20 lines or fewer.

An independent author writes tests from the specification and `design.md` only, so names must be exact.

## Phase 2: after the design is accepted

Build; own tests; then the extended suite, R CMD check, the reference tests, the memory cases, captures against the base. `notes.md`, `pr-draft.md` (template of `.github/`, short).
