# Test reconciliation, #369

Spec tests: tmp-dm-rounding-spec-tests 50e7fe74 (24 tests), run against c1edd5a0 rebased on dev 3c0a5322. 122 expectations passed, 5 failed in 3 tests.

| Test | Failure | Cause | Resolution |
| --- | --- | --- | --- |
| share after tail pooling | no message for the unpooled sample (2 expectations) | the test: the sample sums to 10,000, which `var_adjust` 100 makes a size of 100; the comment and the hand calculation use 10. At 100 nothing is lost | sample divided by 10 |
| same fish on wider bins | no message for the narrow bins (1) | same | same |
| data bins finer than the model grid | no message (2) | same | same |

With that, all 24 pass (131 expectations). No fault found in the code. The author's readings of the unclear points became item 7 of the brief; the code already followed them.

Later change (ruling of 2026-12-22, after the reconciliation): "a sample left out alone" no longer expects "narrow" or "combine"; it expects neither, and "left out of the fit".
