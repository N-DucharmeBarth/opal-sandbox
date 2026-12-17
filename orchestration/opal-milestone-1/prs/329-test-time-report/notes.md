# #329 notes (worker)

Branch `329-test-time-report` on the fork, base upstream `dev` 80a27ec. Orchestrator conditions 1-4 applied.

* Baseline: hosted run 50012900256 (fork `tmp-329-baseline`, release leg, 981 s total over 78 files), committed with a header. R-CMD-check is *disabled* on the fork, so tmp branches need a new workflow file name (`tmp-329-times.yaml`).
* No-behaviour-change proof (local): a deliberately failing test, with and without `OPAL_TEST_TIMES_FILE`, gives the same output (timings aside) and exit 1; the CSV is written either way. Failing test removed.
* Local R CMD check with NOT_CRAN, OPAL_SOURCE_ROOT and the variable set: tests OK, CSV with 79 rows. The check's undeclared-R6 warning was fixed afterwards (`getExportedValue`), and the later hosted run shows no such annotation. The offline-index warnings are the container's.
* Demo: run 50021763967 (`tmp-329-demo`, a 90 s file): job passed, two annotations: the file over 60 s, and the suite total +35% (the runner was ~25% slower that day: 1232 s without the demo file). Runner noise nearly trips the 25% total rule; the per-file warning is the reliable one.
* Not exercised on a hosted run: the `pull_request` path that builds the changed-files list from `HEAD^1..HEAD` (the demo was a push). It falls back to "new files only" with a note.
* Run fork pushes: `render-rmarkdown.yaml` cost on fork pushes (#248 finding), unchanged.
