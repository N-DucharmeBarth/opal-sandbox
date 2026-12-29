Close the gaps in the checks of opal_setup() (#427)

## What this changes

Closes #427. `opal_setup()` now stops, with a classed error in the phase that
checks rows of that kind, for:

1. a fleet whose compositions are fitted with a Dirichlet or
   Dirichlet-multinomial but has no theta row (theta was held at 1 without a
   message); the error prints the `weights()` call that repairs it;
2. a `version` on a parameter without versions, or a fleet or index parameter
   without a target;
3. two `timing` rows with the same key;
4. `length_weight_a` or `length_weight_b` of 0 or below;
5. a fleet, index, pool or version name that is not valid text in the
   session's encoding.

Observed bins narrower than the model's now give one message,
`setup_bins_narrow`, on both engines, naming the fleets. The fuzz test covers
more tables and kinds of edit and checks the id of each targeted edit.

An import whose 0.2.0 source had no `log_lf_tau` or `log_wf_tau` is not
refused for its missing theta rows.

## Numerical impact

None for a sound configuration: `data`, `inputs` and `engine_inputs` of
`opal_setup()` are identical to `dev` for the bundled models and several
thousand edited configurations.

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally (run without tests and vignettes;
      the test suite was run separately, file by file)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (none changed)

## NEWS entry

- `opal_setup()` stops for configurations it used to accept or fail on with an
  unclear error: a Dirichlet or Dirichlet-multinomial fleet without its
  `length_comp_theta` or `weight_comp_theta` row, a `version` on a parameter
  without versions, a duplicated `timing` row, a length-weight value of 0 or
  below, and a name that is not valid text in the session's encoding. Observed
  bins narrower than the model's are reported as `setup_bins_narrow` by both
  engines (#427).

## What could go wrong

- A script that relied on theta = 1 by dropping the row now stops. Fix it with
  the printed call, or use the multinomial.
- An import whose source had no theta parameter still passes with theta = 1.
- A duplicated catch timing row now reports `setup_duplicate` instead of
  `setup_catch_shares`, for code that catches the class.
- Names that passed only because nothing sorted them are now refused.
- `setup_bins_narrow` appears for data that gave no warning before (imports
  with stored prepared compositions, and the new engine).
