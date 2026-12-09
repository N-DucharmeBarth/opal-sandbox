# opal #228: Update README & vignettes/* to opal v 0.2.0

Posted by the user from `release-0.2.0/issue-draft-readme-vignettes-0.2.0.md`; the issue body (read 2026-12-09, open, no labels, no comments) is identical to the text below.

Now that 0.2.0 is released on `main` (`v0.2.0`), `README.Rmd` (and so `README.md`) and some vignettes still describe the pre-release, `dev`-only state. Bring them up to date for 0.2.0. Text and links only; no change to model code or numerics.

## README.Rmd

- [ ] **Installation:** it only offers `remotes::install_github("N-DucharmeBarth-NOAA/opal@dev")`. Lead with the release (`remotes::install_github("N-DucharmeBarth-NOAA/opal@v0.2.0")`, or `@main`), then the development version from `@dev`.
- [ ] **Development status note:** mention that 0.2.0 is the current release and that saved fits from 0.1.1 (scientific contract v5) must be refitted or rebuilt (contract v6; see NEWS 0.1.3 and 0.2.0).
- [ ] **Links to articles:** the Quickstart, saved-fit review and projection links point to `/opal/dev/articles/...`. Point them to the release site (`/opal/articles/...`), keeping the "Development documentation" row in Resources for `dev`.
- [ ] **Badges:** the build badges show `dev` only ("Build badges show `dev`"). Add `main` badges for R-CMD-check and pkgdown (or a release badge for `v0.2.0`), and update the sentence.
- [ ] **Features, growth:** says von Bertalanffy (optionally with SS3 GrowthModel 3 K multipliers) only. Add the alternative growth curves from 0.1.2 (`growth_model`: Richards and growth cessation) and SD-linear variability in length at age (`growth_sd_model = "sd"`).
- [ ] **Features, estimation:** add `opal_fit(verbose =, start =, newton_steps =)`, `opal_jitter()` and `opal_multistart()` (multiple minima), phased estimation (`opal_phases()`, `opal_update(phases =)`), `opal_compare()`, `opal_phase_records()`, `opal_par_index()`, and the optimisation diagnostics stored on the fit.
- [ ] **Case studies:** IO yellowfin (`io-yft-ss3-comparison` article, including the multiple-minima section) is not listed; add it next to 'opakapaka and WCPO bigeye. Mention the 'opakapaka second minimum (`opakapaka-fit-review`).
- [ ] **Citation:** consider a citation for the 0.2.0 release (e.g. `inst/CITATION` with the version), or keep the SC22 paper and say which version it describes.
- [ ] Re-knit `README.md` from `README.Rmd`.

## Vignettes

Already 0.2.0-level (spot-check only): `phased-estimation.qmd`, `opakapaka-fit-review.qmd` (see the separate issue on its minima assumption), the multiple-minima section of `io-yft-ss3-comparison.qmd`.

- [ ] **`quickstart.qmd`:** the "refine-fit" loop (repeat `opal_fit()` until `validation$fit$passes`) predates `opal_multistart()`; add a short pointer to `opal_multistart()` / `opal_jitter()` and to the Phased estimation article as the next steps when a fit does not pass or may not be the global minimum. Check the "Projections and older workflows" section against the 0.2.0 API.
- [ ] **`assessment-tools.qmd`:** mention `opal_compare()` (fits side by side) and `opal_par_index()` where diagnostics and sensitivities are discussed; check its sensitivity examples against the 0.2.0 behaviour of `opal_profile()` (single phase; priors with `prior_mapped_only`, #223).
- [ ] **`projections.qmd`:** same "refine" loop as the Quickstart; align the wording with the Quickstart.
- [ ] **`seasonal-cpue-impact.qmd`:** describes the v4 -> v5 change; add one sentence that 0.2.0 uses contract v6 and that the rebuild advice still applies to older saved fits.
- [ ] All articles: links to other articles should be relative (they are, mostly) or point to the release site, not `/opal/dev/`.
- [ ] `_pkgdown.yml`: check the article index and navbar order show the new articles (Phased estimation) prominently.

## Done when

`README.md` is re-knitted, `pkgdown::check_pkgdown()` passes, the release site's home page and articles describe 0.2.0, and no README or article link points to `/opal/dev/` except the explicit development-documentation link.
