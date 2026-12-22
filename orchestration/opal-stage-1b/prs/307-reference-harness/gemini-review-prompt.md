You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request branch. Report only; do not change the branch.

Use R 4.6.2 (the version opal's CI and the sandbox use).

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-307 && cd opal-review-307
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 307-reference-harness
  git checkout fork/307-reference-harness
  git diff origin/dev...HEAD     # issue #307, head 0d096b8b
  Rscript dev/install-reference-library.R ../opal-0.2.1-lib     # opal 0.2.1 in a library of its own
Then, with OPAL_REFERENCE_LIBRARY set to the full path of ../opal-0.2.1-lib, NOT_CRAN=true and OPAL_EXTENDED_TESTS=true, run testthat::test_local(filter = "^reference") (about 5 minutes; without OPAL_EXTENDED_TESTS about 1 minute). Read the diff in full and reproduce any claim you make.

What the PR does:
* Stage 1b replaces opal's engine. This harness compares the package under test with opal 0.2.1 (tag v0.2.1), which runs in a child R process from its own library: objective, gradient, and the reported quantities (spawning biomass, unfished trajectory, both depletions, recruitment, predicted catch, B0, ADREPORT values), for four bundled models at two parameter points.
* Without that library it compares with stored 0.2.1 values and still shows the test as skipped, with the reason.
* A new workflow, reference.yaml, installs 0.2.1 and runs the comparison on every pull request.
* No file under R/ changes.

Intended design decisions (do not report them as bugs, but do report code that does not implement them):
1. Live comparison is bit for bit (tolerance 0). Stored values are compared at a relative tolerance of 1e-6. A tolerance is relative to the largest reference value of the quantity.
2. The CI job fails, rather than skips, when 0.2.1 cannot be installed or when any test skips. Local runs skip.
3. The three larger models need OPAL_EXTENDED_TESTS=true and are left out of the coverage job.
4. NaN, NA and infinite values match only in kind and position; a reference objective or gradient that is not finite is a failure.
5. Values and lengths are compared, not dimensions.
6. The 0.2.1 child takes the caller's BLAS thread settings; the benchmark child keeps one thread.
7. Stored values are written only by dev/update-reference-values.R, never by a test.

Already found and fixed (do not repeat):
* an input hash that differed between R sessions;
* a comparison in which everything was NaN passed;
* the CI job was green when tests skipped;
* the library's path check on Windows separators;
* an object with renamed or reordered parameters could not be compared (now `par_names` and `index`);
* invalid arguments accepted silently or not named in the error;
* a gradient difference in the last digits from different BLAS thread counts;
* no test of the reader for a model with random effects.

Review areas (examples, not a checklist):
1. False passes: any way in which a changed engine, changed inputs, a wrong library or a wrong parameter mapping passes, or a run that compared nothing looks as if it had compared.
2. The workflow for a fork PR into upstream: shallow checkout and fetching the 0.2.1 commit, the renv library in the child process, read-only token, run time.
3. Windows and macOS: paths, quoting, temporary folders, child processes. If you can run on Windows, the install script and one live comparison there are the most useful thing you can do: nobody has.
4. Other callers of what changed in tests/testthat/helper-benchmark.R; R CMD check, CRAN; leaks of files, environment variables or processes.
5. Tests: each fails with its code reverted. The CONTRIBUTING text matches the code.
6. Use by the coming engine (design questions, never blocking): can its author compare an RTMB object with other parameter names and report shapes with what is here?

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean, and on which system you ran it.
