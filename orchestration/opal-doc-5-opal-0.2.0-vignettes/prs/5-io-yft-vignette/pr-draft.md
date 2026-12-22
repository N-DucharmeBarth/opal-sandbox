Add the Indian Ocean yellowfin case study; refresh About and home for opal 0.2.0

## Summary

Adds a second case-study page, simulated Indian Ocean yellowfin tuna compared with Stock Synthesis 3 and the operating-model truth, adapted from opal 0.2.0's `io-yft-ss3-comparison` article. The page reads the package data and `inst/extdata` results from the installed opal, so no fits run at render and no caches are added to this repository. Also refreshes the About page and the homepage for opal 0.2.0.

Builds on #5's D1 (`5-opal-0.2.0`, opal 0.2.0 in `renv.lock`); merge that first. The branch has one commit on top of D1's head, so it merges with a merge commit after D1.

Closes #5

## Changes

* `assets/io-yft.qmd` (new): site front matter and code folding as the 'opakapaka page; short introduction for site readers, "illustrative, not management advice" sentence, link to the package article, an opal-version note (the page renders with opal 0.2.0; the stored results bundled with it were made with opal 0.1.5, as the "Versions" table shows) and a "Versions" table (opal, stored-results opal, R, RTMB). Refits stay `eval: false`.
* `_quarto.yml`: "Indian Ocean yellowfin case study" in the Vignettes menu.
* `index.qmd`: listing card for the new page (after the 'opakapaka card) and, in the development-status callout, the line "The site's vignettes render with opal 0.2.0; each page states which opal version made its stored results.".
* `assets/images/io-yft.png` (new) and `assets/customizations/components.css`: the fourth listing card's background is now a map of the Indian Ocean assessment regions instead of `bet.png` (a bigeye photo, left in place for a future BET card).
* `assets/about.qmd`: "What opal does" refreshed against opal 0.2.0's NEWS and NAMESPACE (phased estimation, `opal_jitter()`/`opal_multistart()`, `opal_profile()`, `opal_grid()`, `opal_compare()`, stored fit diagnostics, `opal_project()` and `opal_msy()`; "in active development" dropped for projections and MCMC; no simulation self-test claim, which opal 0.2.0 does not export); "Learn more" lists both case studies. The SC22 link there (`assets/opal-sc22-wp.html`, broken from inside `assets/`) now reads `opal-sc22-wp.html`.
* Development and SC22 pages unchanged.

## Verification

* Local render (R 4.6.2, opal 0.2.0) of `assets/io-yft.qmd`, `about.qmd` and `index.qmd`: no errors, 18 embedded figures on the new page.
* Temporary render workflow (fork branch `tmp-5-render-d2`, the deploy workflow's set-up without the deploy step; run 48632223168, success): R 4.5.2, opal 0.2.0 (RemoteSha 02a0ad2), RTMB 2.0. The new page, About and home render without errors; the nav entry, card, homepage line and About links are present. After the pre-PR review fixes (`138eb6a`) the three pages were re-rendered locally; no new tmp render.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Gn3F4EHUW4No7XsDu
