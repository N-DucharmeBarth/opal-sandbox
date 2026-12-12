# makeadfun_args accepts intern = TRUE (and other MakeADFun options) that opal's fit path does not support

`opal_obj()` / `opal_build()` pass `makeadfun_args` through to
`RTMB::MakeADFun()` and reserve only `func`, `parameters`, `map`, `random`
and `silent` (`R/opal-object.R`, and the same list in `R/opal-fit.R`).
Options that change the objective's parameter layout or where the Laplace
approximation runs are accepted but not supported downstream:

* `intern = TRUE` moves the Laplace approximation into C++ (TMBad): the
  random effects leave `env$par` and `env$random` is `NULL`. A small model
  builds, but `opal_fit()` then fails much later with "Parameters must be
  numeric arrays without NA values" when `parList(opt$par)` has no values for
  the stripped random effects; on Opakapaka `opal_build()` runs out of memory
  in `MakeADGradObject`. The C++ inner solver also keeps its own warm start
  across evaluations, so #232's reset does not apply to it.
* `integrate`, `profile` and `ADreport` change the outer parameter vector or
  the objective in ways the fit, report and check code does not expect.

Found by an independent review of #260 (#232).

**Proposed fix:** reserve `intern`, `integrate`, `profile` and `ADreport`
(error: "`makeadfun_args` cannot set ...; opal does not support it"), or
document them as unsupported in `opal_obj()`; a test for each.
