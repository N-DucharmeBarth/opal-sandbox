# The runtime cache (.opal_obj_cache) never evicts RTMB runtimes

`opal_build()` and `opal_rtmb()` store each object's RTMB runtime in
`.opal_obj_cache` (`R/opal-object.R`), keyed by the object's identity, and
nothing removes them. Each runtime holds its tapes; a random-effect runtime
also holds the sparse Hessian tape, which for the Opakapaka model with
`rdev_y` random is about 1.75 GB at its peak. In a long session (multistart,
profiles, phased fits, rendering several articles in one process) the cache
can therefore grow without bound.

Not the cause of #267 (measured peaks 1.7-4.2 GB of 16 GB on the CI
runners), but found while investigating it.

**To do:** measure resident memory growth over a long session (e.g. a
multistart and a profile on a random-effect model, or a pkgdown build);
if it grows materially, add eviction (e.g. keep only the most recent N
runtimes, or drop a runtime when its object is updated), plus
`opal_clear_cache()` or similar for users. Low priority.

Found by the pre-PR review of the #267 fix.
