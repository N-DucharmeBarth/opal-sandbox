# #301, last part: notes

Base `tmp-301-mcmc` ea1e15b6. Two pull requests: `tmp-301-benchmarks`, `tmp-301-import` (fork).

## Benchmarks: choices

* `<model>_walk_<operation>` is `<model>_<operation>` on the new engine, from the same inputs through
  `opal_from_legacy()`, reached as users do (`opal_rtmb(fresh = TRUE)`, `opal_report()`).
* 17 new cases, 43 in all. `opaka_random_walk_*`: 119 random recruitment deviations (comment on #306).
* `obj$fn(obj$par)` before the measured calls, as an optimiser asks for it: without a first value the random
  effects start from the beginning at every call, and a gradient takes about 0.8 s instead of 0.3 s.
* A BASE without the engine (its `opal_setup()` has no argument `engine`, read from the installed code) skips
  the cases.
* No `sdreport`, trajectory or full IO yellowfin fit on the new engine.

## Found

* **The compression of the Hessian (#411) makes gradients slower.** Opakapaka with random deviations, one machine,
  four processes, two at a time; both engines alike:

| | build, s | 20 gradients, s | 20 values, s | peak memory, MB |
|---|---|---|---|---|
| new, with (as opal sets it) | 3.5 | 10.0 | 3.9 | 608 |
| new, without | 12.7 | 5.9 | 3.3 | 2,051 |
| 0.2.0, with | 3.2 | 9.8 | 3.4 | 511 |
| 0.2.0, without (as today) | 12.2 | 5.9 | 3.2 | 1,887 |

  It is needed for memory (IO yellowfin stopped at 15 GB without it). For the user's decision on #411.
