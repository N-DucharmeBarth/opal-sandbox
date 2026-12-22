# Review: `220-225-227-ci-dev-article` (908d59e, 4 commits on upstream/dev dff254a)

Reviewer session, report only. Counts: **0 blocking, 3 should-fix, 4 nit.**
Environment: R 4.6.2, opal built from 908d59e into a scratch library, quarto
render of both articles, workflow block re-run on a scratch repo.

## Blocking

None.

## Should-fix

### S1. phased-estimation.qmd:252-258: the stated reason for the new start is not supported, and is contradicted by the #267 notes (verified, prose)
The added prose says a start near the fixed-effect estimates puts the inner
optimisation "close to a well-behaved solution", whereas "at the quickstart's
rougher starting values it can fail at the first evaluation on some
platforms". Against that:
* The worker's own notes say the failure did not reproduce and the new start
  was not shown to avoid it. `prs/267-start-check-robust/notes.md` (edge.R)
  finds the start is not at a rounding edge, and gives one mechanism that
  yields the exact message (`std::bad_alloc` when taping the sparse Hessian
  under a memory limit), which no start value can fix.
* The same notes say that at `rdev_y = 0` the joint Hessian of the random
  effects is indefinite and TMB damps the first Newton step. The new chunk
  keeps `rdev_y[] <- 0`, so the part of the start that matters for the inner
  problem is unchanged. Only the fixed effects differ, and they came from a fit
  in which the deviations were free (phase 1 objective 2168.93 vs 1832.4 for
  `fit_one`). They are not obviously "well-behaved" at zero deviations.
* The issue draft (`issue-draft-start-check-intermittent.md`) lists "start from
  the fixed-effect estimates" as a fix "once the package behaviour is
  understood", so this change was meant to follow the investigation.
* Rendered numbers are identical (Laplace objective 1863.9, as noted), so the
  change has no measurable effect here.

Failure scenario: the article asserts a platform failure mode that the
maintainers have not established, and a reader who hits `bad_alloc` is
pointed at the wrong cause.
Fix: either drop the change, or keep it and state only what was checked, for
example "The other parameters start at the one-phase fit's estimates, with the
deviations set to zero." Remove "can fail at the first evaluation on some
platforms" and the "robust choice" claim unless #267 establishes it. Also say
in the PR draft that the change is context for #267 and not a fix.

### S2. opakapaka-fit-review.qmd (multistart-numbers, `minima_text`): "All of them reach the same one" is false when some starts do not converge (verified, mock of the chunk code)
`ms$minima` is built only from starts with `convergence == 0` and a finite
objective (`.opal_multistart_group`, R/opal-multistart.R:~430). With one minimum,
`n_min == 1L`, the prose says "All of them reach the same one" even if
`ms$minima$n_starts` is 5 of 8. Scenario: 8 starts, 5 converge to one end
point, 3 fail: the prose reads "The 8 starts ... end in 1 minimum. All of them
reach the same one". With 2+ minima the failed starts are likewise not
mentioned ("the other N" counts converged starts only).
This is the platform-difference case #227 is about. Fix: use
`sum(ms$minima$n_starts)` against `length(starts)`; when they differ add
"(`k` of them did not converge)", and word the one-minimum case as
"`n` of them reach the same one" unless `n == length(starts)`.

### S3. opakapaka-fit-review.qmd (`check_text`): an `NA` in `check_passed` aborts the render (verified, mock)
`ms$minima$check_passed` is `NA` when a fit was not checked
(R/opal-compare.R:131). `all(passed)` is `NA`, so `if (all(passed))` errors
("missing value where TRUE/FALSE needed"). The point of the PR is that the
article should not abort on a platform difference. Fix: `passed <-
ms$minima$check_passed %in% TRUE` (as `.opal_multistart_best` does), and say
"not checked" if wanted.

## Nit

