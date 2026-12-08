# #199 Opakapaka second minimum (article only)

* Branch `199-opakapaka-second-minimum` on the fork, head `cda82b1`, base
  `upstream/dev` `92f7ce1` (one commit).
* Decision (user): keep the bundled fit (objective 1832.412) and the golden
  reference; change nothing stored; document the other minimum.
* Change: `vignettes/opakapaka-fit-review.qmd`, new section before "Continue
  and save the assessment".
* Verified: article rendered with the branch installed (R 4.6.2, opal from the
  branch); numbers match the issue (1831.669 from jitter_1/jitter_2, 1832.412
  from 6 starts, delta 0.743, final depletion 0.6837 / 0.6816, `par_sel`
  element 2: -2.759 / -2.178). Tests `test-golden-opaka`, `test-hessian-pd`,
  `test-newton-polish` pass. `R CMD check` not run (nothing under `R/`).
* The `opt$par` names of `par_sel` are all `par_sel`, so the article gives the
  position among the `par_sel` elements, computed from the fits.
* Open: `phased-estimation.qmd` still says "lower minimum" in prose; not
  touched (outside this issue).
