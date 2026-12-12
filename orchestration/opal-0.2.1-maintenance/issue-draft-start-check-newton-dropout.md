# Random-effect start check: inner Newton dropout at a zero-deviation start on some CPUs

Follow-up to #267 (PR #271).

## What we now know

With #271's diagnostics, the intermittent failure of the
`phased-estimation.qmd` `random` chunk (Opakapaka, `rdev_y` random,
deviations started at 0, `log_sigma_r` estimated) on PR #272's pkgdown job
reported its cause:

```
Initial objective or gradient is not finite: the start evaluation of the
random effects (rdev_y) failed, even when retried (Newton drop out: Too
many failed attempts).
```

So it is TMB's inner Newton giving up at the start, not memory. The #267
investigation found that the joint Hessian at the zero-deviation start is
indefinite (smallest eigenvalue about -43), the first Newton step is cut by
the line search (step about 0.018), and the solve then converges in about 9
iterations on the CPUs it was run on (three AMD EPYC types, 374 start
evaluations, no failure). Results were bit-identical within a CPU type, so
the failure most likely depends on the runner's CPU type. #271's retry
starts from the same configured random effects, so a deterministic dropout
fails again.

## Proposed

* Reproduce: identify the failing runner CPU type from the pkgdown job
  (log `lscpu` in a throwaway workflow) and run the start evaluation there,
  or emulate by perturbing the start or tightening TMB's line search.
* On a Newton dropout in the start check, retry once with more robust inner
  settings (e.g. `inner.control` with a larger `maxit`, a smaller step or
  `smartsearch`), instead of the identical start, and report both attempts.
* Consider a better default start for Laplace fits (the fixed-effect
  estimates with the random effects at 0), as the error message advises.
  The `phased-estimation` article now does this (PR for #220/#225/#227).

Found while reviewing PR #272.