* N1. `test-select-documents.out` is cited in `notes.md` ("output in
  `test-select-documents.out`") and commit 3262ddd's message, but is not in the
  directory or in git (`.gitignore` whitelist?). Add it or drop the
  reference. Re-running the script gave the notes' table exactly (9 cases, all
  as stated).
* N2. generate-opaka-quickstart-fit.R:80: the replacement is `save_opal_fit(fit,
  output, overwrite = TRUE)`, a second serialisation of `fit`, not the
  validated candidate (`runtime_id` and timestamps are recomputed at each
  save). `file.copy(candidate, output, overwrite = TRUE)` would install exactly
  the bytes that passed `opal_check()`. `save_opal_fit` already replaces
  atomically (temp file plus backup), so the bundled fit is untouched on
  failure: confirmed. The candidate in `tempdir()` is not removed if
  `stopifnot` fails (R removes `tempdir()` at exit), so the cleanup is
  harmless.
* N3. opakapaka-fit-review.qmd (`minima_text`): when the default start is not
  among the other minima's starts the sentence reads "the other 6, end at ..."
  (stray comma). Also "None of them passes" is odd for one minimum. Cosmetic.
* N4. `pr-draft.md` ends with a session URL
  (`session_01DnfY2JfHVh7jdKTLJEaqu3`) that differs from this job's orchestrator
  and worker sessions; check it is the intended one. The workflow check also
  has no `workflow_dispatch`, so the "render all" branch can only be exercised
  by a push; consider saying so in the PR.

## Checked and clean

* **#220 workflow.** Re-ran `test-select-documents.sh` on the branch's yaml:
  all nine cases match the notes. Logic: the zero-SHA case falls back to the
  merge base with `|| true` (no abort under `bash -e`, GitHub's default shell
  is `-eo pipefail`); empty or unresolvable base and base equal to
  `GITHUB_SHA` select all; quoting is right (`"${DOC_PATHS[@]}"`,
  `${BEFORE_SHA}^{commit}`); NUL-separated output is kept. `fetch-depth: 0`
  is already set. The workflow triggers on `push` only (no `pull_request`),
  so `github.event.before` is always defined. "Eligible" = `README.Rmd` and
  `vignettes/*.qmd`, the same pathspec for `ls-files` and `diff`; `git
  ls-files` lists 8 files at this head (README + 7 qmd), as the notes say.
  The log line names the reason. The pathspec `*` also matches subdirectories,
  as before. Render-all cost is as stated; not run as a workflow.
* **#225.** Order is temp save, read back (`strict = TRUE`), `opal_check`,
  `stopifnot`, then replace. `save_opal_fit(overwrite=)`, `read_opal_fit`,
  `opal_read` and `opal_check` exist. CRLF line endings are consistent (82/82
  lines) and the file now ends with a newline. `OPAL_REBUILD_FROM` is read
  before the output is touched.
* **#227.** Rendered `opakapaka-fit-review.qmd` from 908d59e: OK, text equals
  the notes (two minima, 2 + 6 starts, both pass, bundled at the second,
  0.743 worse). Forced a one-minimum result in a local copy: renders, no
  `minimum_2` access, `opal_compare()` skipped, sentence correct for the
  converged-everywhere case. `n_min >= 1` stays guarded by `stopifnot`. A
  failing `check_passed = FALSE` is handled (mock). S2 and S3 above are the
  remaining gaps. The labels (`"start"` for the default) match
  `opal_jitter()`.
* **phased-estimation.** Renders OK; `fit_one$fit$parameters` exists and
  `log_sigma_r` is restored from the quickstart; no number is quoted in prose
  (so none needs inline code); the chunk reproduces 1863.9. See S1 for the
  prose.
* **Scope.** Four files changed (`.github/workflows/render-rmarkdown.yaml`,
  the generator, two articles); no `R/`, tests or NEWS. All four commits
  cherry-pick cleanly onto `upstream/main` 34e7515.
* Links in the changed prose (`io-yft-ss3-comparison.html`, `quickstart.html`,
  `projections.html`) are unchanged by this diff.
