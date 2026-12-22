# Gemini review of PR 344 (#342) at b5ab164, condensed (user-run, 2026-12-18), with orchestrator triage

Gemini ran the plot, opal-object and io-yft tests (2,787 pass), rendered the IO yellowfin article and looked at every figure. Its clean list:
* identity, save/read and update;
* legacy, opal_from_fit, MCMC and random-effects objects;
* the mixed-model guard;
* single models at dt 1/3, 1/12 and 0.25, and with year_start_month != 1;
* colour subsetting and the palette;
* the figures, apart from B1 and N4.

## Blocking
* **B1. Units.** plot_recruitment() and plot_initial_numbers() divide by 1e6 and say "millions". Configured models count in thousands (count_units "1000s"), so the article's recruitment figure is 1000x too small. **Fix:** take count_units (and mass_units) from the configuration record and convert correctly; the default weight_units of plot_catch follow mass_units. Add a test with count_units "1000s" and "n".
* **B2. Calendar matching across models.** Multi-model plot_cpue() matches on each model's own step number (ts), not on calendar time.
  * Partially overlapping model years give a false unmatched error.
  * A different dt or year_start_month silently puts observations in the wrong season panel.
  **Fix:** match on an exact calendar key (absolute start month plus step length), by index name. Models whose dt differs stop with a classed error naming them (don't try to align annual against quarterly). Test the three reproductions.
* **B3. Panels by catchability version.** Panels are built from catchability version labels, so by_blocks() splits an index into extra panels; relative scaling is per block and depends on model order; strips repeat the version names. **Fix:** panels by index name and season; relative scaling by (model, index, season). Test with by_blocks(), and with the two model orders.

## Should-fix (all to do)
* **S1.** plot_hrate(): index first_yr_catch relative to first_yr for opal_from_legacy() models.
* **S2.** Season labels: use all the months of a step, labelling only when they fall in one season (dt = 0.5 on quarterly seasons, and a year start of month 2).
* **S3.** plot_cpue() with no indices, or with all indices use = FALSE: a classed error (plot_no_cpue) naming the model.
* **S4.** One helper for the report point (last.par.best), used by all six plot functions.
* **S5.** colours = validation: character, fully and uniquely named, no NA or empty values.
* **S6.** Fix the stale comment in plot-style.R and the tautological order test, which should use colours = expected.
* **S7.**
  * NEWS stays in pr-draft.md (the project's convention: the release PR collects NEWS). Gemini's NEWS point is not a bug.
  * **Do** add the test-plots-configured.R row to tests/testthat/_test-times.csv (#329's convention).
  * Cache built objects (opal_build) in the test helpers.

## Nits (all to do)
* **N1.** plot_prior_posterior()'s prior colour should come from the opal palette.
* **N2.** Roxygen @param data on the list-taking functions, and @details on plot_initial_numbers().
* **N3.** x breaks on plot_recruitment(); the grammar for duplicate labels; a clear error for an empty list.
* **N4.** The refined model and C2 coincide in the article plots. Say so in the text, e.g. "the refined model and C2 overlap almost everywhere". No style change.

## Design questions
* **DQ1.** The configuration record should be built from the configuration's own metadata, not from .opal_adapter_context()'s index_split. **Do it now**, together with the memory fix (option 2): a small record of scalars and names taken directly from cfg, which is cheaper and survives the adapter's removal in 1b.
* **DQ2.** Plots rebuild a tape for every call (the article renders 9 io-yft tapes). Route to 1b: plots on opal_report() or plain-R trajectories, reusing the cached runtime.
* **DQ3.** Partitions, pools and areas in the plots: route to 11a, 11b and 7.
