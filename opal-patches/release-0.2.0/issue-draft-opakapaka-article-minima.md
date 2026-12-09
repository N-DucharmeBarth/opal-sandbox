`vignettes/opakapaka-fit-review.qmd` (around lines 110-131) runs a live `opal_multistart()` and then indexes `ms$fits$minimum_2` and calls `opal_compare()` unconditionally; the prose hard-codes the number of minima, "Both pass `opal_check()`" and "second minimum". The seeds are fixed, so the result is deterministic on a given platform, but a BLAS or compiler difference that changes the grouping of minima would abort the article render, and convergence alone does not guarantee both fits pass `opal_check()`.

Found by the Copilot re-review of #218 (comment on `vignettes/opakapaka-fit-review.qmd:111`).

**Proposed fix:** either compare stored, verified fits for the two-minimum example (as #191 does for IO yellowfin), or guard the comparison with `if (nrow(ms$minima) >= 2L)` and generate the prose from the results (number of minima, `opal_check()` outcome).
