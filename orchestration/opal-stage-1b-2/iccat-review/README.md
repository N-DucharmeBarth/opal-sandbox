# The two ICCAT case studies and opal's plan

2026-12-26. **Decided by the user the same day: selectivity by length goes into stage 1b as its own pull request (section 3). The addition to the cap (section 4) is held back: see `../prs/417-length-within-age/notes.md`.** Studies read: `satl-alb` and `atl-bet` on
`claude/iccat-case-studies-orchestrator`. Compared with DESIGN and ENGINE-SPEC, and with the code of the
new engine (`300-likelihoods` 3db7469e).

## 1. Summary

* **Selectivity by length is a real gap that no open work covers.** DESIGN decided the right behaviour (§5.5, §5.6,
  §9) but §8.2 puts it "with stage 5". ENGINE-SPEC has no rule and there is no issue, and the new engine repeats
  0.2.0's simplification. Proposal: an issue and pull request of its own in stage 1b.
* **The harvest limit is covered** by #351, which the new engine has. One addition: with the length curve kept, the
  cap must also read the largest share taken of a *length*.
* The other gaps have a place in the plan (section 5).

## 2. Selectivity by length

A longline that selects long fish takes the longer fish of each age. opal averages the curve over the lengths of an
age. That is right for how many fish of the age are caught. But it then gives those fish the lengths and
weight of *all* fish of that age. SS3 gives them the lengths of the selected fish. Three predictions change:

| | opal now | curve kept |
|---|---|---|
| length and weight compositions | key x (N x mean selectivity) | (key x N) x curve |
| catch in weight, so the harvest rate | N x mean selectivity x mean weight | N x sum over lengths of (key x curve x weight) |
| index in weight | the same | the same |

Numbers caught at age, population dynamics and selectivity by age do not change. As in SS3, the fish that survive
keep the length distribution of their age; neither treatment follows that.

### Checked here

A prototype in a scratch copy of the new engine (`prototype.patch`, about 50 lines, not on any branch). At SS3's albacore
estimates it gives SSB 2024 = 29,061 t (SS3 29,060; largest difference in any year 0.6%). With the averaged curve
the catch cannot be taken there.

One-start fits on the new engine, all else equal (objective: lower fits better):

| Model | Objective, averaged | Objective, kept | Change | Last year's spawning output, averaged -> kept | SS3 |
|---|---:|---:|---:|---:|---|
| South Atlantic albacore | 1,790.8 | 1,645.3 | -145.5 | 53.5 -> 29.2 kt (-45%) | 29.1 kt |
| Opakapaka (bundled) | 1,832.4 | 1,735.0 | -97.4 | +7% | |
| Atlantic bigeye | 25,981.1 | 26,001.4 | +20.3 | 397 -> 513 kt (+29%) | 511 kt |
| WCPO bigeye (bundled `opal_baseline`) | 4,087.1 | 4,103.6 | +16.5 | +49% | |

* The ICCAT rows are SSB 2024 and SSB 2023; they equal the studies' own fits on 0.2.9001 with the curve averaged and kept.
* **The fit does not settle it:** two models fit better and two worse. The case rests on what the curve means. An
  averaged curve by length is a mixture that describes no fishery; a user who wants it can use selectivity by age.
* The studies found that Atlantic bigeye, averaged, fits with curves narrower than a length bin. The south Pacific albacore study
  saw knife-edge widths for the same reason: compositions about as narrow as the lengths within one age.
* Limits: the bundled models ran under the legacy preset. `opal_baseline` came back to the same optimum from three
  other starts, albacore from two of three (the third stopped 0.3 higher), Atlantic bigeye from none (all three
  stopped higher; the study's own fit with the curve kept came back from most of its five random starts). `io_yft` and `wcpo_bet` were evaluated, not fitted.

**Cost:** gradient 2-10% slower (six models, timed once, with other runs beside them). Memory not measured.

## 3. Proposed plan for it

| Step | What | When |
|---|---|---|
| 1 | Issue (`../issue-draft-02-length-within-age.md`); rules in ENGINE-SPEC for the three predictions; DESIGN §8.2 moves the item from stage 5 to 1b | once agreed |
| 2 | Pull request on the engine: curves at length and weight at age by fleet; walk, removal and composition terms | after #300 is merged, beside #301 |
| 3 | Largest rate by length in the cap and its penalty (section 4) | same pull request |
| 4 | Residuals, simulation, `get_*()`, MSY and projections use the weight of the fleet's own catch | with #312, #302 and #310, which are not written yet |
| 5 | Refit the bundled models, compare with the four numbers above; NEWS and a help section | before the default engine changes |

* **Default preset only.** The legacy preset keeps the average (invariant 4: old fits reproduce).
* **Tests:** plain-form reference by hand; equal to the average when all fish of an age have one length; selectivity by age
  unchanged; SS3's albacore step 06 and bigeye step 08 within stated tolerances; simulate and refit.
* Selectivity by length *and* age together stays in stage 5, on the same grid.
* **Alternative: leave it in stage 5.** Saves work now. But results of every model with selectivity by length then
  change twice, once with the new engine and again at stage 5, and MSY and projections are written twice.

## 4. Harvest limit

| | opal 0.2.9001 | SS3 | New engine (#351, built) |
|---|---|---|---|
| Limit on | sum of the fleets' full rates | share taken of each age | share taken of each age |
| At | 1 (penalty, no cap) | 0.95 | just below 1 |
| Catch above it | taken anyway | left out | left out, reported, penalised |

* Albacore is where it matters: the fit sits at 0.2.9001's limit. SSB 2024 with SS3's limit instead is 16 kt lower with
  the averaged curve, 2 kt with the curve kept, 1 kt with selectivity by age. In Atlantic bigeye it is not active.
* Not a reason to copy 0.95: it is SS3's convention, and #351 decided on the largest rate and on reporting the rest.
* **Addition:** with the curve kept, a fleet can take a larger share of one length than of any age. In the kept
  albacore fit the largest is 0.92 of a length against 0.69 of an age. No fit above exceeds 1, but the cap by age alone would not
  stop it, and SS3 does not check it either. Proposal: under the default preset the cap reads the larger of the two.
* Albacore becomes an extra test of #351: it is the only study so far close to the limit in a converged fit.

## 5. Other gaps

| Gap in the studies | Home in the plan | Action |
|---|---|---|
| Catch spread through the year (bridge steps to a pulse) | Stage 6 pulses, stage 10 continuous | none |
| Observations at their own month | Stage 6; the new engine's records already hold a time | none |
| Initial equilibrium catch fitted | Stage 9 | none |
| Catchability solved analytically | Stage 8 | none |
| Selectivity that changes over time | Stage 5 | none |
| Cubic splines | #305, after April | none |
| One recruitment deviation a year in a quarterly model | #361, stage 1b | bigeye as a test |
| `opal_msy()` stops when the harvest penalty is not 0 | Not planned | decide in #312: with a cap, MSY can be computed and flagged |
| No standard errors when a parameter is at a bound; the studies wrote their own | Partly #397, #310: a clear stop | ask the user, later |
| Constant added to compositions | #352, built | none |
| Finer length grid for the population than for the data; tail compression | §8.2, after April | none. A curve narrower than a bin is the bigeye case, so test bin width in step 5 |

## Files

`prototype.patch` (against `300-likelihoods` 3db7469e), `mk.R` (configurations from the studies' scripts),
`cost.R` (table and timing), `chk.R` (shares by length, restarts). They ran in a scratch folder; the paths in them are
relative to it.
