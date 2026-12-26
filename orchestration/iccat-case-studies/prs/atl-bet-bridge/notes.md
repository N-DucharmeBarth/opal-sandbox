# Bigeye report, README and tests: notes (draft, 2026-12-26)

Written before the results of scripts 03 and 04 exist. All result numbers come from the caches.

## Sentences that depend on results (each has a CHECK comment)

Report (`atl-bet-ss3-to-opal.qmd`), 16:

1. Summary: do steps 01 to 08 change little or much, and which step most.
2. Summary: size and cause of O3's difference from SS3 step 08.
3. Summary: "What opal most needs" (now a guess from the bridge's structure: within-age selectivity, change over time, splines).
4. Bridge: sentences on the table and figure; crash penalty in steps 08 and 09, and its effect on the SE of SSB0.
5. Local solutions: range within steps against differences between steps.
6. Within-age section: what the selectivity and length figures show.
7. O0: whether the harvest limits play a part.
8. O1 against step 09: agreement, or another local solution.
9. O3 against step 08: cause (test it, see finding 1 of the albacore review) and whether the curves are plausible.
10. O4: whether it follows the lengths more, and the effect on biomass.
11. O1's parameters on bounds against those of step 09.
12. For which fits opal withholds standard errors.
13. Index figure.
14. Speed and memory: whole section (`atl-bet-benchmark.rds`).
15. Order of the list of what opal lacks.
16. Constant in the compositions: small enough or not (O0 length likelihoods).

README, 3: status line; running times of scripts 03 and 04; table of results with text.

Without a CHECK, but read them again: the last sentence of "Local solutions" on small differences between steps, and
"one more parameter and should not change the results" (analytic catchability).

Tests: the 5% limit for O1 against step 09 is taken from albacore. If it fails, find out why (local solution?) before changing it.

## Inconsistent or worth knowing

* Only steps 04 to 08 are started from neighbouring solutions (script 03, `same = multi[2:6]`), not 03 and 09. The text says so.
* The longline index is at 1 July from the rebuilt model on, so step 07 moves only the buoy index and the lengths.
* Step 09 changes more than age for length: no plateau, other bounds, right ends estimated for all double normals, the
  paper's priors dropped. Steps 03, 04, 06, 07 and 08 also hold several settings. The text names them and does not separate effects.
* Total NLL can be compared only between 04 and 05, and between 07 and 08.
* Splitting fleets 3 and 6 frees all their parameters; the assessment's blocks change three knots.
* Script 04, comment at `n_f`: fine; the comment "used by get_cfg and the vignette" is not true, the report has its own formula.
* The albacore bridge test does not skip when files are missing; it stops with an error. The bigeye one skips.
* Trial opal cache used for rendering: old fits, O3 and O4 copies of O1, and its O1 has a worse NLL than O0 (weight of 10
  missing). It says nothing about the results.
