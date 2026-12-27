# The six shortened tests of #300: do they notice the same errors?

27 December 2026, independent reviewer. Old: `c71174c9`. New: `fa28bba8` (`tmp-300-test-times`), normal run. `git diff` shows no difference in `R/`.

## Verdict

| Test | Old, new time here | Same errors noticed? | Advice |
|---|---|---|---|
| 1. random effects only a start | about 190 s, 40 s | **No**: errors in 2005 only (known kind of loss, small) | Keep, and add a check of all years without the integrals (+3 s) |
| 2. later sample, Dirichlet bins | 117 s, 16 s | Yes | Keep |
| 3. residuals standard normal | 45 s, 11 s | **No**: random points used again within a call | Back to long, or add one line |
| 4. deviations and index values | 26 s, under 1 s | **No**: errors in the first or last element, or in the sum of the elements | Back to long, or 5 copies instead of 200 |
| 5. mean total of a set | 11 s, 2 s | **No**, but only an unlikely error: the first simulation of each model | Back to long, or 400 models of 5 simulations |
| 6. all but empty bin stays blank | 11 s, 4 s | **No**: one error; an unchanged fast test notices it | Your ruling; by the letter of the condition, back to long |

`no-loss.patch` (tests only, on `fa28bba8`) has the changes proposed for 1, 3, 4 and 5. With them each of these tests noticed every error below that its old version noticed and that I ran on it. It is a proposal: not applied anywhere, and not run in the full suite.

## How

Each error was put into the function in memory, in both versions, and only the test concerned was run: `mutants.R`, errors in `mutant-list.R`. A test stops at its first failure. The full suite of the coordinator ran beside, so the times are only rough. "-": not run.

## 1. The random effects are only a start

The error: the 1e-4 rule reads the shapes at the start instead of the fitted random effects, in some years or bins. Rows with * were run with RTMB's integrals replaced by a constant, for both versions: only the *reasons* are then compared, which is where these errors show. The others were (also) run in full.

| Error | Old (5 years) | New (2002) | Proposed |
|---|---|---|---|
| none | passes* | passes | passes |
| start used in all years | noticed* | noticed | noticed* |
| start used in 2002 only | noticed* | noticed | noticed* |
| **2005 only** (last sample) | noticed | **passes** | noticed* |
| 2001 only (first sample) | passes | passes | passes* |
| 2003 only | passes | passes | noticed* |
| 2004 only | passes | passes | noticed* |
| 2001 and 2002 | noticed* | noticed* | noticed* |
| **all years but 2002** | noticed* | **passes*** | noticed* |
| deviation 1 from the start | noticed* | noticed* | noticed* |
| **deviation 4 from the start** | noticed* | **passes*** | noticed* |
| deviation 2 from the start | passes* | passes* | noticed* |
| deviation 5 from the start | passes* | passes* | passes* |
| halfway between start and fit | passes* | noticed* | noticed* |
| first bin of each sample only | noticed* | noticed* | noticed* |
| first bin asked for only | passes* | noticed* | noticed* |
| last bin asked for only | passes* | passes* | passes* |

**Size of the loss.** The old test saw an error of one year in two of the five years, 2002 and 2005, because only there a bin is near the limit. The new one sees 2002. So what goes is 2005, and errors that spare 2002. In return it notices two errors that the old one missed. Also gone, not tried: an error of the *residual values* (not the reasons) that depends on the start in another year than 2002.

**Proposal.** After `compare(2002)`, replace `.opal_predict_compositions()` by a constant and run `compare()` for 2002 to 2005, each year at its own limit. It takes 3 s and notices more than the five years did. 2001 cannot be tested so: its expected proportions do not depend on the deviations.

## 2. A later sample does not decide

| Error | Old | New |
|---|---|---|
| none | - (it passes in the rows below) | passes |
| shapes given all data | noticed | noticed |
| no 1e-4 rule | noticed | noticed |
| rule on the bins after instead of the bin | noticed | noticed |
| shapes at the start | passes | passes |
| all bins given what is before the last bin asked for | passes | passes |
| shapes of the bin asked for before | passes | passes |
| own bin given too; own sample given too; only own sample given; only earlier samples given; nothing given; limit 1e-5; limit 1e-3; rule without n | - | passes |

Both versions check the same single bin of the second sample.

## 3. Residuals of simulated data

| Error | Old (1 call) | New (10 calls) | Proposed |
|---|---|---|---|
| none | passes | passes | passes |
| point always in the middle | noticed | noticed | - |
| points too high | noticed | noticed | - |
| one point for a whole call | noticed | noticed | - |
| 2 points, recycled | noticed | noticed | - |
| **20 points, recycled** | noticed | **passes** | noticed |
| **100 points, recycled** | noticed | **passes** | noticed |
| 500 points, recycled | passes | passes | noticed |
| same point for both bins of a sample | noticed | noticed | - |
| points sorted | noticed | noticed | - |
| the same seed in every call | passes | passes | noticed |
| points of the first call used in the next | passes | passes | noticed |
| first 1000 points of a call 0.5 | passes | noticed | - |
| first 1000 points of a call 0.01 | passes | noticed | - |
| first 100 points of a call 0.5 | passes | passes | - |
| residuals of a call centred, mean 0.1 | noticed | noticed | - |
| upper end of the range wrong | noticed | noticed | - |
| theta 20% too small | passes | passes | - |

