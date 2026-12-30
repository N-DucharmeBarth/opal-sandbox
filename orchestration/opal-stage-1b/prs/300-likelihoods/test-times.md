# Test times of #300: what takes the time, and what could be shorter

27 December 2026, head d8becfe0 (PR 419), without the extended tests, one R process. Nothing is changed in opal: the shorter versions were tried in a scratch copy. **The user decides.**

| File | Here | In CI (adjusted) |
|---|---|---|
| `test-engine-predict.R` | 296 s | 275 s |
| `test-spec-300-likelihoods.R` | 266 s | 275 s |
| `test-engine-objective.R` | 217 s | 248 s |

## In short

Two tests take 277 of the 779 s. With five more, about 310 s (40%) can go without a lost check. The suite would then take about 19% more than before #300 instead of 29% (estimate), below the limit of 25% for the notice.

## Proposed: the same checks, less work

| Test | Now | Shorter | How |
|---|---|---|---|
| 1. objective: "the random effects given to the composition residuals are only a start" | 161 s | 30 to 40 s | Ask for the residuals of 2002, not of all five years, and set theta so that 2002 is at the limit |
| 2. predict: "a later sample does not decide which Dirichlet bins have a residual" | 116 s | about 15 s | Ask only for the sample that is checked. Now it also calculates, and throws away, residuals of the later sample, with 1,000,020 fish |
| 3. spec: "residuals of simulated data are standard normal in mean, SD and independence" | 45 s | 9 s | The 20,000 samples in 10 calls. One call copies its table once per sample, so the time grows with the square |
| 4. spec: "simulation of deviations and index values" | 28 s (16 s in a second run) | 0.1 s | 100 simulations of 200 copies instead of 20,000 of one |
| 5. spec: "the mean total over a set of samples is the sum of the sizes" | 15 s | 3 s | Build the model once for the 2,000 simulations |
| 6. spec: "a bin that is all but empty stays blank, whatever comes later" | 14 s | 6 s | Ask for one fleet, the one checked |
| 7. spec: "a later sample neither blanks a Dirichlet bin nor changes it" | 10 s | about 2 s | The same |

"Shorter" of 1 and 2 is measured beside another R run (42 and 20 s) and scaled; that of 7 is estimated from one of its two calls (9.2 to 0.8 s). The others are measured.

**The same power.**
* 3, 4, 5: with the same seed the shorter version gives **identical** numbers, so every expectation sees the same input.
* 2: the checked residuals and reasons are identical in all five cases.
* 6, 7: the checked residual and reason are the same (7: only the call with the later sample was run).
* 1 and 2, with deliberate errors in `.opal_given_before()`, old and new version:

| Deliberate error | Test 1 old / new | Test 2 old / new |
|---|---|---|
| none | passes / passes | passes / passes |
| shapes at the start values | noticed / noticed | not / not |
| shapes at the random effects fitted to all data | not / not | noticed / noticed |

What test 1 loses: the start is then changed for one sample and not for five. The deliberate errors tried are these two only.

3 to 7 are in the separate author's file. If the user agrees, the author changes them, not the worker.

## Looked at and left

* "fractional n: 0.3 gives one fish in 3 of 10" (26 s): twelve cases of 20,000 draws. Other block sizes do not help. Fewer draws would be faster and notice less.
* "another start of the random effects, the same residuals" (14 s): compares every residual, so a choice would drop checks.
* The three index and count tests of `test-engine-predict.R` of about 20 s each (curved mean, small index error, strong random effect): the time is that of the integrals being tested. Not profiled further.
* Everything else is below 13 s per test (the exact Dirichlet residuals through the engine: 23 s, not profiled).

## Beside the tests

`.opal_residual_data()` takes time with the square of the number of samples: 0.7 s for 2,500, 1.3 s for 5,000, 4.8 s for 10,000, 21 s for 20,000. No assessment here has that many, so it is no fault, only something to know for #312.
