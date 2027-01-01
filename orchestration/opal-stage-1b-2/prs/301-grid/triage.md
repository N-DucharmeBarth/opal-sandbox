# Rulings on the two reviews of #301 C2 (077c860d), 2026-12-31

Both: nothing blocking. Scenarios are identical to the same configuration fitted alone; Opakapaka equals the 0.2.0 engine to 3e-12; no checkpoint gave a result of something else.

| Finding | Ruling |
| --- | --- |
| A1, B-S2c `directory` that cannot be written: noticed after each fit, which is lost | Fix on both engines: checked before the first scenario; a fit is kept when its checkpoint cannot be written, with a warning |
| A2, B-S2b configurations given to a grid of the 0.2.0 engine | Refuse before the first fit, one text |
| B-S2a one configuration instead of a list | Say so |
| B-S1 no text says which scenario it belongs to | One line before each scenario: `scenario 'x' (2 of 27)`, as a message; what a fit says follows it |
| B-D1 role of `x`; scenarios of another model | First sentence of the help: `x` gives the settings of the fits, not a scenario. No check of calendar or fleets |
| B-D2 example with loops; print method | The example in the help: yes. Print: a short one if the class has none *(small)* |
| B-D3 size: each configuration stored twice; `resume` sets up and builds every scenario for its key (12.6 s each) | Drop `settings$scenarios` on the new engine if nothing reads it. The key: from the configuration and what else enters it, without building, if the result cannot differ; else leave it and write the time in the help |
| B-D4 no checkpoints for `opal_grid_mcmc()` | C3 decides, tell its worker |
| A nits, B's three small cuts | Yes |
| Three mistakes not noticed | A test each |

## Check of the fixes at e74f125d (2026-12-31)

Clean. Two nits (cause lost when a good checkpoint cannot be read; `directory = NA`): with Gemini's findings. Head frozen for Gemini.

## Gemini's review of e74f125d (2026-12-31, `gemini-review.md`)

Run again by me: 1 to 5, all as reported.

| Finding | Ruling |
| --- | --- |
| 1 `opal_estimates()` of a scenario with random effects only | Fix (same as B2 of the profiles) |
| 2 `opal_compare(parameters = TRUE)` with a scenario without estimates | Fix |
| 3 `resume` does not know a checkpoint when `x` was fitted in between | Fix: no control and the default control are one |
| 4 `fit_args` not checked, and no warning on the bias adjustment, when nothing is estimated | Fix both; the names of `fit_args` are checked before the first scenario |
| 5 `directory` that is no single text; a scenario named NA | Fix |
| 6 object of another contract | Fix |
| 7 two tests that hold with the check after the fits | Fix |
| 8 old record of the set-up in a reused model; a second warning | Fix |
| 9 to 12 | Yes |
| Design 1 `opal_compare()` names a length rule in a model without length bins | Yes: not listed there |
| Design 2 help on outputs | With #303, which is merged in |
