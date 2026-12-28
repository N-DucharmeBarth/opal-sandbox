# #299: the specification tests on the built engine

Engine: fork branch `299-engine-core`, head `e619e168`. Tests: branch `tmp-299-reconcile`,
head `d4d3b6cb` (from `e619e168`; only the three test files are added). Run with
`testthat::test_local(filter = "spec-299")`, `NOT_CRAN=true`, one thread. The extended suite
and `R CMD check` were not run (loaded machine), so these files have only run from source.

**Result.** As written before the engine (names adapted to `options$spawning_classes`): 69 of
72 pass. The three failures are faults of the tests or a later issue, **none of the engine**.
Now: 74 of 74 pass (481 expectations): the 72, less the tape test, plus three checks written
for mutation survivors.

No expected value of the 72 was changed. No hand-worked test was dropped, so there are no
pairs with worker tests to name.

## The failing tests

| Test | Rule | Cause | Verdict |
|---|---|---|---|
| youngest class, (e): an error when only the youngest class spawns | decision of 2026-12-24; design | The check is in `.opal_engine_youngest_spawning()`, called by the tests' tape builder; `opal_setup()` calls it from #301 on. | Later issue, as the design says. The test now builds a tape: a change of call. |
| dt = 1/4 with quarters as steps equals 0.2.0 | R50 | The legacy preset writes a constant initial F of 1e-8. My 0.2.0 calls (`get_initial_numbers()`) had none. With the same F on both sides 0.2.0 and the engine agree exactly. | Fault of the test. The engine's `initial_removals` are emptied, so both sides are the model without initial F; an assertion records the 1e-8. |
| R28: the cap adds at most about 5% to the tape | R28 | The ratio was of tapes without likelihoods (1.086 on `io_yft`, 1.17 on `opal_baseline`), but R28 is about the model's tape. | Fault of the test. Left out of the PR (not hand-worked); it is on `tmp-299-spec-tests`. |

R28, checked apart from the worker's figures: the added operations (engine with the cap
against my removal without it) over the tape of the bundled 0.2.0 model are 46,310 / 911,044
= 5.1% on `io_yft` and 144,945 / 3,536,562 = 4.1% on `opal_baseline`. Against the engine with
only the factor set to 1 (penalty kept), `opal_baseline` gives 2.4%. These agree with the
worker's 4.9% and 2.3% on their setup-built models; `io_yft` sits at the limit of "about 5%".

Open for #301 (not faults): until `opal_setup()` calls the youngest-class function, neither
the error nor the message `setup_spawning_youngest` reaches a user.

## Breaking the code on purpose

52 errors, put into the engine one at a time, mine and not the worker's list (of which the
notes name two; the others I have not seen). Run against the spec tests and the worker's
`test-engine-walk.R`, `-removal.R` and `-curves.R`; comparisons with 0.2.0 or with
`get_growth()` do not count. Numbers are failing hand-worked tests.

**Six were noticed by no hand-worked test**: SD at age (k1), sex ratio (k5), the ages given
to a selectivity form (k6), the age class of an initial deviation (i2), and the bin midpoints
of length selectivity (k9) and length-weight (k12). Each has a check now, and each check
fails on its error. All 52 are noticed.

