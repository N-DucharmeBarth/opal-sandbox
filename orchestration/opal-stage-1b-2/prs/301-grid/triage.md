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
