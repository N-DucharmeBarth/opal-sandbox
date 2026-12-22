You are an independent reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request branch, which is mostly documentation. Report only; do not change the branch.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-248 && cd opal-review-248
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 248-io-yft-vignette
  git diff origin/dev...fork/248-io-yft-vignette     # issue #248, head e426763
  git checkout fork/248-io-yft-vignette
Read the diff in full: vignettes/io-yft-new-interface.qmd, data-raw/generate-io-yft-new-interface-cache.R, inst/extdata/io_yft_new_interface_cache.rds, tests/testthat/test-io-yft-new-interface-part1.R and -part2.R, helper-io-yft-new-interface.R, the test-opal-setup.R and catalogue changes, _pkgdown.yml, and the pointers in quickstart.qmd and io-yft-ss3-comparison.qmd. If R and Quarto are available:
* render the article;
* run devtools::test(filter = "io-yft-new-interface") with NOT_CRAN=true and OPAL_SOURCE_ROOT set to the checkout, and again with OPAL_EXTENDED_TESTS=true;
* reproduce any claim you make.

What the PR does: an article that builds the Indian Ocean yellowfin model with the stage 1a configuration interface only.
* Part 1 goes from defaults: `opal_data()`, `opal_config()`, verbs, `opal_setup()`, a fit and diagnostics.
* Part 2 reproduces the stored fit "C2" with verbs and table edits, using C2's real estimates (stored in a small cache).

Intended design decisions (made by the project lead; do not report them as bugs, but do report code or text that does not implement them):
1. Part 2's identity: the new objective plus legacy prior terms computed in the test equals the 0.2.0 objective to an absolute 1e-8. The legacy terms are:
   * priors on 20 unused log_lf_tau, a constant;
   * the 1e-8 initial F on 0.2.0's three mirrored index fisheries, removed in the reference.
   0.2.0 counts the mirrored index selectivity prior once per mirroring series; the configuration writes that with priors(lambda = 4), described as a 0.2.0 artefact.
2. The fits are cached, with tests that the cache matches. The heavy refits run only with OPAL_EXTENDED_TESTS=true, which only the test-coverage workflow sets.
3. The text states what stage 1a does not run and which stage adds it. Dirichlet-multinomial is the default composition likelihood, and the article explains the choice.
4. Interface defects found on the way (initial_state() rows, init_from() misplacement) are recorded for later issues, not fixed here.

Already found and fixed (do not repeat):
* the wrong explanation of the identity residual;
* a loose tolerance;
* the lambda = 4 wording;
* test time;
* untested cached numbers;
* a fit not starting from the defaults;
* fleet names in opal_data_weights();
* an unexplained engine warning;
* article tests skipping in the installed layout;
* a bound where a pinned reference belonged;
* a clone-depth-dependent cache record.

Review areas (examples, not a checklist):
1. Every claim against the code: each function, argument, default, behaviour, number and stage statement (invariant 12: documentation is factual). Run each code chunk as written.
2. Reproducibility: does the data-raw script regenerate the cache from its recorded source? Do the tests fail if the article's configuration drifts from the tested one?
3. Tests: each assertion fails when its claim is broken (try mutating a configuration line); nothing skips silently in CI's installed layout; no leaks.
4. Docs build: pkgdown article and reference entries, cross-links, and the pointers from the other articles.
5. Design questions (never blocking): what the article shows that stage 1b will change, and anything a new user would trip on.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input or text and what is wrong, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
