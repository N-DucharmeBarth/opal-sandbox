# Check of the plan: what I checked and what follows (2026-12-30)

Report of the stronger model: `report.md` (issues read live; `dev` c8b95748). Checked by the orchestrator in the code and the specifications: F1 to F6 and F9 in their main claims; the rest taken from the report. The proposals below are the orchestrator's unless "user" is written.

| Finding | Checked | What follows |
| --- | --- | --- |
| F1 work that can only be done when the new engine becomes the default is in no issue | yes | The list is kept in `OPEN-ITEMS.md`, "When the new engine becomes the default". The date stays parked. `catchability_unit = "uncentred"` (decided 2026-12-15) can only take effect then too, as today's engine only has the centred form |
| F2 `get_recruitment()`, `get_selectivity()` exist with other arguments | yes (`R/recruitment.R:70`, `R/selectivity.R:341`, both exported) | **User**, before #311 starts. Proposed: a fitted model as the first argument gives the table, anything else runs the old function until #309, so no script breaks |
| F3 #361 and #373: engine partly there, port of `opal_bias_adjust()`, `methot_taylor_ramp()`, `opal_tune_sigma_r()` not in the issues | yes (`.opal_recruitment_multiplier()`, gate) | Brief of #361 + #373 (one work package already). Two points of #377 (shared deviations; `init_from()`) cannot be met at its merge: the pull request text says so and they go to #361 |
| F4 the change of `rdev_y` to `rdev_est` reaches scripts | yes (`opal_phases()` takes parameter names, `R/opal-phases.R:453`; R33 and R48) | **User, 2026-12-30: rename to `rdev_est`**, on the new engine, as a small step of its own after B3 and before part C of #301 |
| F5 R9 against the row of #281 | partly: R35 gives b by estimation mode, and R9 recomputes when the mode changes. Missing is one sentence for a phased fit that goes from penalised to Laplace | #361 writes the sentence and one function for "b of this tape"; #281 calls it |
| F6 fast standard errors and data curvature have no issue | the code has neither. But #314's own comment asks for the Schur complement, and the curvature of a deviation is the diagonal of the inner Hessian less 1/sigma_r^2 | **No new issue.** Schur complement with #314, curvature with #362; said in both briefs |
| F7 #303: outputs outside the stored inputs, one covariance for all | not checked | Brief of #303 |
| F8 stored-format changes spread over seven issues | in part | One list in `OPEN-ITEMS.md`; to be complete before the new engine is the default |
| F9 #360 needs an answer | yes (R43, R44) | **User**, by about 18 January; if yes before #311 and #308 |
| F10 #351's MCMC test can change the scale of the deviations | not checked | #361 builds the scale as one switch; #340 B starts after #351's test is closed |
| F11 #302: where the start of q is computed | not checked | Design question of #302's brief |
| S1 to S8 | S1 in the gate | S1 with part C (labels of the gate); S2: closing stays as decided, with #309; the others into the briefs |
| Gap table: exported functions, bundled data and tests of the old call form | not counted again | `OPEN-ITEMS.md`, #309: a list "keep, internal, remove" before the work starts |

**F2, looked at again (2026-12-30).** The new engine calls neither function (it has its own, `R/engine-*.R`; only two comments name them). Users of the old two: today's engine (`R/model.R`, `R/dynamics.R`), five test files, one article of the package site (`io-yft-ss3-comparison`), three uses in two development articles. With hardly any users, one name for two functions is not worth its price. Proposed now: the tables take the names; the old two become internal under other names with #311 and go with #309.
