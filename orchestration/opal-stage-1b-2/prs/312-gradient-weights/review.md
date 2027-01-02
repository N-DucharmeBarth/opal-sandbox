# Review: the gradient that decides, and data weights with random effects (#312)

Head 25e26dbf, base 250cbafb, 2027-01-02. One look, as asked.

**Right. Nothing to fix; two remarks.**

## Small

1. **Shares when the objective is negative** (not new). In a small model with random deviations the joint objective is -1.85 and the table prints 219% for the index and -119% for recruitment: the signs are turned over, since a lower (better) term gets a larger share. Without random effects the same happens (214% and -114%). `opal_data_weights()` could say in one line that shares mean little when terms have different signs, or the sum is negative. For another change.
2. `opal_compare(what = c("fit", "diagnostics"))` now shows the same count twice, `at_bounds` and `n_kkt_masked`, and nearly the same gradient twice (`max_gradient` from the check, `max_gradient_kkt` from the optimisation). Harmless.

## Checked and right

- **Gradient.** A fit with B0 held at its lower bound, with random deviations: `max_gradient` 6e-11 with `at_bounds` 1, raw gradient 0.107 as `max_gradient_opt`; the same without a check (3.6e-13, 1). `opal_multistart()` prints both columns; `at_bounds` as a name in `summarise` is refused with a clear message.
- **Weights.** opakapaka with random recruitment deviations (at the start, not optimised): the terms sum to the tape's joint objective, 67,364.51; the recruitment term equals the normal density by hand, 38.263; the marginal, 67,414.99, is given too. In a small fitted model both engines agree, and the terms are those of `opal_compare(what = "objective")`.
- The table is the same after `opal_save()` and `opal_read()`. Where the deviations are declared random but all fixed, the ordinary printout appears, without a joint objective.
- Help, CONFIG-SPEC and NEWS entry say what the code does.
- Tests `gradient-and-weights`, `opal-compare` and `names-v7`: 364 checks, no failure.

## Mistakes on purpose

4, each in a copy, all noticed: raw gradient from the check; raw gradient for unchecked fits; terms at deviations of 0 instead of the fitted ones; joint objective given as the marginal.

## Not checked

The whole suite and the package check were not repeated. No fit with random effects at the scale of io_yft.
