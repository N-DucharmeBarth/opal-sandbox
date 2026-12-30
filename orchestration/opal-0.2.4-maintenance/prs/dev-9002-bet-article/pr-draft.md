# Version 0.2.9002, and dev/vignettes/bet.qmd renders again

After the pre-release 0.2.9001, `dev` gets the version 0.2.9002. No change to the code in `R/`.

* **Version rule**: even last numbers are development versions, odd ones are pre-releases (0.2.9001 was the first, 0.2.9003 would be the next). In DESCRIPTION, NEWS (a new heading), CONTRIBUTING and section 9 of DESIGN.
* **NEWS**: the two entries of #299 on natural mortality, which `opal_setup()` now refuses in more cases.
* **`dev/vignettes/bet.qmd` renders again.** It stopped at the plot of the initial catch with "Initial parameters are outside the bounds": two descending selectivity widths, taken from SS3, start below the document's own lower bound (and other bounds were not set yet). They now start at the bound, where `nlminb()` puts them anyway, and the plot comes after the bounds.
* **Its index residuals come from `opal_osa()`** instead of an own call of `oneStepPredict()`. The 268 residuals differ by at most 0.000007. `opal_osa()` takes 27 s here for the index and all compositions; the own call took 18 s for the index alone and is no longer needed.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## Verification

On `dev` ca85ff29 (with #299) plus this commit:

- Full test suite with the extended tests: 167 files, 44,853 passed, 0 failed, 13 skipped.
- `R CMD check`: 0 errors, 0 warnings, 2 NOTEs (`.renvignore`; `head`/`tail` without an import), neither from this PR.
- All 8 articles in `vignettes/` render.
- `bet.qmd` rendered with opal from an empty library: no error, 6 minutes. Its fit still ends with a largest gradient of 0.74 and 10 parameters at bounds, and opal's fit check says so; this PR does not try to improve that fit.

## Checklist

- [x] `devtools::check()` passes locally (as `R CMD check`, without manual and vignettes)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no output changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (none changed)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JqmnMX5ckE6WEs1Fo
