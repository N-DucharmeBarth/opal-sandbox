# opal 0.2.4

- 2026/12/XX: Maintenance release (bug fixes) on top of 0.2.3. There is no
  change to the scientific model contract: it stays `opal_model_contract_v6`,
  and fits saved with 0.2.0 to 0.2.3 read unchanged. No fitted value changes,
  and nothing that 0.2.3 built, fitted or read is refused; only scripts that
  turn warnings into errors can stop at the new warnings (see "Scripts that
  stop at warnings"). New are two functions for the bias adjustment of
  penalised recruitment deviations (#359), and warnings about models that build
  and fit but may not be what you mean. The changes are from the "0.2.4
  maintenance" milestone.

## Grids with stored checkpoints

`opal_grid(directory = , resume = TRUE)` fits its scenarios again after the
update when `x` is made again, because its checkpoints record the version of
the model code. The results are the same. If `x` is read from a file that 0.2.3
saved, the checkpoints are used as before.

## New functions

- `methot_taylor_ramp()` and `opal_bias_adjust()` give the Methot and Taylor
  (2011) recruitment bias adjustment of a fit with penalised (fixed-effect)
  deviations (#359). With an adjustment of 1, such a fit tends to overstate
  unfished biomass. `methot_taylor_ramp()` computes the adjustment and SS3's
  five-parameter ramp from a fit; `opal_bias_adjust()` refits with it, once by
  default, and says how far the adjustment is from settled (`max_refits` asks
  for more). One refit left `B0` within 0.06% of the settled value on three
  models. Both need a converged fit (`newton_steps` helps), and refuse fits the
  formula does not apply to: random effects, a recruitment lambda other than 1,
  a prior on the deviations, or a deviation shared by several steps or initial
  ages. A penalised fit underestimates `sigma_R` when it is estimated, so fix
  it where you can.

## New warnings and messages

They change no value. Those about a model are given once per call, also by
`opal_multistart()`, `opal_profile()` and `opal_grid()`.

- `opal_fit()`, `opal_multistart()` and `opal_mcmc()` warn when deviations that
  are integrated out (random effects) or sampled have a bias adjustment below
  1, as with the ramp of the bundled opakapaka and `io_yft_data` examples
  (#359). They need 1, or 1/m for a deviation that m steps or ages share.
- `opal_check()` says when initial deviations are estimated but the data have
  no `init_bias_adj_a` (#358). The model then uses 0, although an absent
  `bias_adj_y` means 1: about right for a penalised fit, not for random-effect
  or MCMC fits.
- `opal_fit()` and `opal_multistart()` warn about length and weight composition
  samples in steps where their fleet has no catch (#368). The model compares
  such a sample with a flat composition.
- A stored object with `-Inf` observed catch (only possible in one made before
  0.2.3) still builds, fits and samples, now with a warning of class
  `opal_data_catch_invalid` (#338). The model treats its whole fleet as having
  no catch.
- If length vectors (`len_lower`, `len_upper`, `len_mid`) are missing from the
  data list but are variables in your workspace, the model reads them there, as
  before. The functions that build a model now warn about it. With your own
  optimiser, `opal_attach_fit()` gives the warning (#357).
- `opal_fit_object()`, `opal_fit_report()` and the other functions for fits of
  `opal_fit(data, obj, opt)` warn once when the map fixes some random
  deviations and the model rebuilt from the stored data does not agree with
  your RTMB object. They then use your object, as before; its `simulate()` also
  draws the deviations that the map fixes (#356).

- `prep_lf_data()` and `prep_wf_data()` with the Dirichlet-multinomial say for
  which fisheries rounding to whole counts noticeably changes the composition
  samples (at least a quarter of the fishery's samples lose more than 5% of
  their fish in emptied bins, or samples are left out), and how to avoid it
  (#369). This replaces the message "Dirichlet-multinomial integerization
  skipped ... observations", which 0.2.3 also printed for the multinomial and
  the Dirichlet, although these do not round and skip nothing (#347). Give
  `lf_switch` or `wf_switch` in the call: there is no message when you change
  it in the data list afterwards. The prepared data do not change: 0.2.4 keeps
  the rounding so that results stay the same. opal's new engine, now in
  development, is planned to fit unrounded counts by default (#300).

- `prep_lf_data()` and `prep_wf_data()` warn when `lf_tails` / `wf_tails` is
  `"truncate"` and a fitted fishery has fish outside its size range
  (`lf_minbin` / `lf_maxbin`, `wf_minbin` / `wf_maxbin`) (#380). The data add
  these fish to the end bins and the prediction does not, which can bias the
  fit strongly. The warning names the fisheries, their share of fish outside
  and the ways out: `"accumulate"`, the default, or leaving these fish out of
  the data. `?prep_lf_data` says when to use which. The prepared data do not
  change. #380 stays open for opal's new engine, now in development, where
  `"truncate"` is planned to drop these fish from the data too (#300).

### Scripts that stop at warnings

With `options(warn = 2)`, or inside `tryCatch(warning = )`, a call that
finished with 0.2.3 stops where it gives one of the new warnings, for example
`opal_mcmc()` of a penalised fit that has a bias adjustment ramp. Each new
warning has a class of its own:

| Class | Warning about |
| --- | --- |
| `opal_bias_adjust_below_one` | an adjustment below 1 with random or sampled deviations |
| `opal_composition_no_catch` | composition samples in steps without catch |
| `opal_data_catch_invalid` | NA, NaN or infinite observed catch |
| `opal_data_length_grid_workspace` | length vectors read from the workspace |
| `opal_fit_object_not_rebuilt` | a model that cannot be rebuilt from its data |
| `opal_setup_truncate_tails` | fish outside the size range with `"truncate"` |

To accept one of them and keep the others, name its class:

```r
fit <- suppressWarnings(opal_mcmc(fit), classes = "opal_bias_adjust_below_one")
```

The note of `opal_check()` is a message of class `opal_init_bias_adj_default`
(`suppressMessages(..., classes = )`).

The rounding message of `prep_lf_data()` and `prep_wf_data()` is a message of
class `opal_setup_dm_integerization`.

## Bug fixes

- `simulate()` works for models with random recruitment or initial deviations
  (#356); it stopped with an error. The simulated observations follow the
  simulated deviations, and random deviations that the map fixes keep their
  values. `?opal_build` describes what is simulated, and its limits.
- Data lists without the length grid (`len_lower`, `len_upper`, `len_mid`),
  such as `wcpo_bet_data`, can be built (#357): `opal_obj()` and
  `opal_update(data = )` fill the grid from `len_bin_start`, `len_bin_width`
  and `n_len`. A list that does not define the grid gives an error that names
  what is missing when the model is built. The help of the bundled data says
  how to build each model.
- `opal_osa()`: `include` in the residual table is `TRUE` only where there is a
  residual (#349). It was also `TRUE` for, among others, the last bin of each
  composition, which has none. The residuals are the same. Stored results keep
  the old column until `opal_osa()` is run again.
- Messages about NA, NaN or infinite observed catch say what each value does
  and how to correct a stored object or a legacy fit (#338).
  `max_relative_catch_error` compares every negative catch cell with 0.
- The advice for stored objects with unsupported `makeadfun_args` gives code
  that also works when two abbreviations name one argument, and
  `opal_from_fit()` and `opal_save()` give it for legacy fits (#338).

## Documentation

- `?opal_build`: `simulate()` cuts multinomial sample sizes to whole numbers.
