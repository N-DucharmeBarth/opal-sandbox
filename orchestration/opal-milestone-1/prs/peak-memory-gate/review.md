# Independent review of 953f4c22 (2026-12-23): nothing blocking, 4 should-fix, nits

1. The gate on the total heap misses increases that RSS caught: 40 MiB held in `opal_setup()` gives `opaka_setup` +4.7% heap (passes), +19.3% RSS. The total includes about 225 MiB that R holds before the run. **Ruling:** gate the heap above that floor.
2. In the memory job bench's profiler is in the heap (`io_yft_setup` 647 against 428 MiB). 3. A baseline refresh would start a 10% gate across runners that nobody has measured, and a lost row is not noticed. **Ruling:** measure the heap only in the same-runner A/B; the memory job stays as on `dev`.
4. Two mutations pass the tests (`gc(reset = TRUE)` to `gc()`; the enforced line of the A/B script). **Ruling:** tests for both.

Nits taken: a warning for an RSS rise that is not gated; wording ("varies less"; sum of two maxima; which cases run on pull requests; memory outside the measured run; one method per table).

Clean: a 60 MiB increase fails, a shift of collection timing passes (4%), the waiver works, engine cases keep their RSS gate.

**Second round (a808aa74).** The heap above the floor also moves with collection timing (up to 12%; `io_yft_data` has two levels). **Ruling:** the check fails only when heap and RSS both exceed 10%. Every build with a held increase raised both; PR 383 raised RSS only.