| Id | Output or operator | Error put in | Spec tests | Worker tests |
|---|---|---|---|---|
| s1 | survival | survival over 0..fraction_end, not over the interval | 5 | 2 |
| s2 | survival | unfished numbers skip an interval that a removal owns | 2 | 1 |
| r1 | removal | catch at age from the numbers after the removal | 9 | 5 |
| r2 | removal | every fleet takes the unit of the first | 5 | 4 |
| c1 | cap factor | limit 1 - eps | 9 | 3 |
| c2 | cap factor | numbers lose the uncapped rates | 7 | 2 |
| c3 | cap factor | cap reads the first fleet only | 2 | 2 |
| p1 | penalty | penalty of the last removal only | 0 | 1 |
| p2 | penalty | initial penalty left out of the total | 2 | 1 |
| p3 | penalty | penalty reads cap_eps | 1 | 0 |
| a1 | ageing | plus group does not receive the class below | 21 | 8 |
| a2 | ageing | first class not emptied | 15 | 8 |
| t1 | settlement | settlement replaces the first class | 6 | 2 |
| t2 | settlement split | each partition of a set gets the whole share | 0 | 2 |
| t3 | settlement split | initial entry sums the settlement rows of all steps | 10 | 4 |
| t4 | settlement | recruits read the record of the event, not of the row | 9 | 3 |
| t5 | settlement | unfished recruits without deviations | 3 | 1 |
| t6 | settlement | bias term with sigma_r, not its square | 2 | 1 |
| o1 | spawning output | unfished spawning output from fished numbers | 6 | 4 |
| o2 | spawning output | youngest-class option reversed | 5 | 2 |
| i1 | initial, no F | unfished numbers without initial-age deviations | 2 | 1 |
| i2 | initial, no F | initial deviation placed by its column, not its age | none at first; check added, fails | 0 |
| i3 | initial, no F | initial recruitment of the unfished stock | 7 | 1 |
| i4 | initial F | F not shared between pulses | 2 | 1 |
| i5 | initial F | only the last initial fleet acts | 3 | 0 |
| i6 | initial F | a constant initial F is read from the parameters | 0 | 1 |
| i7 | initial F | no penalty on the survival floor | 2 | 0 |
| i8 | initial F | numbers without the equilibrium recruitment | 7 | 1 |
| k1 | curve: growth/SD | SD at age 1% too large | none at first; check added, fails | 0 |
| k2 | curve: key/at age | vector at length taken bin by bin as at age | 0 | 1 |
| k3 | curve: weight | length-weight overrides a given weight at age | 51 | 2 |
| k4 | curve: M | M averaged over ages | 33 | 2 |
| k5 | curve: spawning potential | sex ratio left out | none at first; check added, fails | 0 |
| k6 | curve: selectivity | age selectivity at class numbers, not ages | none at first; check added, fails | 0 |
| k7 | curve: by biology | curve stored for one biology row only | 0 | 2 |
| m1 | accumulator | catch composition in weight | 2 | 4 |
| m2 | accumulator | accumulator of another row | 0 | 2 |
| m3 | snapshot | snapshot of the unfished numbers | 1 | 0 |
| x1 | index | index always in numbers | 2 | 1 |
| x2 | index | index without the 1e-6 | 3 | 0 |
| x3 | index | index from unfished numbers | 3 | 1 |
| n1 | catch not taken | not taken as catch minus the taken (equal but for the 1e-6) | 5 | 1 |
| n2 | catch not taken | threshold absolute, not a share of the catch | 1 | 1 |
| n3 | catch not taken | step of the event before | 1 | 1 |
| h1 | history | numbers of step 1 not kept | 22 | 9 |
| h2 | history | harvest rate before the cap | 2 | 1 |
| h3 | history | recruits kept without deviations | 3 | 0 |
| k8 | curve: growth | von Bertalanffy k slightly off | 1 | 2 |
| k9 | curve: selectivity | length selectivity at lower edges | none at first; check added, fails | 0 |
| k10 | curve: spawning potential | fecundity left out | 37 | 2 |
| k11 | curve: stock-recruit | Beverton-Holt beta | 35 | 9 |
| k12 | curve: weight | length-weight at lower edges | none at first; check added, fails | 0 |

Thin cover (one hand-worked test only): p1, p3, i6, k2, m3 and the six above.

## A behaviour worth knowing (not a fault)

Under growth variability `"cv"` the CV goes on changing outside the reference lengths (0.2.0's
rule, unlike `"sd"`, which is held); my first version of the SD check assumed otherwise.
