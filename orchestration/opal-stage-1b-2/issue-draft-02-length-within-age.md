# Selectivity by length: keep the curve within an age for lengths and weight of the catch

**Problem.** With selectivity by length, opal averages the curve over the lengths of each age. That is right for the numbers caught at age. But the caught fish then get the lengths and the mean weight of *all* fish of that age, although the fleet took the selected ones. This affects length and weight compositions, catch in weight (and so the harvest rate) and indices in weight. Selectivity by age is not affected. The new engine (#299, #300) does the same.

**Effect.** With the curve kept, the last year's spawning output changes by -45% (south Atlantic albacore), +29% (Atlantic bigeye), +7% (Opakapaka) and +49% (the bundled WCPO bigeye model). Both ICCAT models come closer to Stock Synthesis: albacore 53 -> 29 kt (SS3 29), bigeye 397 -> 513 kt (SS3 511). The objective falls in two models (-145, -97) and rises in two (+20, +17), so the reason is what the curve means, not the fit.

**Design.** Decided in `dev/DESIGN.md` §5.5, §5.6 and §9 (predicted catch on the age-by-length grid); the rule is proposed as ENGINE-SPEC R58, with the pull request. Decided on 2026-12-26 for stage 1b, as a pull request of its own after #300.

- Compositions: `(key %*% N) * curve`, then rebinned.
- Weight at age of a fleet's catch: `sum over lengths of key * curve * weight at length`, for harvest rates and for indices in weight.
- The cap and its penalty (#351) stay on the largest share taken of an age. Whether they should also read the largest share of a length is open: that share can lie at lengths with almost no fish.
- Default preset. The legacy preset keeps the average.

**Tests.** A plain form worked by hand; equal to the average when all fish of an age have one length; selectivity by age unchanged; SS3's estimates for south Atlantic albacore and Atlantic bigeye; gradient time (measured: 0-4% longer as a rule).

**Not here.** Selectivity by length and age together (stage 5); a length distribution of survivors that remembers earlier catches.
