# PR 290 (#270) Copilot review 6346385364 on 7ef9b03: 3 inline comments (paraphrased)

CI on 7ef9b03: all jobs succeeded (instructions skipped).

| # | id | file:line | point |
|---|---|---|---|
| C1 | 4925743886 | R/opal-io.R:52 | A legacy fit converted without MCMC has its runtime rebuilt and verified, but its identity is not recorded as checked; after eviction (or at cache size 0) opal_build() rebuilds and verifies it again only to warm the cache. Record the checked identity with this insertion, as opal_attach_fit() does. |
| C2 | 4925743941 | R/opal-io.R:180 | At cache size 0, reading a built, unchecked object rebuilds and verifies in opal_build(x), cannot cache, then the unconditional opal_rtmb() call rebuilds and verifies again (Hessian tape and inner solve for RE fits). Build unresolved objects, but call opal_rtmb() directly for built ones. (Same as the fix check's nit 1.) |
| C3 | 4925743981 | R/opal-lifecycle.R:132 | Dropping the legacy entry after the constructor's .opal_cache_put() is too late: with four cached runtimes at limit 4, reattaching an already-cached fit evicts an unrelated LRU runtime, then the drop leaves three. Do not cache the temporary constructor result, or defer eviction. |
