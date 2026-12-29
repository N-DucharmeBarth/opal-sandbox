# `opal_tune_sigma_r()` (#377): design note

Base opal `07db2d71`. Everything not decided in the issue is *(proposed)*. Updated on 2026-12-29 to
what was built; `notes.md` has the results.

## Call and result

```r
opal_tune_sigma_r(fit, method = c("update", "ss3"), start = NULL,
                  max_refits = 40L, tolerance = 1e-3, limits = c(0.05, 3), ...)
```

* `fit`: a penalised fit. Refused as by `opal_bias_adjust()`: random effects, a lambda or prior on the
  deviations, shared deviations, no estimated deviation. It need not have converged (one that estimates
  `sigma_r` often has not); every refit has to.
* `start`: first `sigma_r`. Default: the value of the fit when it is fixed there; 0.6 (opal's default)
  when the fit estimated it, because that estimate is the one that is too low.
* `...`: arguments of `opal_fit()` for the refits, as in `opal_bias_adjust()`.
* Result: an ordinary fitted `opal_obj`, `sigma_r` fixed at the answer (map `NA`, its bound dropped)
  and with its b. `x$fit$diagnostics$sigma_r_tuning` holds method, answer, path of all refits, n,
  sum of b and, for `"ss3"`, the SE of `log(sigma_r)`.

## One iteration for both methods

Every refit has `sigma_r` **fixed**; no refit minimises over it. After each, b is computed again and
the method says which `sigma_r` the refit implies:

* `"update"`: `s_new^2 = var(dev) + mean(SE^2)`;
* `"ss3"`: with g the slope of SS3's objective in `log(sigma_r)` at the refit (all else at its optimum,
  b held), an answer has g = 0. As `n s^2 (1 - g/n) = sum(dev^2) + sum(SE^2)` plus the other terms of g,
  the step `s_new^2 = s^2 (1 - g/n)` has the form of the update. g is opal's own slope with
  opal's penalty term taken out and `sum(b) log(s) + sum(dev^2) / (2 s^2)` put in.

This is the search over fixed values of point 1: nothing pulls a refit to 0. The next value is a secant
step on `log(s_new / s)` against `log(s)` (point 2), limited in size, or the plain step when the secant
points the wrong way. A step without a usable secant is at least 0.05, so that the next refit gives one.

## Stopping

* **Settled:** b changes by at most `tolerance`, and the *distance to the answer* in `log(sigma_r)` is
  at most `tolerance`. The distance is the change divided by the slope of the secant. The study
  used the change alone; near `sigma_r` = 0 that is small at every value, so it can pass for settled.
  Then the answer is tested: refits about 5% below
  and above it, each with b settled, have to point back to it. For `"ss3"` this is the check that the
  slope goes from negative to positive there. The search ends on the line through the two.
* **Collapsed / upper limit:** at the limit, with the b of a refit there, the refit still points outward.
* **Uninformed:** the two do not both point back, or the approximate standard error of `log(sigma_r)`, `1 / sqrt(-2 n slope)`,
  is above 1. Found with a small model whose search settled at 0.067 with almost no information.
* **Several:** an answer, with a warning, when a refit on the way pointed away from it. There is then
  probably a second one, which the function does not look for.
* **Not settled:** `max_refits` reached.
* **Failed:** a refit stopped, did not converge, or has no valid standard errors.

**A failure is an error** (`opal_tune_sigma_r_collapsed`,
`_upper_limit`, `_uninformed`, `_not_settled`, `_failed`; all also `_no_estimate`) that
says why and what to do (random effects; more data; a fixed value). The condition carries the path as
`$path` and the last fit as `$last_fit`, whose record has `sigma_r = NA` and says that it is no
estimate. No object is returned, so no script goes on with a value that is no estimate.

## The five points

1. **`"ss3"` more often:** as above. Compared with the study's table and its 12 profiles on its own data sets.
2. **Refits:** secant against plain steps on the same data sets: answers, number usable, number of refits.
   If the secant loses any answer that plain steps find, plain steps stay.
3. **Which count:** estimated recruitment and initial-age deviations together, those not at a bound. A
   fixed one keeps the rule for b of `opal_bias_adjust()`. Shared ones are refused until #361.
4. **Uncertainty:** help says that intervals treat `sigma_r` as known, with the study's coverage.
5. **Starting values:** each refit starts from the last optimum with the deviations shifted by
   `(b_new s_new^2 - b_old s_old^2) / 2`, so that recruitment stays the same, kept within bounds.

A prior on `sigma_r`: part of g for `"ss3"`; `"update"` cannot use it and says so in a message.

**Message** when a penalised fit estimates `sigma_r`: at the start of `opal_fit()` and
`opal_multistart()`, once per profile or grid, naming the function and random effects.

## Runs

The study's simulated Opakapaka data sets (same seeds), 20 of each of the six cases, both methods
through the package function; plain against secant steps; its yellowfin data sets, as many as time allows.

## Later

* **#361:** one entry per *estimated* deviation instead of per step (shared ones count once), b from the
  estimation mode; the refusal of shared ones goes with that of `opal_bias_adjust()`. The new density
  leaves fixed deviations out, which this function already does itself.
* **New engine:** only the slope in `log(sigma_r)` and the names of the two blocks touch the engine;
  they are in one helper each.
* **#373:** `init_from()` will also write b; today the help shows the lines for b and `estimate = FALSE`.
