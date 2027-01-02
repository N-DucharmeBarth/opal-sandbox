# Article: opal benchmarked against SS3, v0.2.9003

## What this changes

A short article for the website, under "Case studies": does opal give the same answer as Stock Synthesis? It compares the two on the simulated 'opakapaka stock, and keeps two questions apart.

* **The calculation.** With the numbers of Stock Synthesis put in, the new engine's spawning biomass is 2.7% above it on average, 6.0% at most. The time of the catch and the sizes of the fish within the year explain all of it: a test model with both in the middle of the year is within 0.1%. That is what stage 6 of the design plans.
* **The fit.** opal's estimate is 15% above that of Stock Synthesis. With the time of the catch within the year and the standard error of the indices (0.0001) as in Stock Synthesis, the estimates agree to 1%. The tighter the indices, the more the time of the catch matters: 4 points at a standard error of 0.1, 12 at 0.002. With these settings the 25 further years of data that Stock Synthesis had change less than one point.

What opal does is calculated when the article is rendered (35 seconds). The numbers of the Stock Synthesis run, the test model and the fits with changed timing are in `inst/extdata/opaka_ss3_benchmark.rds` (25 KB), made by `dev/ss3-benchmark/make-results.R` in six minutes. The script reads the model from the article, so there is one copy of it. Its fits with changed timing alter the loaded engine for that session; nothing under `R/` changes.

**The version in the title.** The article stops when opal gives other numbers than those stored, so a pull request that changes them has to renew the page. With a later version and the same numbers it is built, and a line at the top names that version. Tried for all three cases: the version of now, a later one, and other numbers.

It needs the corrected Opakapaka example (#433), and one sentence in `dev/vignettes/opakapaka.qmd` points to it.

## NEWS

> * New article: opal benchmarked against SS3.

## Checked

* Rendered with the package installed; figures looked at, also in a narrow window. The index in `_pkgdown.yml` names every article; `pkgdown::check_pkgdown()` could not run here (the R package quarto is missing), so CI is its first run.
* The test files that read articles or stored files pass (7 files, 871 checks, 0 failures, 8 skipped). The whole suite and `R CMD check` were not run.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally (not run)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (none)
- [x] Roxygen documentation regenerated if signatures changed (none changed)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KTmyX1Y4STRsU4tFS