Ten calls draw the few points ten times, so their errors average out. **Proposal**, one line: `expect_lt(sum(duplicated(v)), 5)`. A point used twice for the same outcome gives an equal residual. This also notices three errors that the old version missed. The draws come from a fixed seed; a right code has fewer than one equal pair in 20,000 on average.

## 4. Deviations and index values

| Error | Old (1 copy) | New (200 copies) | 5 copies |
|---|---|---|---|
| none | passes | passes | passes |
| deviations: variance taken as SD | noticed | noticed | noticed |
| SD 10% too large; bias -sigma^2/2 for all; SD / sqrt(number of elements); random walk or AR(1) | noticed | noticed | - |
| **SD of the first element halved** | noticed | **passes** | noticed |
| **SD of the last element halved** | noticed | **passes** | noticed |
| **bias adjustment in the first element only** | noticed | **passes** | noticed |
| **bias adjustment in the last element only** | noticed | **passes** | noticed |
| **first element not drawn** | noticed | **passes** | noticed |
| **deviations made to sum to 0** | noticed | **passes** | noticed |
| one draw for all elements | passes | noticed | passes |
| two draws, recycled | passes | noticed | passes |
| scaled to the SD; second half the negative of the first | passes | passes | - |
| index: tau left out | noticed | noticed | noticed |
| tau added to the SD; bias; first SD for all; mean SD for all; SDs reversed; SD of the next element; mean prediction for all | noticed | noticed | - |
| **SD of the first element halved** | noticed | **passes** | noticed |
| **SD of the last element halved** | noticed | **passes** | noticed |
| **last element shifted by 0.1** | noticed | **passes** | noticed |
| **index errors made to sum to 0** | noticed | **passes** | noticed |
| one draw for all elements | passes | noticed | passes |

This is the clearest loss. The first and last elements are 1 in 200 of the values checked. "The same numbers with the same seed" holds for the right code only. **Proposal:** `m <- min(R, 5)`: 4 to 5 s.

## 5. The mean total of a set

| Error | Old (2000 models) | New (1 model) | 400 models x 5 |
|---|---|---|---|
| none | passes | passes | passes |
| always up; always down; fraction the wrong way round; Dirichlet-multinomial always down; one random number for ever; after a rounding up the next is down | noticed (all) | noticed (all) | noticed (all) |
| **first simulation of each model always down** | noticed | **passes** | noticed |
| size rounded once for each model | passes | noticed | passes |
| nearest | passes | passes | - |
| one number for all samples of a set; size of the sample before; remainder carried to the next | passes | passes | - |

The lost error needs a state kept with the model, which today's code does not have. Two more remarks, both older than the change:

* The comment above the test says "Nearest rounding gives 26". That is only 0.1 from 26.1 and within the bound of 0.196, so the test never notices it. The tests of a fractional n just before are the ones aimed at it; I did not run them against it.
* A size taken from the sample before leaves the total the same, so this test cannot see it. `s300_check_set()` compares each sample with its own size and looks the right test for it (not run).

## 6. A bin that is all but empty stays blank

| Error | Old | New |
|---|---|---|
| none | passes | passes |
| shapes at the start; given all data; only own sample given; nothing given; limit 1e-5; no rule | noticed (all) | noticed (all) |
| **all bins given what is before the last bin asked for** | noticed | **passes** |
| own bin given too; own sample given too; only earlier samples given; shapes of the bin before; limit 1e-3; rule on the bins after; rule without n | passes | passes |

The later sample is no longer asked for, so "the last bin asked for" is now in the target itself. The unchanged test "bins of the same sample count too, and the shapes are those of integration" (`test-engine-predict.R`, 1 s, always run) notices this error; test 7 does not. The suite as a whole therefore loses nothing here. The long version costs about 7 s.

## Other uses of the changed helpers

* `s300_draw_deviations()` and `s300_draw_index()` are also used by "weights, normal terms" and "weight 0", with R = 50 and 20, now in one call. Seven errors (lambda ignored, squared, ignored for the first or the last element, 0 taken as tiny, either warning missing): old and new agree on each, in both tests, and every error is noticed by one of the two.
* `s300_simulate_set()` without `times` does what it did.
* `predict_model()` without `years` does what it did. `s300_re_residuals()` is not changed.

## The diff and NEWS.md

The new entry is right for the new code: an error of class `opal_setup_dirichlet_zero` for a Dirichlet sample with an empty bin when `add_to_comp` is 0. Three small points, none of which has to be changed:

1. "its likelihood is infinite": with a proportion of 0 the density is infinite *or 0*, as the comment in `R/engine-records.R` says. "Is not finite", as in the error text, would be exact.
2. Samples with a weight (lambda) of 0 do not stop it, and until #301 neither does a model whose 0.2.0 data have no empty bin (`tails = "truncate"`).
3. `min_size` and `max_size` pool only with `tails = "accumulate"` (the default), and only help with empty bins at the ends.

## Not checked

The full suite, the extended run of the new version, and the time in CI. Test 7, not changed, was run only without an error and with the one of section 6.
