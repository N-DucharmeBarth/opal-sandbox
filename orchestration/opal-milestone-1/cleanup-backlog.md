# Milestone 1 cleanup backlog (one small PR, before the milestone closes)

Items held from reviews or raised by the project lead; each goes through the
usual pre-PR and independent review. Keep this list current; strike items as
they land.

## Docs
* **`opal_data()` time columns (user, 2026-12-14, after a development meeting).**
  The `form()` reference example shows a catch table with `year`, and readers
  asked whether `year` should be a generic time step or a fractional year.
  State plainly in `?opal_data` (and the catch/indices/compositions argument
  docs, and the examples of `form()` and the other verbs that build data):
  `year` is the integer calendar year; within-year timing is `month` (1-12) or
  `season` (a `seasons` row), NA for annual data; never a model step or a
  fractional year (1992.25); `opal_config(dt, year_start_month)` maps calendar
  time to steps and fractions (CONFIG-SPEC §3.2, §4; DESIGN invariant 8).
  Consider a short "Time in opal" paragraph or article section with one
  example (quarterly catch, annual and quarterly `dt`).

## Held review nits
* #244 review 3 (prs/244-verbs/review-3.md): test gaps (one-component
  helper's "none" guard, growth reset guard, partial overlap), third
  `verb_form_reset` text missing from §9.3, `?form` "fixed length
  selectivity" wording.
