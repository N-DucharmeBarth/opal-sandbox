# Triage of the review of #380 (032bb70a), 2026-12-23

Nothing blocking. The figures match the issue text (checked by the orchestrator).

| Finding | Ruling |
| --- | --- |
| V1 the second way out can stop `opal_setup()` when a sample loses all its fish | accept: name `cfg$data$compositions` and `cfg$data <- opal_data(cfg$data)` in the text from `opal_setup()`; test it |
| V2 import without `var_adjust` or `row_fi` gives no warning | accept |
| V3 only samples on the model's bins are added to the end bins | accept, in `weights()`; the port says it already |
| V4 two test gaps | accept |
