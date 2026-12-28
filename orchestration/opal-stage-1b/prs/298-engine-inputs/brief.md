# Worker brief: #298, setup builds the engine's inputs

**Model: Opus.** This departs from the default (Sonnet for workers), for one reason: the names, columns and keys chosen here are what #299, #300, #301, #303, #308 and #361 are written against, and ENGINE-SPEC leaves part of them open. A wrong structure is found only when those pull requests are built. The spec-test author is Sonnet, the reviewer Opus.

**Starts** when #297's Gemini fixes have passed the reviewer's check and the full suite and `297-form-registry` is moved to that head; the PR need not be open (user, evening of 2026-12-23). If the PR or its CI changes that branch, #298 is rebased. Settle small points by the specification and list them in `notes.md`; a choice that changes results or accuracy waits for the user. Checkout `/home/user/opal-298`, branch `298-engine-inputs`, from the head of `297-form-registry`; rebased onto `dev` when #297 is merged. Only this worktree. Notes and drafts: this folder (`/home/user/s1b`, branch `claude/opal-stage-1b-orchestrator`; pathspec commits, `git pull --rebase --autostash` first).

R: `export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8`, `Rscript --no-init-file`.

## Read

* `/home/user/opal-sandbox/CLAUDE.md`; the issue: `../../issue-draft-06-engine-inputs-setup.md` and `../../posting-2026-12-22/comment-298.md`. Where they differ from ENGINE-SPEC, ENGINE-SPEC holds. Known case: the comment asks for a bound of the cap from the data. Setup no longer builds one (R26, R27).
* `dev/ENGINE-SPEC.md`: sections 1 to 3 in full; 4.2 and 4.3 (what the walk will read); 5 to 7 for the fields the later pull requests need; the #298 row of section 12; 13.
* `dev/CONFIG-SPEC.md` 4, 5.2 to 5.6, 5.10, 5.12, 5.13, 8.4, 8.5, 9, 10; `dev/DESIGN.md` 5.2 to 5.5, 5.8, 6, 7; `.github/CONTRIBUTING.md`.
* Code: `R/opal-setup*.R`, `R/opal-legacy.R` (the adapter, from `.opal_adapter()`), `R/opal-forms.R`, `R/opal-structure.R`, `R/config-*.R`; for what the numbers mean, `R/model.R` and `R/dynamics*.R`. The prototype `../../prototypes/engine-loop/` shows an event walk; it is not the design.
* The harness of #307: `tests/testthat/helper-reference.R`, `test-reference-0.2.1.R`.

## What it implements

| Rule | Here |
|---|---|
| R3, R4 | `engine_inputs`, plain R, no RTMB call; `options` holds resolved choices, the engine never sees a preset |
| R7, R31, R30 | flat `index_obs` and `comp_obs`; records hold positions into them, the cells above 0 and `log_norm` |
| R9 | what depends on the map is made by a function that can be called again with another map, random set or mode |
| R10 to R13 | events, their order, explicit survival, removals with an optional interval, step 0 and `terminal` |
| R12 | default catch timing follows `catch_method`; edited rows stay; the errors |
| R14 | rows that span two model years; lifts `stage_year_start` |
| R15, R16 | versions and `version_index`; `share` across versions stays |
| 3.3 | biology versions; lifts `stage_vector_basis`; models without a length grid |
| R17, R18 | records, accumulators, samples in steps without catch, both presets |
| R19 | parameters converted once |
| R23 | `options$initial_f_pulses` |
| R33 | `deviation_map` as the identity only; the rest is #361. The parameter name stays as R33 says for the end of the stage: propose when it changes |

