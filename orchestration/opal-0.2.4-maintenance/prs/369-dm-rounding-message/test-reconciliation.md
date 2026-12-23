# Test reconciliation, #369

Spec tests: tmp-dm-rounding-spec-tests 50e7fe74 (24 tests), run against c1edd5a0 rebased on dev 3c0a5322. 122 expectations passed, 5 failed in 3 tests.

| Test | Failure | Cause | Resolution |
| --- | --- | --- | --- |
| share after tail pooling | no message for the unpooled sample (2 expectations) | the test: the sample sums to 10,000, which `var_adjust` 100 makes a size of 100; the comment and the hand calculation use 10. At 100 nothing is lost | sample divided by 10 |
| same fish on wider bins | no message for the narrow bins (1) | same | same |
| data bins finer than the model grid | no message (2) | same | same |

With that, all 24 pass (131 expectations). No fault found in the code. The author's readings of the unclear points became item 7 of the brief; the code already followed them.

Later change (ruling of 2026-12-22, after the reconciliation): "a sample left out alone" no longer expects "narrow" or "combine"; it expects neither, and "left out of the fit".

## Rule for naming a fleet (decision of the user, 2026-12-23)

A fleet is named when at least a quarter of its samples that are not left out lose more than 5% of their fish (it was: the median sample loses more than 5%). Spec tests changed in `test-spec-369-dm-rounding.R`, reason for each: decision of the user, 2026-12-23.

| Test (old name) | Change |
| --- | --- |
| "the median share lost above 5% alone gives one message ..." | renamed "shares lost above 5% alone give ..."; comment; expectations unchanged |
| "a sample left out alone ..." | comment only ("no sample loses more than 5%") |
| "a median share of 4.9% is silent and 5.1% is not" | renamed "samples that lose 4.9% are silent and 5.1% are not"; expectations unchanged |
| "a median share of exactly 5% is silent (strictly above)" | renamed "samples that lose exactly 5% are silent (strictly above)"; expectations unchanged |
| "the median is used, not the mean" | replaced by "the samples above 5% are counted, not their loss": one of five above is silent; two of five are named (40% of samples, median loss 12%) although the median sample loses nothing. The old silent case (one of three) is now named |
| "samples left out are not in the median" | replaced by "samples left out are not counted in the share": expects 50% of samples and a loss of 12% where it expected a median of 6% |

My own tests (`test-setup-start-messages.R`), same reason: the matched list is now "name (n; share%, loss%)"; the silent fleet in the by-fleet test has one of five samples above 5% (one of three is now named); new tests for 19 of 40 (named), a quarter (named), just under (not), a sample at exactly 5% (does not count), left-out samples not counted, all left out, and the constant.
