# #220 / #225 / #227 (+ #267 article): worker notes

Fork branch `220-225-227-ci-dev-article`, head dff374f, five commits on
upstream `dev` dff254a (dff374f is the review round). PR text: `pr-draft.md`. Not touched: NEWS.md, package code.

| Commit | Change |
|---|---|
| 24f5e13 | #220 `render-rmarkdown.yaml` |
| 257979f | #225 `data-raw/generate-opaka-quickstart-fit.R` |
| 1cff88a | #227 `vignettes/opakapaka-fit-review.qmd` |
| 908d59e | `vignettes/phased-estimation.qmd` random chunk (#267 context) |
| dff374f | review round (S1-S3, N2, N3) |

## #220

The checkout already uses `fetch-depth: 0`, so a normal push resolves
`BEFORE_SHA`; only a force-push (old tip not in the checkout), a new branch
without a merge base, or a base equal to `GITHUB_SHA` need the fallback. The
selection logic sits between `# BEGIN/END select-documents` markers; the
all-zeros SHA still uses the merge base with `origin/dev`. When the base is
unresolvable or equals `GITHUB_SHA`, `git ls-files` lists `README.Rmd` and
`vignettes/*.qmd` and the log says "Rendering all eligible documents: ...".

`test-select-documents.sh` extracts that block from the yaml and runs it on a
scratch repo (output in `test-select-documents.out`):

| Case | Selected |
|---|---|
| normal push, one qmd changed | that qmd only |
| normal push, no document changed | none |
| force push, before SHA unknown | all (log line) |
| force push, old tip pruned (gc) | all (log line) |
| new branch (zeros), own change vs dev | the changed qmds only |
| new branch at the dev tip (merge base = pushed commit) | all (log line) |
| new branch, no `origin/dev` | all (log line) |
| before == pushed commit | all (log line) |
| empty before | all (log line) |

Not run as a workflow (nothing pushed upstream). Rendering all on a force-push
costs the full set of seven articles + README.

## #225

Saves to `tempfile()`, `read_opal_fit(strict = TRUE)` and `opal_check()` on
that copy, `stopifnot` as before, then `file.copy(candidate, output, overwrite = TRUE)` (the validated bytes
are installed, review N2); the temp copy is removed at the end. The file has CRLF
line endings, kept. Ran the script (7 s) in a scratch copy of the repo: the
regenerated fit differs from the bundled one byte-wise, but only in
`model$package_version`, `provenance$created_at` and `runtime_id`;
`opt$par` identical, objective 1832.412 both. The regenerated file is NOT
committed.

## #227

Chose the guard + generated prose (not stored fits): the article's message is
what `opal_multistart()` is for, which needs a live run. The hidden
`multistart-numbers` chunk builds the sentences (number of minima, starts per
minimum, `opal_check()` outcome per minimum, which minimum the bundled fit
sits at); `minimum_2` is only indexed and `opal_compare()` run when
`nrow(ms$minima) >= 2`; `stopifnot(n_min >= 1)` remains. Rendered article text
is identical to the previous render on this platform (two minima, 2 + 6
starts, both pass, bundled at the second, 0.743 worse). The 1-, 2- (one
failing) and 3-minima prose paths were exercised on a mocked result
(guard.R in the scratchpad, not committed).

## phased-estimation `random` chunk (#267 context)

The failure did not reproduce here (see #267 notes). The chunk now builds the
parameters from `fit_one$fit$parameters` (the one-phase fit's estimates),
sets `rdev_y` to 0 and keeps `log_sigma_r` at its start, plus two sentences
saying a start near the fixed-effect estimates is robust for a Laplace fit.
Old vs new (same platform):

| | old (quickstart start, rdev 0) | new (fixed-effect estimates, rdev 0) |
|---|---|---|
| phase 1 objective | 2168.93 | 2168.93 |
| phase 2 (Laplace) objective | 1863.91 | 1863.91 |
| sigma_R | 0.30379 | 0.30379 |
| elapsed (whole chunk incl. build) | ~47 s | ~46 s |

Phase 1 optimises the same fixed effects with deviations at 0, so it reaches
the same point from either start; the numbers match, and the prose (which
quotes none of them) stays valid. The start-check at `opal_build()` now runs at
the fixed-effect estimates; I could not test that it avoids the hosted-runner
dropout since that did not reproduce.

## Verification

* Render of `opakapaka-fit-review.qmd` and `phased-estimation.qmd` (quarto,
  R 4.6.2, opal built from this branch): both OK.
* `R CMD check --no-manual --ignore-vignettes --no-tests`: 0 errors, 0
  warnings, 2 NOTEs (the same two as in the #221 notes). Package code is not
  changed; the test suite was not rerun.
* All four commits cherry-pick cleanly onto `main` 34e7515.

## Review round (dff374f)

* S1: the phased-estimation prose now only says what is done (other
  parameters start at the one-phase estimates, deviations at 0) and that
  this is the recommended start for a Laplace fit; no claim about a platform
  failure. The change is context for #267, not a fix.
* S2: `minima_text` compares `sum(ms$minima$n_starts)` with the number of
  starts and says "(k did not converge)"; the one-minimum case says "All of
  them" only when all converged. Stray comma (N3) removed.
* S3: `passed <- check_passed %in% TRUE`; one-minimum failure wording.
  Mock of 1/2/3 minima with NA and failed starts rendered the expected text.
* N1: `test-select-documents.out` was git-ignored; added with `git add -f`.
* N2: `file.copy(candidate, output)`; the generator re-ran (identical `opt$par`,
  passes `opal_check()`).
* N4: session URL is the attribution line given to this session; kept. The
  workflow has no `workflow_dispatch`, now said in the PR draft.
* Both articles re-rendered: opakapaka text unchanged, phased-estimation
  Laplace objective 1863.9 as before.

## Copilot round (f81b690)

* Generator: `file.copy()` result is checked; on failure the script stops and
  names the kept candidate; `unlink(candidate)` only after a successful copy.
* Article: `bundled_at` matches with `ms$settings$tolerance` (the grouping
  tolerance, default 1e-4) instead of 1e-3.
* Re-rendered the opakapaka article (text unchanged) and re-ran the generator
  (passes `opal_check()`).