**Not here:** the walk and the cap (#299), likelihoods (#300), `opal_obj(setup)` on the new inputs (#301), uncentred q and `config_format` 3 (#302), `length_grid_tails` (#304), pulses within a step (#308), the deviation map beyond the identity (#361), `min_age` (#360, its own small pull request; read `min_age` from the configuration and assume neither value).

## Binding points

* **0.2.0 keeps running on `dev` until #301.** `opal_obj(setup)` uses `setup$inputs`, so that stays until then; R3 describes the end state. Proposed default, for your design message to confirm or improve: setup returns both; the adapter's own limits apply to `inputs` only. For a model that only the new engine will run (`stage_year_start`, `stage_vector_basis`, no length grid) setup succeeds, `inputs` is NULL and `opal_obj()` stops with a classed error that says which version runs it. Every existing configuration gives the same `inputs`, messages, objective and gradient as before.
* **One source per number.** Building both sets of inputs must not compute the same thing in two ways without a test that they agree. Share the functions where the result is the same; do not make the new inputs by translating the adapter's data list, which would carry its limits over (six slots, one partition, uniform grid).
* **Equality is shown field by field:** a test maps each field of 0.2.0's data and parameter lists to its place in `engine_inputs`, for every bundled model and the presets that apply, with the exceptions of CONFIG-SPEC 8.5 named. A field with no counterpart is listed with the reason.
* **Nothing assumes** one partition, one season, annual steps, six values, `min_age = dt`, or a length grid. Tests call the builder with `dt = 1/4` and, below setup, with two partition rows.
* **Real models.** The swordfish B7 and albacore M3 configurations of the handover review: `git -C /home/user/s1b show origin/claude/opal-milestone-1-orchestrator:orchestration/opal-milestone-1/handover-review/scripts/` (`00`, `01`, `10`, `11`). Decide in the design how they become small tests in the package without the sandbox; the full ones run locally and are reported.
* **Row order** in any table changes nothing but row numbers (invariant 8). Test by shuffling every table.
* **Cost of setup.** The benchmark cases `opaka_setup` and `io_yft_setup` gate time and memory, and setup now does more. Measure early; if the gate trips for a reason that is right, say so in the design message, because the user must then accept it with a label.
* `print.opal_setup()` summarises the inputs in a few lines. Object size matters for saved objects: report it.
* Every error names the table, the row and what to change, and has a class listed in CONFIG-SPEC section 9. Correct the CONFIG-SPEC sentences of ENGINE-SPEC's precedence table that this issue implements (5.3, 5.4, 5.13; the lifted stages of 9.5).
* Statistical correctness before speed (R55). Readable R (R51): one function per table. Credit borrowed code, equations and ideas where they are used and in the PR text.
* Never write to upstream; push only this branch or `tmp-298-*`, to the fork. No NEWS edit (its text goes in `pr-draft.md`).
* Others at work: #348 (fit outputs by name; `R/opal-forms.R`, `opal_estimates()`) and #379 (silent changes: verbs and bias rows). Run `git merge-tree` against their branches when they exist and report conflicts.

## Known traps

* The composition and month rules differ by row type: annual catch is split, annual index and composition rows are not (R14).
* Legacy compositions are catch-weighted for a fleet with catch in *any* step, steps before `first_catch_step` included; 69 samples of `io_yft_data` fall in steps without catch (R18).
* `creep_step` follows time, not the table (3.4).
* Table edits can leave `origin` unchanged, so "edited" is decided by content too (R12).
* A `get_growth()` error was once turned into NA in setup (Gemini B1 on #297): never swallow an error in a check.

## Phase 1: design message only

No package code yet; experiments in a temporary folder are fine. Write `design.md` here, at most three pages: every table of `engine_inputs` with columns, types and units, and one real example (opakapaka) of each; the builder's functions with signatures; what is shared with the adapter; the behaviour of lifted cases until #301; the field map from 0.2.0 (as a table); new and changed messages with class and exact text; the tests on real models; measured cost of setup; whether the work should be two pull requests (for example events, versions and biology first, then records and parameters) and where the cut would be; open questions, each with your default. Check that #299, #300 and #361 can be written from the tables alone, by sketching what each reads. Commit (pathspec), push, stop. Final reply in 20 lines or fewer.

An independent author writes tests from the issue, ENGINE-SPEC and `design.md` only, so names and messages there must be exact.

## Phase 2: after the design is accepted

Build; own tests; then before any review: full suite with `OPAL_EXTENDED_TESTS=true`, R CMD check, the reference tests, the memory cases, and captures of `inputs`, messages, objective and gradient against the base. `pr-draft.md` in the template of `.github/`, short; `notes.md`; `gemini-review-prompt.md` after the pattern of `../297-form-registry/`.
