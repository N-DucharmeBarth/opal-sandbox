opal_tune_sigma_r(): find sigma_r for penalised fits between refits (#377)

## What this changes

A penalised fit that estimates `sigma_r` gives a value far too low, or its lower bound. `opal_tune_sigma_r(fit, method = c("update", "ss3"))` finds it between refits, each with `sigma_r` fixed, and returns an ordinary fit with `sigma_r` fixed at the answer and its bias adjustment.

* `"update"` (default) uses `sigma_r^2 = var(dev) + mean(SE^2)` (Methot and Taylor 2011; r4ss reports the same quantity).
* `"ss3"` finds the value at which the slope of Stock Synthesis' objective is zero, with the bias adjustment `b` computed again at every value; its penalty counts `log(sigma_r)` `sum(b)` times (Methot and Wetzel 2013). Stock Synthesis keeps `b` fixed during a run, so its own estimate can differ, and may not exist where the data say little. The help says so.

When there is no estimate (it collapses, runs to a limit, does not settle, is hardly informed by the data, a refit fails, or the bias adjustment beside the answer does not settle because a deviation is at its bound) the function stops with a classed error that says why. The condition holds the refits and the last fit, marked as no estimate. For both methods the function says and stores an approximate standard error of `log(sigma_r)`; above 0.5 there is no estimate. When `b` of a poorly informed deviation goes back and forth between refits, the next refits go only half of the way; what counts as settled stays the same. `opal_bias_adjust()` can go back and forth in the same way and is left as it is, because the effect is small (on bigeye 0.06% of B0 and at most 0.12% of spawning biomass); its help now says so. A new message says so when a penalised fit estimates `sigma_r` directly.

**Checked on the data sets of the study in #377** (20 opakapaka data sets per row, run with the present code):

| True `sigma_r`, composition data | `"update"`: answers of 20, bias % (SE) | `"ss3"`: answers of 20, bias % (SE) | Answers of the same 20 in the study |
| --- | --- | --- | --- |
| 0.3, all | 20, -3 (4) | 20, -4 (4) | 20 and 6 |
| 0.3, a tenth | 19, -1 (6) | 19, -1 (6) | 13 and 0 |
| 0.6, all | 20, -3 (2) | 20, -6 (2) | 19 and 20 |
| 0.6, a tenth | 20, -6 (3) | 20, -9 (3) | 20 and 1 |
| 0.9, all | 20, -3 (2) | 20, -8 (2) | 20 and 20 |
| 0.9, a tenth | 20, -4 (2) | 20, -11 (2) | 20 and 15 |

The one without an answer had 0.15, with a standard error above the limit of 0.5. Where the study had an answer too, the two differ by at most 1.5% (median 0.3%). On six yellowfin data sets with a true `sigma_r` of 0.6 both methods always gave an answer: 0 (2) and -3 (2). On the bundled WCPO bigeye model, where `b` goes back and forth, `"update"` gives 0.786 (19 refits) and `"ss3"` 0.784 (18), each with an approximate standard error of 0.10; there is no true value to compare with.

**Decided by the project lead (2026-12-30):**

1. When there is no reliable value, the function stops with an error and returns no fit. The last fit is in the error condition.
2. That includes an approximate standard error of `log(sigma_r)` above 0.5, a 95% interval that spans a factor of 7.
3. `"ss3"` returns its value without a warning where Stock Synthesis could have none. opal calculates the bias adjustment again at every `sigma_r`, Stock Synthesis keeps it fixed during a run; the help explains this, and the stored result says why the standard error is missing.
4. `"ss3"` counts deviations that the map fixes at a value other than 0, as Stock Synthesis does, unless their penalty has weight 0. `"update"` does not.
5. The search covers `sigma_r` from 0.05 to 3. It starts at the value of the fit, or at 0.6 when the fit estimated `sigma_r`.
6. There are two new messages: `opal_tune_sigma_r()` gives the answer with its approximate interval, and `opal_fit()` says that a `sigma_r` estimated together with penalised deviations is far too low.

The smaller, technical choices are marked *(proposed, #377)* in `dev/CONFIG-SPEC.md` §9.7 and `dev/ENGINE-SPEC.md` R35.

**What could go wrong:** the data came from the model that was fitted, so errors on real data are larger. The result treats `sigma_r` as known, so intervals of B0 and depletion are too narrow (the help gives the coverage). Of `"ss3"`'s 19 answers at 0.3 with a tenth of the data, 10 are values at which a Stock Synthesis run would not stay; the stored result says so. Two answers less than 5% apart count as one. A bound set by the user within about 0.01 of the largest deviation stops the function, with the advice to widen the bounds; opal's own bounds of ±5 do that only at a very large `sigma_r`. The approximate standard error is local: a value near 0 can fit about as well. A model with several optima has one `sigma_r` for each. The function takes 10 to 20 refits, so 10 to 17 minutes on a model of the size of Indian Ocean yellowfin and about 50 minutes on bigeye.

**Not in this pull request:** deviations shared by steps or ages are refused, as by `opal_bias_adjust()`, until #361. `init_from()` does not write the bias adjustment yet (#373), so the help shows the lines for it. These are two points of the text of #377 that this pull request does not meet: a shared deviation that counts once, and `init_from()`. Both move to #361 (the second with #373), so closing #377 loses nothing.

NEWS (development version):

```
- `opal_tune_sigma_r()` finds `sigma_r` for a model whose recruitment deviations
  are penalised fixed effects. Such a fit cannot estimate it: the value comes out
  far too low. The function refits with `sigma_r` fixed until the value agrees with
  the deviations and their standard errors (`method = "update"`, the relation of
  Methot and Taylor 2011, which r4ss also reports), or until the slope of the
  objective of Stock Synthesis is zero (`method = "ss3"`, Methot and Wetzel 2013).
  It returns a fit with `sigma_r` fixed, and an approximate standard error. It stops
  with the reason when the data do not determine `sigma_r` (#377).
- `opal_bias_adjust()` refuses unknown or invalid arguments for its refits before it
  starts them (#377).
- `opal_fit()` and `opal_multistart()` say so, once per call, when a model estimates
  `sigma_r` together with penalised recruitment deviations. The fit itself is
  unchanged (#377).
```

Closes #377.

## Numerical impact

- [x] No change to model output (fits that do not call the function have the same objective, gradient and results; `opal_fit()` gives one new message)
- [ ] Changes model output (described above)

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without tests: no error or warning; the whole suite with the extended tests separately, one process per file: 195 files, 2937 tests, 52,185 expectations, no failure, 13 skipped by their own conditions; after that run only the advice in an error changed, and the tune, bias adjustment, message and catalogue test files were run again, not the whole suite)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (one new function, one new message)
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2J1yS3PVJEJwHLVGMT
