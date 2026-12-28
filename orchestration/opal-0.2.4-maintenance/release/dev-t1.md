# dev at 7a2d6e0a: theta after the switch to the multinomial (T1)

**`opal_setup()` is right; only the text of the direct call has the gap.** Nothing was changed on dev.

The printed call, `weights(cfg, "<type>_composition", distribution = "multinomial")`, removes the theta rows of the fleets with that component, and the engine then fixes their theta. Run:

| Case | Estimated theta before | After the printed call | Fit check |
| --- | --- | --- | --- |
| default configuration, 2 fleets, lengths | 2 | 0 | not fitted |
| Opakapaka import, theta estimated in its map for the fleets with samples, lengths and weights | 2 + 2 | 0 + 0 | passed |
| Opakapaka import, first way out run first (theta estimated), then the multinomial | 2 | 0 | passed |

Two cases where theta stays estimated. Neither comes from following the message:
* The distribution is written into `cfg$likelihood` by hand instead of with `weights()`: theta stays estimated. The check then fails for weights (`log_wf_tau` "Bad") and passed for lengths.
* An import whose map also estimates theta for a fleet **without** samples: that theta stays estimated after the call, and the check fails. It had no information before the switch either.

**Direct calls** (`prep_lf_data()`, `prep_wf_data()`): the text ends with `lf_switch = "multinomial"` and does not say that `log_lf_tau` / `log_wf_tau` must then be fixed. On `main`, the same step with estimated tau fails the check for weights and passes with tau fixed.

**Smallest correction**, in `.opal_dm_rounding_message()` (`R/composition-schemes.R`), branch `direct`, with the matching strings in `test-setup-start-messages.R`:

```r
multinomial <- sprintf("%s_switch = \"multinomial\", with log_%s_tau fixed in the map (NA)", prefix, prefix)
```
