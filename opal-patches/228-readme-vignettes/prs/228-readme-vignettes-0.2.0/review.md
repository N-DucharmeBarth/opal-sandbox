# Pre-PR review: opal `228-readme-vignettes-0.2.0` @ 179a3d0 (base upstream/dev 02a0ad2)

Reviewer: Sonnet, docs PR, read-only. Checked by reading the code and NEWS at the head
(R not installed; nothing was run, so every item below is **plausible** unless marked
verified-by-reading). Counts: **blocking 0, should-fix 1, nit 4.**

## Should-fix

1. **`vignettes/seasonal-cpue-impact.qmd:160, 164-170, 201, 213`: operational text still says v5, contradicting the new v6 sentence (line 19).**
   Line 19 now says 0.2.0 uses contract v6 and that v4 *and* v5 fits must be rebuilt. The
   rebuild section was not touched: line 160 "The packaged `opaka_quickstart_fit.rds` ...
   already record scientific contract v5" (wrong at 0.2.0: `.opal_model_scientific_version`
   is v6, `R/opal-fit.R:5`, and identity is strict, `R/opal-object.R:300`); heading
   "Rebuilding fits from contract v4 or earlier" (a v5 fit also needs it); "then fit a new
   object under v5" (line 170); `opal_save(rebuilt, "assessment-v5.rds")` (line 201);
   "existing v5 object's checks show as stale" (line 213, historical for opal_validation_v3).
   Failure scenario: a reader following the page rebuilds a 0.1.1 (v5) fit, is told the
   result is "under v5", and names it `assessment-v5.rds` although it is v6. The README
   and Quickstart now send readers to exactly this section for the v5 -> v6 rebuild.
   Fix: line 160 -> "record the current contract (v6)"; heading -> "contract v5 or
   earlier"; "under the current contract"; `assessment-current.rds` (or `-v6`). Leave
   line 14 and the v4/v5 comparison table (historical) and line 213 (validation v3 note,
   but say "existing object's"). Status: plausible (read only).

## Nits

2. `vignettes/assessment-tools.qmd:336`: "`par_sel[2]` ... and array notation (`par_sel[1, 2]`)" reads as the same element. In `R/opal-par-index.R` they are different examples; the mapping depends on the map (opal_par_index may return several array elements for one printed name). Suggest "e.g. `par_sel[2]` ... versus `par_sel[1, 2]`; `opal_par_index()` gives the element(s) for each".
3. `README.Rmd:61` / `README.md`: "`opal_fit(newton_steps = )` ... polishes the optimum with Newton steps". The default is 0 (no steps) and they apply only to fixed-effects-only objects (`R/opal-fit.R` roxygen, `@param newton_steps`). Suggest "optionally polishes ...".
4. README status note: "Fits saved with 0.1.1 (contract v5)". Any fit saved by 0.1.2 is also v5 (the change is in 0.1.3, NEWS). Suggest "saved with 0.1.1 or 0.1.2 (or any dev build before 0.1.3)", or "saved under contract v5".
5. Badge labels are inconsistent: new main badges are "R-CMD-check main" / "pkgdown main", the dev ones "R-CMD-check" / "pkgdown" (alt text says "(dev)"). Cosmetic; could add "dev" to the dev labels.

## Checked and clean (verified by reading code/NEWS at the head)

* `opal_fit()` has `verbose`, `start`, `newton_steps` (`R/opal-fit.R:595-596`); `start` is a named vector or list from `opal_jitter()`; default newton_steps 0.
* `opal_compare()` returns a data frame (class `opal_comparison`), one row per fit, or per fit and phase with `what = "phases"`; "tabulates fits of the same model" matches the roxygen. `opal_phase_records()` returns per-phase records. `opal_par_index()` semantics (`par_sel[2]` = second estimated parameter in `opt$par` order, array notation `name[row, col]`) match the roxygen, apart from nit 2.
* `growth_model` is `vonB`/`richards`/`cessation` (`R/growth.R:281`); `growth_sd_model` is `"cv"`/`"sd"`, `"sd"` = SD linear in mean length (`R/growth.R:365-367`, NEWS 0.1.2).
* `opal_profile()`: single phase (`update <- list(phases = NULL)`, `R/opal-sensitivity.R:~51`), each point starts from `x$fit$parameters` with the profiled element replaced: matches the new sentence. `prior_mapped_only` already covered at `assessment-tools.qmd:254`. NEWS 0.2.0 says the same.
* Contract: 0.2.0 = `opal_model_contract_v6`, changed in 0.1.3 (#155) from v5, 0.1.1 was v5; NEWS entries "0.1.3" and "0.2.0" exist; identity check is strict, so "must be refitted or rebuilt" holds.
* `opal_phases()`, `opal_update(phases=)`, `opal_jitter()`, `opal_multistart()` exist and are in `_pkgdown.yml`; "Phased estimation" is second under Assessment workflow; IO yellowfin under Case studies; the IO article has the multiple-minima section (`@sec-minima`); the opakapaka review article uses `opal_multistart()` and finds the second minimum (NEWS #199).
* Links: every article target exists (`quickstart`, `opakapaka-fit-review`, `projections`, `io-yft-ss3-comparison`, `seasonal-cpue-impact`, `phased-estimation`); relative links in the vignettes resolve; `grep opal/dev/` leaves only the Development documentation row (README.Rmd:44, README.md:57; the two `blob/dev/` GitHub links in the seasonal article are source links, fine).
* Badge workflow files `R-CMD-check.yaml` and `pkgdown.yaml` exist and both run on pushes to `main` (so the `?branch=main` badges have runs). Tag `v0.2.0` exists on upstream (02a0ad2), so `@v0.2.0` installs.
* `citation("opal")` with no `inst/CITATION`: R builds one from DESCRIPTION (Authors@R present, Version 0.2.0), so the sentence is right. Not run here.
* README.md matches README.Rmd (only line wrapping differs). The projections "same refine loop" sentence matches the Quickstart loop.

## Not verified (worker also did not)

`pkgdown::check_pkgdown()`, `dev/check-site-links.py` on a built site, and the new `main` badge URLs were not run; rendering shows only articles that exist at the root site once `dev` -> `main` merges (the root site shows the old README/vignette text until then).
