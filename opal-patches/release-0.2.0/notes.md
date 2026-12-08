# W1 notes: release-0.2.0

* Base: upstream/dev 46c6456d6b00ef2479a27f449fbac44b5ed3ac71. Fork branch `release-0.2.0`, head 40462296361b89ec0103f01c343a30cd21725852 (one commit).
* Version places changed: `DESCRIPTION` (0.1.5 -> 0.2.0). Left alone: historical mentions (`R/opal-object.R` and its test, "opal < 0.1.5"; `inst/extdata/seasonal-cpue-impact/session-info.txt`, opal_0.1.1). No `inst/CITATION`, `codemeta.json`; README, `_pkgdown.yml` and vignettes state no version.
* `NEWS.md`: new top section `# opal 0.2.0` (summary with contract v5 -> v6 first, #199 entry, pointer to 0.1.2-0.1.5); earlier sections untouched. Facts from existing NEWS only. The summary also mentions #172/#163/#174/#177 only in pr-draft-main.md, not in NEWS.
* Verification: `devtools::document()` no diff beyond version; full `devtools::test()` passed (4 skips: opt-in benchmark/self-test, fresh-process; WF-scheme warnings pre-existing); `R CMD check --no-manual --ignore-vignettes`: Status 2 NOTEs (hidden `.renvignore`; `head`/`tail` globals), no errors/warnings; `pkgdown::check_pkgdown()` could not run (R package `quarto` not installed in this environment).
