# Update README and vignettes for opal 0.2.0

## What this changes

Brings `README.Rmd`/`README.md` and four vignettes up to 0.2.0 (text and links only): release-first installation (`@v0.2.0`, `@main`, then `@dev`); 0.2.0 status note and contract v5 -> v6 refit advice; links to the release site instead of `/opal/dev/`; `main` R-CMD-check and pkgdown badges; features for growth models, `growth_sd_model`, `opal_fit()` arguments, `opal_jitter()`/`opal_multistart()`, phased estimation, `opal_compare()`, `opal_phase_records()`, `opal_par_index()`; IO yellowfin and the 'opakapaka second minimum in the case studies; citation wording. Quickstart and Projections point to `opal_multistart()` and Phased estimation; Assessment tools gets `opal_compare()`, `opal_par_index()` and a note that profiles use a single phase; the seasonal CPUE article notes contract v6.

Refs #228 (closing keywords do not fire for a PR into `dev`; close it by hand after the `dev` -> `main` merge).

## Numerical impact

- [x] No change to model output

## Checklist

- [ ] `devtools::check()` passes locally (docs only; not run)
- [x] Regression / golden-output tests updated if outputs changed (n/a)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (n/a)

NEWS entry (not added; for the release-prep PR): "Documentation: README and vignettes updated for 0.2.0 (#228)."

Performance rationale: not applicable (no code change).
