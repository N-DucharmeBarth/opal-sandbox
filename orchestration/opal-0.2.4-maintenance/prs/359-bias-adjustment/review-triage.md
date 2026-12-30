# Triage of the pre-PR review (PR C, #359 #368), 2026-12-22

Review: `review.md`, at aba5b31d. Fixes go on `tmp-359-review-fixes`; the PR branch moves after the fix check.

| Finding | Ruling | Action |
| --- | --- | --- |
| S1 the defaults stop after one unsettled refit | accept | refits use `newton_steps = 5` unless `...` gives it, and keep the first fit's gradient tolerance unless `check_args` gives one; tests with no such arguments; the help and the PR text name the setting next to the numbers |
| S2 `opal_setup()` message for a ramp with maximum 1 | accept | message only when every estimated deviation of the block has b = 1; test; CONFIG-SPEC row |
| S3 recruitment lambda other than 1 (4-5 % of B0) | accept: refuse | classed error in both new functions when `lambdas$rec` (with estimated `rdev_y`) or `lambdas$init_rec` (with estimated `init_rdev_a`) is not 1, or `data$priors` has a prior on such a block. Both functions are new, so nothing that works today is refused. The error says why. |
| S3, the corrected formula | not in 0.2.x | b = (1 - L s)(1 + (1 - L) s), s = SE^2/sigma_R^2. I checked the derivation for one year on its own (prior variance sigma_R^2/L, true variance sigma_R^2). It is a new method that the issue does not ask for: the user decides later (leftover) |
| N1 a deviation at a bound can make the loop cycle | accept as documentation | a sentence in the help. Holding b at 0 would be wrong for a deviation that ends off its bound |
| N2 `max_refits = 1` hides an invalid refit | accept | message whenever `max_change` is NA |
| N3 shared map levels without a size | accept | a deviation shared by m steps has its prior counted m times, which is S3's case with L = m. Measure opakapaka with pairs against the corrected formula with L = 2, and state the size in the help and the PR text |
| N4 two untested lines | accept the first | test a weakly active deviation at a bound. `start` changes speed, not results: no test |
| N5 counts in pr-draft | accept | use the review's counts, with their commit |
| D1 initial ages against SS3's ramp | accept | one line in the PR text |
| D2 step labels for data lists | no action | |
