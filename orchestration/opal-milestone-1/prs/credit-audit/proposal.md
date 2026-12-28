# Credit audit: proposed scope (for the user, 2026-12-24)

From `inventory.md` (47 rows: 8 not credited and sure, 18 to check, 21 credited). opal is GPL (>= 3), so the copied GPL-3 code (TMBhelper) and GPL (>= 2) code (RTMB vignette) may be used; the credit is missing, not the permission.

1. **Now, one documentation PR in stage 1a:** rows 1 to 8 (author, source and licence for `check_estimability()`, `extract_fixed()` and `cmb()`; papers for the bias ramp, recruitment, residuals, convergence measures, NUTS), row C on the double normal (code followed SS3) and row 24 (the Opakapaka assessment). Two wrong help sentences found on the way (`cmb()`, "with depensation").
2. **`sbt` (answered by the user, 2026-12-24):** the first version of opal (its first commits) was ported by Darcy Webber from `sbt`, his own package. So the author himself brought the code in, and he is an author of opal: no permission question on what we know. The licence of `sbt` is not known to us. The PR of point 1 says it plainly in the README and in `dev/DESIGN.md`: "The first version of opal was ported by Darcy Webber from his package sbt (quantifish/sbt)." Optional: ask him how he wants `sbt` cited.
3. **To check with the new engine (#299 to #306):** the rest of group B, since much of that code is replaced; the new files get their sources when written.
