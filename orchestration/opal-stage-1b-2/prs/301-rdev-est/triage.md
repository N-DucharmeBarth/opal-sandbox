# Rulings on the review of the rename (a8839b36), 2026-12-31

| Finding | Ruling |
| --- | --- |
| 1 `opal_from_legacy(random = "rdev_est")`, or any unknown name, gives a model without random effects and no message | Fix: an unknown name is an error; for `rdev_est` it names `rdev_y`. NEWS |
| 2 object read with `readRDS()`: the error does not say that `opal_save()` and `opal_read()` mend it | Fix: one sentence, only when the object has a former name |
| No hint for `rdev_est` on 0.2.0's engine | Stays: "unknown parameter" is clear |
| Hint in errors of arguments that are refused anyway | Out: the cut of about 16 lines |
| Cut `.opal_stored_names()`; one helper for the two directions | Yes, if point 2 does not need them |
| Merge with #303 | Whoever is second. `derived` of #303 may hold the engine's names: look then |
