# #329 notes (worker)

Branch `329-test-time-report` on the fork, base upstream `dev` 80a27ec. Orchestrator conditions 1-4 applied.

* Baseline: hosted run 50012900256 (fork `tmp-329-baseline`, release leg, 981 s total over 78 files), committed with a header. R-CMD-check is *disabled* on the fork, so tmp branches need a new workflow file name (`tmp-329-times.yaml`).
* No-behaviour-change proof (local): a deliberately failing test, with and without `OPAL_TEST_TIMES_FILE`, gives the same output (timings aside) and exit 1; the CSV is written either way. Failing test removed.
* Local R CMD check with NOT_CRAN, OPAL_SOURCE_ROOT and the variable set: tests OK, CSV with 79 rows. The check's undeclared-R6 warning was fixed afterwards (`getExportedValue`), and the later hosted run shows no such annotation. The offline-index warnings are the container's.
* Demo: run 50021763967 (`tmp-329-demo`, a 90 s file): job passed, two annotations: the file over 60 s, and the suite total +35% (the runner was ~25% slower that day: 1232 s without the demo file). Runner noise nearly trips the 25% total rule; the per-file warning is the reliable one.
* Not exercised on a hosted run: the `pull_request` path that builds the changed-files list from `HEAD^1..HEAD` (the demo was a push). It falls back to "new files only" with a note.
* Run fork pushes: `render-rmarkdown.yaml` cost on fork pushes (#248 finding), unchanged.

## Review round (fixes on `tmp-329-review-fixes`)

* S1-S4 and nits N1-N6 done there: speed-normalised total (median over unchanged files of 5 s or more, at least 8 of them) with a raw 60% backstop; a changed file warns only if over 60 s adjusted and grown by more than max(15 s, 25%); per-file wall time from `start_file`/`end_file` (a 4 s file-level sleep is recorded as 4.02 s against 0 s of test time); PR runs flag only files in the PR diff; refresh procedure in CONTRIBUTING.
* Skipped: none of the nits. D2/D3 not acted on.
* Design question D1 (for the orchestrator/user, not in this PR): the 15-minute budget is already exceeded at the dev tip (test phase 16.5 min, release job 24 min). CONTRIBUTING now states the dev figure next to the budget and says the aim is not to make it worse; whether the budget is for the job or the test step is open.
