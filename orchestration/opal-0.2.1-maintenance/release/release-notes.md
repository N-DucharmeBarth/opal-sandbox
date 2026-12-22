## opal 0.2.1: maintenance release

Bug-fix release on top of 0.2.0. **No change to the scientific model
contract** (it stays `opal_model_contract_v6`): fits saved with 0.2.0 read
unchanged.

### Fixes

- Random-effect models: `opal_fit()` no longer fails with "`obj` does not
  reproduce `opt$objective`" when the start is far from the optimum (#232);
  refits and `opal_attach_fit()` on a fitted object start the Laplace inner
  optimisation from the configured random effects (#261); a failed start
  evaluation is reported with the cause and retried once (#267).
- Cessation growth with SD-linear variability: the default `log_SD1` and
  `log_SD2` come from the curve at `A1` and `A2` (#222), and `A2 <= A1` or
  `L2 <= L1` is an error (#224).
- `plot_composition()` and `opal_osa()` show pooled `minbin`/`maxbin` end
  bins with their pooled boundaries (#221).
- `opal_compare()` and `opal_phase_records()` accept a numeric `elapsed`
  (#226); `opal_obj()`/`opal_fit()` reject unsupported `makeadfun_args` (#265).
- CI and articles: `render-rmarkdown.yaml` no longer skips documents after a
  force-push (#220); the Opakapaka quickstart-fit generator and the
  `opakapaka-fit-review` article are more robust (#225, #227).

### Behaviour changes to know about

- Default `log_SD1`/`log_SD2` for cessation growth with SD-linear variability
  change (on the bundled parameter sets the default SD at `A2` falls by about
  40%, and with `growth_age_offset = 0` the SD at `A1` rises by 10-24%); fits that use the default SDs change. Models that set them
  themselves, and saved fits, are unchanged.
- For an unfitted random-effect object, reports, diagnostics, plots and the
  MCMC start are at the configured random effects.
- `plot_composition(scale = "auto")` uses densities when pooled end bins make a
  row's bin widths differ.
- `opal_obj()` and `opal_fit()` reject `intern = TRUE`, `ADreport = TRUE` and
  non-`NULL` `integrate` or `profile` in `makeadfun_args` (also under
  abbreviated names; the defaults stay accepted) (#265). Reading, saving or
  updating an object applies the same check, so an unfitted object saved with
  0.2.0 that carries one of these values no longer reads. To recover it,
  `readRDS()` the file, drop the entry from `makeadfun_args`, and rebuild it
  with `opal_obj()`. No fit with these values can exist from 0.2.0.

Full details: `NEWS.md` (0.2.1).
