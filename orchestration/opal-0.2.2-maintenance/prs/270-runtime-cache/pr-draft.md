Bound the runtime cache; add opal_clear_cache() (#270)

## What this changes

Closes #270.

opal kept every RTMB runtime it built, in `.opal_obj_cache` (and legacy
`opal_fit` runtimes in `.opal_fit_runtime_cache`), and nothing removed them.
A random-effect runtime holds its tapes, about 0.5 GB for the Opakapaka
model with `rdev_y` random.

**Measured.** In one R process, the `phased-estimation` article's
random-effect model was built, fitted, fitted in two phases, profiled (3
values), multistarted (3 starts) and refitted 3 times. Resident memory grew
to 8.4 GB, with 25 cached runtimes; dropping the results freed nothing, and
clearing the caches brought it back to 0.7 GB.

**Change.**

* Both caches share one least-recently-used limit,
  `getOption("opal.runtime_cache_size", 4)`. `0` keeps none, `Inf` keeps
  all, and any other non-whole or negative value is an error, raised before
  any optimisation. The same session now peaks at 2.3 GB (3.6 GB with a
  limit of 8). Using an object whose runtime was dropped costs one rebuild,
  about the build time: a stored fit's runtime is rebuilt and checked
  against the fit. In this session that is about 30 s over ten minutes
  (+16 s in the multistart, which rebuilt the evicted fit's runtime, and
  +7 to +10 s in the profile and the refits).
* A start checked in this session is not checked again: a short record of
  checked identities (no tapes, never evicted) lets `opal_build()` skip the
  rebuild of a built object and lets an evicted random-effect runtime be
  rebuilt without a new start check. A first fit checks the start once and a
  refit none, at any limit (as #279 intended).
* A lowered limit applies at the next cache access.
* New exported `opal_clear_cache()` drops every cached runtime (and the
  record of checked starts) and runs `gc()`.

| Step | RSS before (MB) | after, limit 4 | after, limit 8 |
| --- | --- | --- | --- |
| RE fit | 1532 | 1541 | 1534 |
| RE profile x3 | 5479 | 2283 | 3388 |
| RE multistart x3 | 6985 | 2074 | 2666 |
| RE refits x3 | 8444 | 2054 | 3609 |

Based on `dev` 11d5520 (with #274 and #279 merged).

**Open question for review: the default limit of 4.** It keeps a
random-effect session near 2 GB here (about 0.5 GB per random-effect
runtime), but code that calls `opal_rtmb()` on more than four objects in turn
rebuilds more often. `options(opal.runtime_cache_size = ...)` raises it; a
size-based limit (bytes rather than runtimes) is a possible later step.

**NEWS** (for the 0.2.2 section):

```
* opal's runtime cache keeps at most `getOption("opal.runtime_cache_size", 4)`
  RTMB runtimes and drops the least recently used first. It kept every
  runtime before, which in a long random-effect session could take several
  GB (#270). New `opal_clear_cache()` drops them all.
```

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

A dropped runtime is rebuilt from the same object, and a stored fit's is
checked against the fit.

## Checklist

- [x] `devtools::check()` passes locally (R CMD check, tests OK; see below)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no output change)
- [x] Backward compatibility considered, and any breaking change documented (new option and export; no change to existing signatures)
- [x] Roxygen documentation regenerated if signatures changed (`opal_clear_cache.Rd`, `NAMESPACE`)

Verification: on e65534a (`dev` 11d5520): full suite 0 failures, 0 errors,
3 skips, 10349 passes; R CMD check: tests OK, the 2 NOTEs already on `dev`;
roxygen 8.1.1 writes nothing. Before the rebase, `phased-estimation.qmd`
rendered with unchanged values (2168.93 / 1863.91, sigma_R 0.3037869). New
tests: `test-runtime-cache.R` (limit and recency, a fit after its runtime was
dropped, limit 0 / invalid / `Inf`, an invalid option before the
optimisation, no extra start checks at limits 0, 1 and 4, a lowered limit,
the order shared by both caches).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JHudn1DakJg5uocLi