* #242 review 3 (prs/242-legacy-preset/review-3.md): N1 spec sentence on the
  constant prior offset after `weights(multinomial)`; N2 cpue hash covers
  index values (a value-only edit replaces io_yft's source year column); N3
  stage message for a random flag on a fixed row; N4 spec §8.4 "never by
  position" wording.
* #279 final review N2: comment reflow in `R/opal-lifecycle.R`.
* #279 re-review 2 nits (review-copilot-fix-2.md on claude/opal-0.2.2-maintenance-279-review4): empty name gets a no-op drop line (nzchar); message does not say why inert entries are dropped; local quote shadows base::quote and duplicated formals lookup.
* #242 Copilot re-review nits (review-copilot-fix-2.md on claude/opal-milestone-1-242-review5): unequal init on one row of a shared element dropped silently (recycled path takes row 1, others averaged); a pure reorder of the indices table loses source row order (hash the key sorted); spec row setup_legacy_random_bounds in §9.6 vs sibling in §9.4.

## From #246 review 5 (3335003; held for the Copilot fix round, else cleanup)

* Stale roxygen text "dispersion rows not written by default" at R/config-parameters.R:224 and :309.
* No test of opal_data_weights()'s non-finite guard.
* Test message noise.
* (accepted) intermediate commits not self-consistent; PRs merge with a merge commit.
* DQ (follow-up): a kept dispersion row changes meaning when weights() switches between Dirichlet and Dirichlet-multinomial; message when its init is not 1?

## From #270 fix check (7ef9b03)

* opal_read(rebuild = TRUE) builds the runtime twice at opal.runtime_cache_size = 0 (R/opal-io.R:179).

## From #288 review (pre-existing on dev 5a24c5c / 0.2.1)

* README Quick start (also the pkgdown home page) fits the quickstart model with defaults: it stops at max gradient 5.77e-3 and fails opal_check()'s 1e-3 gradient check (with a warning). Add `newton_steps = 5L` as the quickstart vignette does, or explain the warning.
* opal_check() failure line: name the free parameters' gradient ('max free-parameter gradient') as on the passed line (#288 fix-check nit).
* summary.opal_obj @return: name the at_bounds field (#288 Copilot-round nit).

## Decision for the project lead: default `newton_steps` (from the stage 1b orchestrator, 2026-12-15)

* `opal_fit(newton_steps = 0L)` by default, so a default fit can stop with a maximum gradient above `opal_check()`'s 1e-3 (the README quick start item above). The quick start vignette, the phased-estimation and fit-review articles and the `opal_compare()` examples pass `newton_steps = 5L` by hand. Question: make a value above 0 (e.g. 5) the default? For: default fits pass the gradient check; no hand-set argument in the docs. Against: fitted values change slightly (a numerical change for default fits; the legacy preset's golden test pins its own value), and each step costs one exact Hessian, cheap on the bundled models, to be timed on the large tuna models (io_yft, bet). Random-effect models ignore it until stage 1b issue "Newton steps after the fit for models with random effects". Raised by nmfs-ost/ss3-doc#131 (ADMB's `-hess_step`, the SS3 equivalent).
~~* opal_check(): with a PD Hessian, an estimability error other than gradients-high still probes a passing check (mock-only; #284 fix-check F1).~~ DROPPED 2026-12-18: the probe is intentional (test-blas-check.R:188, roxygen); comment added in the cleanup PR.
* opal_check(): the Hessian-test catch takes any error from .opal_hessian_pd(), not only factorisation errors; reword comment/roxygen (#284 Copilot-round nit G1).
* opal_obj(): classed error when `length(parameters$log_cpue_q) != data$n_index` (today an unclassed "Initial objective or gradient is not finite"; #321 review S2).
* `dev/update-benchmark-baseline.R` partial (case-subset) path overwrites the baseline's top-level metadata with the subset run's (drops opaka_count_measurement, memory_measurement); #321 worked around it with `measurement_runs`. Fix the script, and note the AMD/Intel mix in the top-level metadata (#321 fix check 2, M1). Candidate for #319.
* opal_obj()/opal_update(): supplied bounds whose layout does not match `object$par` (e.g. full-layout bounds with random effects) end in the unclassed 'Stored bounds do not match opt$par'; give a classed setup-style error naming the expected parameters (pre-existing on dev; #321 fix check 3).
* opal_read() recovery hint (#321 H1) lists model aliases inline (lowercase only); a stored 'WCPO-BET' or 'OPAL_BASELINE' label drops model there. Use .opal_stored_model() or the alias table instead of a copy.
* `initial_state(initial_f = )` writes rows for the fishery fleets only, so `opal_setup()` then fails on a survey fleet (io_yft); it should cover every fleet with catch, or skip fleets without (#248 finding).
* `initial_state(deviations = TRUE)` adds `initial_bias_adjustment` rows that change the initial population against 0.2.0 (io_yft C2); decide whether that default should match 0.2.0 (#248 finding, worked around by a direct edit in the vignette).
* `render-rmarkdown.yaml` renders changed vignettes on every push, fork pushes included: another per-PR CI cost to fold into the test-time issue's report (#248 finding).
* Benchmark `bet_fit` starts at the SC22 optimum (since #321) and no longer measures a fit's cost; consider a perturbed-start bet fit case (not gated, fn/gr counts) at the end-of-milestone baseline refresh (#319 design 4).
* `init_from()` with a full 0.2.0 parameter list (e.g. C2's 20-fishery list) silently misplaces 84 of 102 selectivity values, and accepts wrong lengths, NA and empty values without an error. Needs layout matching and classed validation (#248 review D1/D2; predates #248). Candidate for its own issue if the cleanup PR is full.
* **Rename the reserved composition distribution (user decision 2026-12-17).** `"dirichlet_multinomial_saturating"` names the form opal already runs (`"dirichlet_multinomial"`: concentration theta x p, effective n = n(1+theta)/(n+theta), SS3 CompError 2). Rename the reservation to the linear form, e.g. `"dirichlet_multinomial_linear"` (SS3 CompError 1, concentration n x theta x p, effective n = (1+n theta)/(1+theta)), in R/opal-forms.R:172, R/config-defaults.R:114 and CONFIG-SPEC (~l.1004, 1040, 1995 and the stage_distribution row). Document in `?weights` and CONFIG-SPEC that `"dirichlet_multinomial"` is the saturating form. Check every doc that says "linear" for it (#246 docs, opal_data_weights). Unreleased (stage 1a only), so no deprecation is needed.
* (#319 fix check 2) benchmark runner: removing its Sys.setenv(OPAL_BENCHMARK_LAYER) is caught by no test, since benchmark.yaml sets it. Also, baseline measurement_runs entry 3 lists all 25 cases although only the R-side rows were merged from it.
* (#329 Gemini DQ3) The coverage job, which is the only one running OPAL_EXTENDED_TESTS, has no per-file time breakdown, so extended-test growth is unmeasured.
* (#336 fix check) weights() with a zero-length vector shows the example c(ll = NA) in its error message.
* MOVED to issue draft 31: (user, 2026-12-18) plot_cpue() on stage-1a objects. The adapter sets data$n_season = 1, so the four quarterly index series fall into one panel per year. The predicted line zigzags across quarters, and the facet strips show engine numbers ("1 / 17 / 1": season, fishery, index). Fix: for configured objects, take the season, the calendar time and the fleet/index names from the observation tables. Facet one panel per quarter, or per catchability version, with named strips. Check the other plot_*() functions (plot_lf etc.) used in the articles for the same engine-number labels, and re-render io-yft-new-interface.
* MOVED to issue draft 31: (user, 2026-12-18) The same root cause affects the time axis. For stage-1a objects, plot_biomass_spawning() (and every plot that uses first_yr:last_yr) labels model steps 0-256 as "Year". Calendar time should come from the configuration (start and dt). io-yft-new-interface should then overlay three models in one plot_biomass_spawning(list(...), labels = ) call: the part 1 model (fit1), the refined model (fit_r) and C2 (opal 0.2.0, built from io_yft_data and cache$c2's parameters, no fit). Do the same for recruitment if it reads well. Do this together with the plot_cpue fix, and re-render.
* (PR 341 CI, 2026-12-18) The memory job reports cases improved beyond tolerance (opaka fn/gr/fit, io_yft fn/gr/trajectory median_seconds, io_yft_config peak_rss). Refresh the benchmark baseline at the end of the milestone.
* opal_obj(): length checks for log_cpue_tau, log_cpue_omega and cpue_creep like log_cpue_q's (Gemini on the cleanup PR, DQ4).
* `vignettes/io-yft-ss3-comparison.qmd`: reorder so data, fits and diagnostics come before stock status (user, 2026-12-18, diagnostics-forward principle; management quantities follow, as the comparison with SS3 requires). Check the other articles' order at the same time (io-yft-new-interface, quickstart, fit-review, phased estimation). MOVED (user, 2026-12-18): goes in the #337 follow-up PR.
