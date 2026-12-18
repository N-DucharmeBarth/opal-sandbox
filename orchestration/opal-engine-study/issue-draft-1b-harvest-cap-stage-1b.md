Stage 1b engine design: a harvest-rate cap that caps (posfun()'s capped value is discarded today)

Design item for the stage 1b engine, with a cost target of at most 5% tape. Not a stage 1a change (user decision 2026-12-18). Belongs with the catch-equation choice (milestone 1 issue draft 04, Baranov scope). Found by the engine study for #340 Part A.

## The bug

`do_dynamics()` (`R/dynamics.R:281`) and `get_harvest_rate()` (`R/dynamics.R:397`) call `tmp <- posfun(1 - sum_F, eps)` and use only `tmp$penalty`. The capped value `tmp$new` is discarded. Harvest rates, the predicted catch and the survivors `(1 - hrate)` all use the uncapped rates. When the catch demands more than the stock, harvest rates pass 1, numbers at age go negative, and the objective is NaN instead of a large finite penalty.

## Reproductions (sandbox, opal dev 8ee5dd9; 361e3e9 identical)

| case | objective | largest harvest rate | negative numbers at age |
| --- | --- | --- | --- |
| bundled opakapaka, `log_B0` lowered by 1 | NaN | 3.97 | 360 |
| bundled opakapaka, `log_B0` lowered by 1.5 | NaN | 1.80 | 864 |
| bundled opakapaka, `log_B0` lowered by 3 | NaN | 19.9 | 1373 |
| io-yft at its Laplace optimum, recruitment deviations at 0 | NaN | 6.66 | 701 |

Effect on fitted models today: none. Across 25 bundled and case-study fits the largest harvest rate is 0.42, and no number at age is negative. In stage 1a the visible effect is the attach failure fixed by the attach-retry issue. The cap matters for:
* random-effect inner solves that start far from the modes;
* unbounded MCMC draws (the MCMC issue lists it as a dependency).

## A measured candidate fix (sandbox patch 0001, not proposed for 1a)

`cap_harvest_rate()`, called after `posfun()`. Per age, `h_a = colSums(h_rate_fa)`. The fishery rates are multiplied by `1 - excess / h_a`, where `excess` is a smooth (posfun-style) function of `1 - h_a`, plus a floor. Properties:
* exactly the identity in double precision where `1 - h_a` exceeds about 0.04, so slack fits are bit-identical (25 fits, difference exactly 0);
* the capped total is at most 1 - 6.9e-4 for any demand;
* no branch on parameters, and a finite gradient;
* the opakapaka and io-yft cases above become finite, with no negative numbers.

Measured cost:

| model | tape before | tape after | change |
| --- | --- | --- | --- |
| opakapaka | 74,009 | 110,311 | +49% |
| io-yft C2 | 911,044 | 1,165,222 | +28% |
| io-yft age-based (`io_yft_age_sf_fit`) | 899,982 | 1,154,144 | +28% (near the 1.2e6 gate in `test-atomic-matmul.R`) |
| WCPO bigeye (`opal_baseline`) | 3,536,562 | 3,875,067 | +9.6% |

Gradient time rose 5-25%. This was measured under load, so it is indicative only. The cost comes from about 8 vector operations per age and season, plus a multiply of the fishery-by-age array.

## Design choices for 1b

1. **What is capped.** Use the per-age total harvest rate, not `sum F`. Selectivities are not normalised to a maximum of 1. NPO blue shark O2 is the case: its `sum F` is 1.001 and its posfun penalty is 0.0075 at its optimum, but its largest per-age harvest rate is 0.12. A `sum F` cap would rescale a fit that is nowhere near the limit; the first sandbox version did, and moved that fit by 1.5e-4. The penalty itself could stay on `sum F`, or move to the same quantity as the cap.
2. **Residual stock.** Something must stay in the water. The candidate keeps at least 6.9e-4 (a floor), because posfun's own `new` underflows to 0 for `1 - h_a` below about -0.7. With a hard cap at 1, survivors would be zero and logs would fail.
3. **Bit-identity against cost.** The candidate pays for exact identity on slack fits. A cheaper cap, for example applied once to the total rather than per fishery, or only where the penalty is non-zero by construction, could meet the 5% target at the price of rounding-level changes to slack fits.
4. **Coupling with the catch equation.** With Baranov catch (milestone 1 issue draft 04), the cap is on F rather than on a harvest fraction, and survivors are `exp(-Z)`, which never goes negative. The cap might then reduce to a bound or a penalty on F. Decide the two together.

## Acceptance (for the 1b design)

* No harvest rate at or above 1 and no negative number at age for any parameter value. The objective and gradient are finite where catch exceeds the stock (the reproductions above).
* Tape cost at most 5% on io-yft and opakapaka, measured by the benchmark.
* The behaviour of slack fits is documented: bit-identical, or changed at rounding level.

Sources: sandbox branch `claude/opal-engine-study-engine-bugs`, `orchestration/opal-engine-study/b-engine-bugs/`:
* `results.md`;
* scripts `01-repro-posfun-opaka.R`, `03-repro-io-yft-attach.R`, `04-effect-stored-fits.R`, `05-compare-effect.R`, `06-timing.R`;
* outputs `01-repro-posfun-opaka-lib-*.csv`, `05-effect-comparison.csv`, `06-timing-lib-*.csv`;
* `patches/0001-*.patch`.
