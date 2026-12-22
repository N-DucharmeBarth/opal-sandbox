# Review: opal-documentation D2 `5-io-yft-vignette` @ `8f1953f` (base D1 `fc95d22`)

Reviewer: Sonnet, report only. Compared against opal `v0.2.0` (`02a0ad2`).
**Counts: 0 blocking, 3 should-fix, 3 nit.**

Limits: R was not installed (no render, no run of the page). The fork is not
attached with API access, so run 48632223168 and its logs could not be read
(`gh api` refused, anonymous API too); only the workflow file on
`tmp-5-render-d2` was read (it matches `deploy-connect.yml`'s set-up and does
not deploy). Cache contents were read with Python `rdata`.

## Should-fix

1. **The page says the stored results come from opal 0.2.0 / R 4.6.2; they
   come from opal 0.1.5.** `assets/io-yft.qmd:74-83` (callout): "The stored
   fits were made with `opal` 0.2.0 under R 4.6.2". The bundled
   `inst/extdata/io_yft_vignette_cache.rds` at v0.2.0 has `opal = "0.1.5"`,
   `commit = "7c31f3d"`, created 2026-12-07; the last commits touching the
   cache/fit files predate the 0.2.0 tag. The "Versions" table
   (`io-yft.qmd:1052-1065`) and the credit section (line 1049) print the real
   values, so a reader sees "0.2.0" in the callout and "0.1.5 (commit
   7c31f3d)" in the table. The R version of the stored fit is not recorded in
   the cache, so "R 4.6.2" is unverified. **Verified** (cache read).
   Fix: "The stored results were made with opal 0.1.5 (see Versions) and load
   under 0.2.0's model contract v6"; drop the R version claim or say what the
   cache records.
   The same wrong provenance is in `index.qmd` ("Case studies use opal
   0.2.0.") and the About links ("(`opal` 0.2.0)"), see 3.

2. **About: "simulation-based model checking" is not a 0.2.0 feature.**
   `assets/about.qmd` (new bullet "Stores a fit ... and simulation-based model
   checking"; the "Focused on diagnostics" line at the top has the same
   phrase). opal 0.2.0 exports no simulation self-test / recovery / PPC
   function (NAMESPACE has only RTMB's `simulate` generic, used inside
   projections, R/projections.R:375; NEWS mentions only "RTMB's latent OSA and
   simulation methods are retained"). The old text ("capability for simulation
   self-tests") was already loose; the rewrite re-asserts it while tightening
   every other bullet. **Verified** (grep of NAMESPACE, R/, NEWS). Fix: delete
   the phrase, or say "simulated-data case studies".

3. **Home page says "Case studies use opal 0.2.0." but SC22 and the IO YFT
   results do not.** `index.qmd` callout (new line). It sits under "The case
   studies presented here", which include the SC22 working paper and
   presentation; D1 keeps those as submitted (their numbers are 0.0.3-era
   caches, rendered with 0.2.0 only for compatibility), and the IO YFT stored
   fit is 0.1.5 (item 1). **Verified** by D1 plan/notes and the cache. Fix:
   "The 'opakapaka and Indian Ocean yellowfin case studies render with opal
   0.2.0; the SC22 documents are as submitted." (and drop "(`opal` 0.2.0)"
   from the About links or make it "renders with").

## Nit

4. `io-yft.qmd:190-192, 1047`: links to
   `https://github.com/N-DucharmeBarth/opal-sandbox` and paths `code/rtmb/...`
   come from the bundled `io_yft_reference$source` (repository
   `N-DucharmeBarth/opal-sandbox`, script `code/rtmb/scripts/04-...`, commit
   `047af02`). The paths are pre-reorganisation (CLAUDE.md: now
   `shared/ss3-to-opal`, `case-studies/io-yft/scripts`); the repository may not
   be public to site readers. Inherited from the package article; mention or
   leave. **Plausible.**
5. `io-yft.qmd` front matter keeps `vignette:`/`%\VignetteIndexEntry`,
   `editor_options`; harmless on the site (opakapaka.qmd does the same). No
   action. The page sets `echo: true` against the site default `echo: false`
   (documented decision, fine) and it sets `code-fold` only here, so it differs
   from opakapaka.qmd (plain `format: html`, code shown); acceptable, say so.
6. `about.qmd` still says "opal is under active development" (kept; fine) while
   the old "projections and MCMC are in active development" line is gone, which
   is right for 0.2.0 (`opal_project`, `opal_mcmc` exported and documented).

## Checked and clean

* **io-yft.qmd vs opal's article** (full `diff`): only front matter (title,
  `echo: true`, `editor_options`), "article" -> "page" (2 places), the new
  Introduction/version callout/"Nothing is downloaded or refitted" sentence and
  the Versions section. Analysis code, tables, figures and credits unchanged;
  nothing dropped. Text that says "the article uses the stored fit" was
  updated.
* **No refits at render**: the only fitting chunk (`#| label: fit`) is
  `eval: false`; the stored fit is read with `opal_read(system.file(...))`;
  all other numbers come from `data(io_yft_*)` and `io_yft_vignette_cache.rds`
  (`cache$models$age_sf`, `$multistart`, `$bridge`). No network, `set.seed`,
  `sample()` or download in the page. The new Versions chunk uses
  `cache$opal`/`cache$commit`, which exist (0.1.5 / 7c31f3d), so the
  `sprintf`/`data.frame` has four rows.
* **Data present in 0.2.0**: `data/io_yft_{data,parameters,map,reference}.rda`
  and `inst/extdata/io_yft_{vignette_cache,age_sf_fit,multistart,bridge}.rds`
  exist at `v0.2.0`; the contract-v6 `opal_read()` of the stored fit is what the
  package article itself does.
* **Links**: `[...](opakapaka.qmd)` and `#versions`, `#building-age-sf`,
  `#how-we-got-here`, `@sec-minima` resolve; external links are the package's
  own. `about.qmd`'s fixed SC22 link `opal-sc22-wp.html`, `opakapaka.html` and
  `io-yft.html` are right for a page in `assets/`.
* **index.qmd / _quarto.yml**: card path `assets/io-yft.html`, title text,
  description style, `display-order: 4` follow the opakapaka entry; the grid
  (`max-items: 8`, `page-size: 6`) holds four cards; the menu entry sits in the
  Vignettes menu with the same `href: assets/<name>.html` form. YAML is valid
  and indentation matches.
* **About claims against 0.2.0** (all verified in NAMESPACE/NEWS/R): phased
  estimation `opal_obj(phases=)`, `opal_phases()`; `opal_jitter`,
  `opal_multistart` (distinct minima), `opal_profile`, `opal_grid`,
  `opal_compare`, `opal_check` (estimability/convergence), `opal_osa`,
  `opal_save`/`opal_read`; `opal_mcmc` with default `SparseNUTS::sample_snuts`;
  `opal_project(uncertainty = "mvn"/"mcmc")` with explicit future inputs;
  `opal_msy` documented as deterministic fixed-biology equilibrium MSY, "not
  management advice". Likelihood list unchanged (README agrees).
* The tmp workflow file mirrors the deploy set-up (R 4.5.2, setup-renv, Quarto
  1.8.27, TinyTeX) and has no deploy step; it lives only on `tmp-5-render-d2`
  (not in the PR diff, which has 4 files).
* PR scope: 4 files, one commit on D1's head; no `renv.lock`/opakapaka change.
