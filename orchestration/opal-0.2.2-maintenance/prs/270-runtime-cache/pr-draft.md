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
  all, and any other non-whole or negative value is an error. The same
  session now peaks at 2.3 GB (3.6 GB with a limit of 8), with the same
  step times within run-to-run noise. A dropped runtime is rebuilt when it
  is needed: a stored fit's is rebuilt and checked against the fit, and an
  unfitted object's start is checked again.
* New exported `opal_clear_cache()` drops every cached runtime and runs
  `gc()`.

| Step | RSS before (MB) | after, limit 4 | after, limit 8 |
| --- | --- | --- | --- |
| RE fit | 1532 | 1541 | 1534 |
| RE profile x3 | 5479 | 2306 | 3388 |
| RE multistart x3 | 6985 | 2038 | 2666 |
| RE refits x3 | 8444 | 2097 | 3609 |

Stacked on the #274 and #279 branches; rebased onto `dev` once they merge.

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

Verification: full suite 0 failures, 0 errors, 3 skips, 9202 passes; R CMD
check: tests OK, the 2 NOTEs already on `dev`; `phased-estimation.qmd`
renders with unchanged values (2168.93 / 1863.91, sigma_R 0.3037869). New
tests: `test-runtime-cache.R` (limit and recency, a fit after its runtime was
dropped, limit 0 / invalid / `Inf`).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JHudn1DakJg5uocLi
