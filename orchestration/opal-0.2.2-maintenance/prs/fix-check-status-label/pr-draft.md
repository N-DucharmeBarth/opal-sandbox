opal_check(): status "check failed" instead of "not converged" (#288 follow-up)

## What this changes

Follow-up to #288 (PR #292), from the 0.2.2 release review. The fit metric
`status` added by #288 read `"not converged"` for every failed fit check,
also when the optimiser converged and another criterion failed (bounds,
population or biology; e.g. `opal_baseline`, which fails its catch
reconstruction check). The third value is now `"check failed"`, which is
true whichever criterion failed. `status` stays derived from the check's
result (`passes`), so it never tells a reader that a failed fit is fine.

`status` is not yet released; the same commit is cherry-picked onto the
0.2.2 release branch, so 0.2.2 ships with `"check failed"` and no released
value changes.

* `R/opal-lifecycle.R`: the value and its comment; roxygen of
  `opal_check()` and `man/opal_check.Rd`.
* `tests/testthat/test-converged-at-bounds.R`: the three expectations.
* No print or summary text uses the value (`print()` shows "Fit check:
  failed", unchanged).

**NEWS** (for the next section; `dev`'s NEWS has no development heading,
entries go in at release; the 0.2.2 section already carries it):

```
* The fit metric `status` (#288) reads `"check failed"` (not `"not
  converged"`) when the fit check fails, whichever criterion failed.
```

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

Only the label of a failed check's `status` changes.

## Checklist

- [x] `devtools::check()` passes locally (R CMD check, tests OK; see below)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (three `status` expectations, the label)
- [x] Backward compatibility considered, and any breaking change documented (the value is unreleased)
- [x] Roxygen documentation regenerated if signatures changed (`opal_check.Rd`)

Verification (R 4.6.2): `test-converged-at-bounds.R` and
`test-gradient-kkt.R` pass; `R CMD check --no-manual --ignore-vignettes`
with `NOT_CRAN=true`: tests FAIL 0, WARN 32, SKIP 10, PASS 11693; 2 NOTEs
(`.renvignore`, `head`/`tail`), both already on `dev`.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2FJBRKoxpNJwiHWd41
