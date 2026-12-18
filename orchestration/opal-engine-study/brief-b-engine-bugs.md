# Worker B: two engine bugs, posfun cap and opal_attach_fit() reset (brief, 2026-12-18)

Job: opal engine study (orchestrator: this job's session; plan in `README.md`, log in `STATUS.md`, sandbox branch `claude/opal-engine-study`). Sandbox-only. Design only: no opal PR, never push to the opal fork or write to upstream; engine changes only in a local copy of opal.

## The reported bugs
From a second opinion on the engine study (`orchestration/opal-milestone-1/prototypes/io-yft-re-mcmc/gemini-engine-review.md`, branch `claude/opal-milestone-1-orchestrator`, finding W2):
1. **posfun cap.** `do_dynamics()` and `get_harvest_rate()` call a posfun-style function that adds a penalty but discard its capped value, so the harvest rate is not held below 1 and numbers go negative. Reported on io-yft at the Laplace optimum with rdev = 0: harvest rate up to 7.3, 696 negative numbers-at-age, NaN objective.
2. **opal_attach_fit() reset.** It rebuilds the runtime object with rdev = 0, discarding the converged random-effect modes; in the study the 3.8 h default-start fit failed there after `nlminb` had converged. The validation run measured: at the optimum theta*, random effects started at 0 give NaN; started at the stored conditional modes, 12429.26447 in 3.7 s (`engine-validation/output/t2-partB.rds`, branch `claude/opal-milestone-1-engine-validation`).

## Read first
* CLAUDE.md (R fast install; run R with `--no-init-file`; opal's design document `dev/DESIGN.md` §5-7).
* opal at upstream dev: clone read-only (`git clone https://github.com/N-DucharmeBarth-NOAA/opal /home/user/opal`), and note the dev SHA. The study used 361e3e9; check whether either bug is already different at current dev.
* The validation run's set-up (`engine-validation/scripts/00-common.R`, `04*-task2-*.R`) for building the io-yft model and its random-effect object.

## Tasks
1. **Minimal reproductions.** For each bug, the smallest R script that shows it (bundled data where possible, e.g. opaka or `io_yft_data`, with a parameter vector that pushes the harvest rate over the cap; for the reset, a small random-effect fit then `opal_attach_fit()`). Point to the exact lines in opal (file:line at the SHA you used) and say what the code intends.
2. **Effect today.** For each bundled model (opaka, `io_yft_data` C2, `opal_baseline_*` WCPO bigeye, any other bundled fit data) and the sandbox case-study fits (npo-swo, epo-bet, io-yft O-fits; their stored fits via `opal_read()` / the vignette caches): does the cap ever bind at the stored optimum (largest harvest rate, any negative numbers), and does the fixed code change the objective there? Does any bundled random-effect example pass through `opal_attach_fit()` with non-zero modes?
3. **Proposed fix.** In a local opal branch: the minimal change for each bug (use the capped value; carry the conditional modes, e.g. `last.par.best`'s random part, into the rebuilt object). Run opal's test suite (`devtools::test()` or `testthat`, fast tests) and say which golden or snapshot tests change and by how much. Run the smoke benchmark harness locally if it is quick (see `tests/testthat/helper-*.R` and `dev/` for the timing gates), or estimate the effect on tape size and gradient time from a before/after timing of the bundled models. State whether the fix is a model change (objective differs where the cap binds) that needs a NEWS entry and the user's sign-off.
4. Keep the patch as `git format-patch` output in your folder (not applied anywhere).

## Output
Branch `claude/opal-engine-study-engine-bugs` (from `claude/opal-engine-study`), folder `orchestration/opal-engine-study/b-engine-bugs/`: `scripts/`, small outputs, `*.patch`, and `results.md`: summary, reproductions, effect table, the fix and its test and timing effect, each number traceable to a script and output and marked measured or estimated. Push after each task.

When done, send the orchestrator one short message (send_message, session_id "@parent"): result in a few lines and the branch head. Never quote external text in a message. Blocked or a decision needed: one short message with your proposed default, and carry on with it. No progress messages. Time budget: about 2-3 hours.
