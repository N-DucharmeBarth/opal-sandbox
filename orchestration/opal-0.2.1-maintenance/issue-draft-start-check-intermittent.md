# opal_build() start check intermittently fails for a random-effect model ("Initial objective or gradient is not finite")

## Symptom

The `random` chunk of `vignettes/phased-estimation.qmd` (Opakapaka, `rdev_y`
random, starting deviations set to zero, `log_sigma_r` estimated) sometimes
stops in `opal_build()`:

```
Error: Initial objective or gradient is not finite.
  opal::opal_build(opal_obj(inputs$data, parameters, map, random = "rdev_y"))
  opal:::.opal_obj_make_runtime(x, silent)
```

The inputs are deterministic, yet the same chunk passed on the previous head
of the same PR and on the last five `dev` pkgdown runs; it failed on PR #264
(head d828422), which does not touch the fit path. Separately, on PR #260's
first head, the `ubuntu-22.04 (release)` runner failed the same check for
the Opakapaka model with `log_sigma_r` estimated and both recruitment
deviation blocks random (the #232 reproduction), while other runners and a
local machine passed.

## Why it matters

The start check in `.opal_obj_make_runtime()` evaluates the objective and
gradient at the start. With random effects, each is a Laplace evaluation
(an inner Newton optimisation over the random effects). A start near the
edge of the inner optimisation's stability gives a non-finite value on some
machines or runs, so a model can fail to build depending on the platform,
BLAS/OpenMP threading or run, and the pkgdown and R CMD check jobs fail
intermittently on unrelated PRs.

## To investigate

* Reproduce: run the chunk repeatedly (and the #232 reproduction's build),
  varying BLAS and OpenMP thread counts; record whether `fn` or `gr` is
  non-finite, and the inner Newton's behaviour (iterations, gradient,
  Hessian positive definiteness, "Newton dropout").
* Find the source of the run-to-run difference (threaded reductions,
  uninitialised state, tolerance edge).

## Possible fixes

* Make the start check's Laplace evaluation robust (e.g. inner Newton
  options such as a smaller step or more iterations at the start, or a
  retry from the configured random effects), and report an inner failure
  as such rather than "Initial objective or gradient is not finite".
* For the article, start the random-effect fit from the fixed-effect
  estimates (as the opal-documentation 'opakapaka vignette does), once the
  package behaviour is understood.

Found while reviewing PRs #260 and #264.
