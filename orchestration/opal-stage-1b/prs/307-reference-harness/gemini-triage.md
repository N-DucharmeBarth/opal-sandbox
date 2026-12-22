# Gemini review of #307: triage

Review: `gemini-review.md` on branch `claude/opal-milestone-1-orchestrator` (0d096b8b, Windows, R 4.6.2). Fixes: one commit, 13aaad5e, on 0d096b8b (fork branch `tmp-307-gemini-fixes`). No finding was wrong; one detail of finding 2 was.

| # | Finding | Verdict | Change |
|---|---|---|---|
| 1 | `install.packages()` skips the stand-in package on Windows when opal is attached | Accepted, not reproducible on Linux | The test installs it through `benchmark_child_process()` |
| 2 | The install script's `R CMD INSTALL` reads the checkout's `.Rprofile` and loses `.libPaths()` | Confirmed | `reference_install_package()` in `helper-reference.R`: `--no-init-file`, and `R_LIBS` from `.libPaths()`, restored afterwards |
| 3 | `OPAL_REFERENCE_TOL` is not checked; the harness needs `helper-skip.R` | Confirmed | `reference_stored_tolerance()` in `helper-reference.R`; empty means 1e-6; the error names the variable |
| 4 | An element that is NULL in both records fails | Confirmed | Presence is by name. `reference_read()` leaves out a quantity the report lacks |
| 5 | `reference_run(library = )` accepts a later commit of version 0.2.1 | Confirmed | `reference_check_child()` also calls `reference_library_problem()` |
| 6 | CONTRIBUTING says only Opakapaka has stored values | Confirmed | Reworded |
| 7 | A misspelt name in `tolerance` passes with the stored values and `quantities = "all"` | Confirmed | `current` is evaluated first and its names are used (6 lines) |
| Q2 | Order of `catch_predicted` | Accepted | CONTRIBUTING names year, season, fishery |
| Q1, Q3 | Parameter transformations; the mutant's link to `do_dynamics` | Not in this PR | None |

## Evidence

**1.** The check is in the Windows version of `install.packages()` only, so nothing here shows the failure or the fix on Windows. The changed test passes on Linux and still gets the same error from the child.

**2.** `R --no-init-file` sets `R_PROFILE_USER=''` on Linux, and its children inherit it, so Gemini's command does not fail here. With that variable unset (as in any session started without `--no-init-file`) and a local renv 1.3.1 tarball, because CRAN is blocked here:

* 0d096b8b, fresh clone: renv installs itself, then `ERROR: dependencies 'dplyr', 'forecast', ... are not available for package 'opal'`.
* 13aaad5e, fresh clone: installs, `R_LIBS` as before, no renv library anywhere, `git status --ignored` empty.

The review says that renv goes into `./renv/library`. It does not here, before or after the fix: opal is a package, and `renv/activate.R` puts a package's library in the user cache. The absence of `renv/library` therefore proves nothing by itself, and the user cache was checked too.

Not fixed: `Rscript dev/install-reference-library.R`, as documented, starts renv in the script's own process. If the renv library was never restored, 0.2.1 installs and the load check then stops with "there is no package called 'callr'". Adding `--no-init-file` to the documented command would break it for those who have restored it.

**3.** On 0d096b8b: `could not find function "reference_tolerance"` without `helper-skip.R`; `-1` gave tolerance 0, `abc` a coercion warning and an empty value an error about `` `tolerance` ``. `helper-skip.R` and its other callers are unchanged.

**4.** By name alone, a quantity such as `recruitment` that neither report has would have been NULL on both sides and passed. So `reference_read()` now leaves it out, and it still fails as missing.

**5.** The 0.2.1 library with another `RemoteSha`: evaluated on 0d096b8b, now `The reference child loaded opal 0.2.1 without the v0.2.1 commit from <library>.` The 0.2.0 library gives the same error text on both.

**Each fix reverted** in a scratch copy, `test-reference-harness.R` without the library:

| Reverted | Failing test |
|---|---|
| 2: `--no-init-file`; `R_LIBS`; its restoration (one at a time) | "the library is installed with this session's paths and without its profile" |
| 3: the check; the harness's own reader (one at a time) | "OPAL_REFERENCE_TOL is the tolerance of the stored values" |
| 4: presence by name | "missing, extra and resized quantities are reported" and "a quantity that neither report has is missing, not equal" |
| 4: `reference_read()` leaving quantities out | "a quantity that neither report has is missing, not equal" |
| 5 | "a child with a later commit of version 0.2.1 is an error" |
| 7 | "a tolerance for an unknown quantity is an error with the stored values too" |

The runs on 13aaad5e are in `notes.md`, round 4.

**After the fix check of 13aaad5e:** the fix of finding 4 let a quantity named in `quantities` pass when it was empty on both sides; closed in b8568bf3, with clearer messages on the library and on a missing callr. Checked by the same reviewer: ready.
