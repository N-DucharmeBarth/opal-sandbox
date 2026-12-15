# #285 format reservations: worker notes

Branch `285-format-reservations` (fork), base upstream `dev` 11d5520.

## Early design questions (sent to the orchestrator; proceeding with the defaults)

### Q1. D5: converting between uncentred and centred q needs a model evaluation

0.2.0's index prediction (`get_cpue_like()`) is
`log pred_i = log(adjust_i) + omega * log(sum_n_i) - centre + log_cpue_q`,
with `centre = log(mean_i(exp(log(adjust_i) + omega * log(sum_n_i))))` over
the index's rows. So `log q_centred = log q_uncentred + centre`, and `centre`
depends on every parameter except q (numbers at age, selectivity, weight,
creep, omega). No constant factor exists: the conversion is defined only at
a parameter vector.

Default (proceeding): one internal helper, `.opal_catchability_centre(data,
parameters)` (R/opal-legacy.R), that tapes the 0.2.0 model once with every
element fixed, reads `number_ysa`, `sel_fya`, `weight_fya_mod` from its
report and returns the centre per 0.2.0 index. Used at three places:

* `opal_from_legacy()`: table `init` = `exp(log_cpue_q - centre)` at the
  source's parameters; the q bounds and the lognormal prior median shifted
  by the same centre (so init, bounds and prior stay in one unit).
* the adapter, when catchability values come from the tables (an edit, or
  no record): `log_cpue_q = log(init) + centre` at the adapter's own
  parameter list, bounds and prior shifted alike. With the record and an
  unchanged hash the record's values are used as today, so the identity
  round trips stay `identical()`; the recompute path is `all.equal()`.
* `init_from()`: an estimated `log_cpue_q` is uncentred at the fit's
  parameters.

On the 0.2.0 engine a fixed q therefore fixes the centred q at its start
conversion (documented; stage 1b removes centring). Defaults of
`opal_config()` stay `init` 1, bounds 0.001-10 (acceptance: defaults
unchanged); #246's data-driven uncentred start replaces them (whichever
lands second adapts; its formula is the one in #246's spec text).

Cost: one extra tape per `opal_from_legacy()` and per adapter call that
recomputes catchability (seconds for wcpo_bet; to be measured).

### Q2. Spec text

The issue says #243 adds the spec text. Default: this PR updates only the
spec tables and sentences describing what it changes (settings row
`config_format` and the §5.2 bump rule, `version_map.month`, `outputs`
columns, §5.9/§6.2 movement keying, §7.2 `matrix_at_age`, §5.12
catchability unit); stage ids and setup checks stay #243's.
