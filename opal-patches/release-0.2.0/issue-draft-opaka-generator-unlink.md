`data-raw/generate-opaka-quickstart-fit.R` (around lines 77-79) deletes the bundled fit with `unlink(output)`, then saves the new fit, and only then reads it back and runs `opal_check()`. If a check fails, the bundled fit has already been replaced by the rejected one (git can restore it, but the script should not rely on that).

Found by the Copilot re-review of #218 (comment on `data-raw/generate-opaka-quickstart-fit.R:79`). Development script only; not shipped package code.

**Proposed fix:** save to `tempfile(fileext = ".rds")`, read it back and run `opal_check()` on that copy, then `save_opal_fit(fit, output, overwrite = TRUE)`.
