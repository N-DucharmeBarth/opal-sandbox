Render the site with opal 0.2.0; update the 'opakapaka vignette (#5)

## Summary

First of two PRs for #5. The site's single R environment (`renv.lock`) moves
from opal 0.0.3 (`dev` @ `5f4e10f`) to opal **0.2.0** (`v0.2.0`, `02a0ad2`),
and the 'opakapaka vignette is brought to the 0.2.0 API with new cached
results. The SC22 working paper and presentation stay as submitted: their
caches are untouched and they render the same text and numbers under 0.2.0.
The IO yellowfin case study follows in a second PR, which closes #5.

## Changes

* `renv.lock`: opal 0.2.0 (`RemoteRef v0.2.0`, `RemoteSha 02a0ad2f...`) and
  the versions opal 0.2.0 locks for its RTMB stack: RTMB 1.9 -> 2.0 (opal
  0.2.0 needs RTMB >= 2.0), TMB 1.9.21 -> 1.9.25, RTMBdist 1.0.4 -> 1.2.1,
  Matrix 1.7-1 -> 1.7-6. Their other requirements were already in the lock;
  nothing else changes. R stays 4.5.2; `deploy-connect.yml` is unchanged.
* `assets/opakapaka.qmd`:
  * fits with `opal_obj()` + `opal_fit()` (bounds from `get_bounds()`, the
    same values the page set by hand, plus a bound on `log_sigma_r`
    ([log 0.1, log 2]) in the random-effects model; Newton polish for the
    fixed-effects fit; fit checks, and the render stops on a cache miss if
    they fail), `opal_rtmb()` + `RTMB::sdreport()` for standard
    errors, `opal_report()`, `opal_save()`/`opal_read()` for the fits;
    `cpue_creep` (0, fixed) added to the parameters and map;
  * the random-effects model starts from the fixed-effects estimates and is
    refined with a tighter relative tolerance until its checks pass (from the
    old starting values `opal_fit()` stops: see notes);
  * new caches in `assets/cached/opakapaka-0.2.0/` (`paka.rds` bundle with
    the `sdreport`s, simulated CPUE and a version record; `opal_fe_fit.rds`,
    `opal_re_fit.rds`), made by running the page's full build-and-fit code
    once with opal 0.2.0 (cache miss) under R 4.6.2;
  * an "opal version" note and a table of the versions that made the cache
    versus the versions rendering the page; convergence table from the fit
    checks and the separate estimability result; "Next steps" links the package articles (Review an Opakapaka
    Fit, Quickstart, projections, assessment tools) in place of the retired
    `vignette("projections_opakapaka")`.
* `assets/opal-sc22-wp.qmd` (two code comments and one path, no text or
  figure changes): the cache-miss branch reads the MCMC fit from the
  repository's `assets/cached/opakapaka/opaka_mcmc_fit.rds` instead of the
  installed package (byte-identical to the copy in opal 0.0.3 and 0.2.0),
  and the "pinned to commit 5f4e10fe" comment now says which opal made the
  cached results.

## Verification

* Full build-and-fit code of `opakapaka.qmd` run with opal 0.2.0 (R 4.6.2,
  RTMB 2.0, TMB 1.9.25), cache miss: both fits pass `opal_fit()`'s checks
  (convergence, max gradient 8.8e-9 FE and 2.2e-4 RE, positive-definite
  Hessian, bounds, numbers at age, `opal_diagnose()`'s biological checks),
  and its separate estimability check finds all parameters estimable. Local `quarto render` of the page (cache hit) and of
  the WP (HTML) under 0.2.0 succeed.
* The WP's live BET objective decomposition (rebuilds `opal_model`) still
  reproduces the cached optima within its 1e-5 check under 0.2.0.
* Render of the whole site with this branch's `renv.lock` exactly as
  `deploy-connect.yml` does (R 4.5.2, `setup-renv`, Quarto 1.8.27, TinyTeX),
  without the deploy step, and the same render of `main`, on a temporary
  fork branch (run 48444465782): both renders succeed; this branch installs
  opal 0.2.0 @ `02a0ad2`, RTMB 2.0, TMB 1.9.25, RTMBdist 1.2.1, Matrix 1.7-6
  on R 4.5.2; the opakapaka page renders from the new cache (cache hit) with
  no warnings.
* WP and presentation before/after (text of the HTML and PDF, embedded
  figures): the WP's HTML text and the presentation's text are identical;
  29 of 30 WP figures and 31 of 32 presentation figures are byte-identical.
  The one that differs in each is the same panel: the CPUE trajectory panel of
  the 'opakapaka posterior-predictive figure, whose 50 trajectories are drawn
  with `sample()` before any `set.seed()` (WP line 2047; the only earlier seed
  is in the cache-miss branch), so it changes on every render, with either
  opal version. The WP also saves it to `cached/pres/paka-cpue-ppc.rds` for
  the presentation. In the PDF text only that panel's axis ticks differ.

## Notes for reviewers

* The random-effects fit fails from the page's original starting values
  (`opal_fit()` cannot re-evaluate the optimum on a fresh objective); an opal
  issue is drafted separately. Starting from the fixed-effects estimates
  gives the same optimum.

* The opakapaka results change slightly from the 0.0.3 cache (spawning
  biomass by up to ~2.7%; model changes between 0.0.3 and 0.2.0, contract
  v6); the page says the SC22 documents keep their 0.0.3 results.
* The render of current `main` installed RTMB 2.0 although `main` locks
  RTMB 1.9, so the live site already renders with RTMB 2.0.
* Once merged, PR #4 and the `ndd` branch also render with opal 0.2.0.
* A merge into `main` deploys to Posit Connect; please check
  https://connect.fisheries.noaa.gov/opal/ afterwards.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KY1UVtvsNNQirrWfw
