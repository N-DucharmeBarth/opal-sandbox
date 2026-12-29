# 301-fits (part B2): notes

## Plan (written before the code)

Branch `301-fits` in `/home/user/opal-301f`, base 2ea131f4. In this order, one commit each:

1. **One numeric pass.** `.opal_numeric_pass(parameters, inputs)`: the walk with history, the terms, the curve of
   maturity (the walk does not need it, a check does), the largest rate at age before the cap. `opal_report()` on v7
   is made of it.
2. **Checks.** The rules of `.opal_diagnose_report()` read a list of quantities; each engine makes that list. So the
   rules, names and tolerances stay in one place. `opal_check()`, `opal_diagnose()`, the diagnosis of a start.
3. **Attaching.** The checks of `opt`, layout, objective, map and bounds leave the old `opal_fit(data=, obj=, opt=)`
   as two functions that both paths call.
4. **Compression** of the Hessian of the random effects, in the builder of the tape (`.opal_make_tape_v7()`), so that
   no path can evaluate first; `TMB` into Imports.
5. **Messages** that read 0.2.0's data and would vanish in silence on v7: bias adjustment below 1, no initial bias
   adjustment, weights of 0, at bounds; new `fit_catch_not_taken`.
6. Gate rows, help, ENGINE-SPEC (R8, R9, row #281), CONFIG-SPEC, NEWS text.
7. Spec tests, own tests, mistakes on purpose, comparison of the engines, case studies.

Trouble expected: (a) texts of 0.2.0 have to stay to the byte while the code under them moves; (b) wcpo_bet does not
converge on either engine, so it can only be compared at the same points; (c) two minima of the Laplace fit of
Opakapaka; (d) row counts that can be 0 (no catch, no weight, no maturity) where the old checks fail on empty values.
