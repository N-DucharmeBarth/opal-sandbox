# #329 test-time report: pre-PR review

Reviewer: fresh Opus session, report only. Branch `329-test-time-report` (fork) at `e7a196b`, base upstream `dev` `80a27ec`; diff `upstream/dev...e7a196b` (6 files, +309/-1). Brief, issue draft 27, worker notes and pr-draft read; README "Review tiers", "Contract sweep", "No Copilot", "Workflow refinements" applied (no reconciliation table: this PR had no spec-test author).

**Counts: 0 blocking, 4 should-fix, 6 nits, 3 design questions.**

The four orchestrator conditions hold (section "Conditions"). The main problem is item 1 of the review request: on the measured runner noise the 25% total warning fires on unchanged PRs about as often as not, and the per-file warning fires whenever a PR touches one of the five files already over 60 s. Both are fixed by one small change to `test_times_report()` (S1, S2).

## Runner noise: data and proposed rule

Three hosted release-leg runs on the fork, all the same test code apart from the 90 s demo file (job logs and artifacts read with `gh api`; upstream's dev CI history is not reachable from this session, so dev runs are not included):

| Run | What | `R CMD check` before tests (s) | Tests (s, log timestamps) | Tests without demo file | Ratio tests / pre-test |
| --- | --- | ---: | ---: | ---: | ---: |
| 50018009822 | tmp workflow only, at e7a196b | 87 | 760 | 760 | 8.7 |
| 50012900256 | baseline | 112 | 988 | 988 | 8.8 |
| 50021763967 | demo, +90 s file | 138 | 1331 | 1241 | 9.0 |

* The same tests took 760 to 1241 s within one hour: -23% to +26% around the baseline. A 25% total threshold is inside the noise band on both sides.
* The slowdown is uniform across files. Per-file ratio of run 50018009822 to the baseline, over the 24 files of 5 s or more: median 0.75, range 0.69-0.96. The pre-test part of `R CMD check` (install, code checks, examples) scales the same way (tests/pre-test ratio 8.7-9.0). So runner speed is a single factor that can be estimated from the run itself.

**Proposed rule (still warnings only, never a failure):**

1. `speed` = median over *reference files* of `current / baseline`, where a reference file is present in both, not new or changed in the PR, and at least 5 s in the baseline. Need at least 8 reference files; otherwise `speed = 1` and a note in the summary.
2. Total warning when the **normalised** total `sum(current) / speed` is more than 25% above the baseline total, **or** the raw total is more than 60% above it (a backstop for a uniform package-wide slowdown, which the median would absorb; 60% is well outside the observed -23%..+26%).
3. Per-file warning for a new file whose normalised time `current / speed` exceeds 60 s, or a changed file that exceeds 60 s normalised **and** grew by more than max(15 s, 25%) normalised against its baseline (S2).
4. The summary shows raw and normalised totals and the speed factor, so a reader can judge it.

Prototype (`speed`, raw, normalised, warning), on the real fast run and on simulated cases built from the baseline (per-file noise lognormal SD 0.08):

| Case | speed | raw | normalised | total warning |
| --- | ---: | ---: | ---: | --- |
| Run 50018009822 (fast runner, real per-file data) | 0.75 | -23% | +2% | no |
| Slow runner (+26%), unchanged | 1.25 | +27% | +1% | no (today: yes) |
| Demo-like: slow runner + 90 s new file | 1.25 | +36% | +9% | no; the 90 s file still warns at 72 s normalised |
| PR 324-like: 730 s new file, fixture users 2x slower | 1.29 | +186% | +122% | yes |
| Uniform 40% package slowdown on a slow runner | 1.75 | +77% | +1% | yes (raw backstop) |

Known limit, documented rather than solved: a uniform package slowdown on a *fast* runner (e.g. +30% package x 0.75 runner) is missed; that is `timing-ab`'s job (engine `fn`/`gr`) and #319's (R-side pipeline). The alternative "warn on the total only when changed files explain it" would miss PR 324's own pattern (a heavier fixture slowing *unchanged* files), which the median rule catches because only a minority of files use the fixture.

## Should-fix

**S1. The 25% total warning fires on runner noise.** `dev/test-times-report.R:15`, `:55`.
* Failure scenario: an unchanged PR on a runner 26% slower than the baseline's gets "Test suite total 1236 s is 26% above the dev baseline" (contract sweep case "slow runner, no change"; the hosted demo got +35%, of which about +26% was the runner). Contributors learn to ignore the annotation.
* Verified (hosted runs above and the sweep).
* Fix: the normalised rule above; extend `test-test-times-report.R` with a uniform x1.3 case (no warning) and a uniform x1.7 case (raw backstop warns).

**S2. Any PR that touches one of the five files already over 60 s gets a per-file warning, with no time change.** `dev/test-times-report.R:53`, `:61`.
* `test-opal-baseline.R` (146 s), `test-opal-setup.R` (137 s), `test-opal-legacy.R` (134 s), `test-opal-setup-fuzz.R` (90 s) and `test-atomic-matmul.R` (60.2 s, which crosses 60 s on any slower runner) are in the baseline over or at 60 s. These are the most edited test files of milestone 1.
* Failure scenario: a PR adds one assertion to `test-opal-setup.R`; the report says it "took 137 s (over 60 s) and is new or changed" (sweep cases "touched slow file" and "renamed").
* Verified.
* Fix: for a changed (not new) file, warn only if it is over 60 s normalised and grew by more than max(15 s, 25%) normalised against its baseline; keep "new file over 60 s" as is. Test: a changed 137 s file at 140 s does not warn; at 200 s it does.

**S3. Code outside `test_that()` is not timed.** `tests/testthat.R:28`.
* `ListReporter` records `real` per test, so file-level code (a fixture built at the top of a test file, as many testthat suites do) is invisible. Locally, a test file with `Sys.sleep(4)` at file level and one fast test is recorded as 0.01 s while the run took 4 s longer.
* Failure scenario: a PR moves a 3-minute fixture build out of `test_that()` to the top of a new file; the report shows the file at 0.1 s and no warning. Today the gap is small (981 s summed against 988 s of test phase), because opal's test files only define functions at file level, but nothing keeps it so.
* Verified (mechanism); the failure itself is plausible.
* Fix: in `TimesReporter`, override `start_file()` / `end_file()` (calling `super$`) to record `proc.time()[["elapsed"]]` per file and write that as `seconds` (keep the per-test sum as a second column if wanted). It also counts per-file setup in helpers that run lazily.

**S4. The committed baseline goes stale, and then every PR warns.** `dev/test-times-report.R:52-53`; `.github/CONTRIBUTING.md:81`.
* "New" means "absent from `_test-times.csv`", and the baseline is refreshed by hand. A heavy file merged with a rationale stays "new" for every later PR until someone refreshes; ordinary suite growth pushes the total towards the threshold the same way.
* Failure scenario: PR A adds a 90 s `test-x.R` with `Test-time rationale:`, merges without touching the baseline; PRs B, C, D each get "test-x.R took 90 s ... is new or changed in this PR".
* Plausible (follows from the code; not run hosted).
* Fix: when the changed-files list is available (every `pull_request` run), flag `file %in% changed` only, and use "absent from the baseline" only in the fallback. Also say in CONTRIBUTING who refreshes the baseline and when, e.g. "a PR that raises a test-time warning updates its rows of `_test-times.csv` from its own `test-times` artifact", or refresh it with the benchmark baselines as the issue suggests.

## Nits

**N1. The report runs with the repository's `.Rprofile`, i.e. renv activation.** `.github/workflows/R-CMD-check.yaml:77`. Run 50018009822's report step shows renv's dependency discovery (11 s) and "The project is out-of-sync". It worked, but it costs time and the report would be lost (silently, under `continue-on-error`) if renv tried to bootstrap. Fix: `Rscript --no-init-file dev/test-times-report.R ...`. Verified.

**N2. A partial run (failed check, or deleted files) is compared with the full baseline total without saying so.** `dev/test-times-report.R:47-48`. Sweep: 10 files give "Suite total: 108 s over 10 files (-89% against the baseline's 981 s)". Fix: compare totals over the files present in both, and add a note "N baseline files have no time in this run (failed, skipped or removed)". Verified.

**N3. One bad value loses the whole report.** `dev/test-times-report.R:55`. An `NA` or non-numeric `seconds` gives "The report could not be produced: missing value where TRUE/FALSE needed". Readable and never fails the job, as required; but `read_times()` could coerce with `suppressWarnings(as.numeric())`, drop bad rows and duplicate file rows with a note. The reporter never writes such values, so low priority. Verified.

**N4. Annotation text is not escaped.** `dev/test-times-report.R:62-66`. File names go into `::warning` lines unescaped; GitHub's workflow-command escaping (`%` to `%25`, CR to `%0D`, LF to `%0A`) is not applied, and `|` in a name breaks the Markdown table row. Only an odd file name triggers it and the token is read-only. Fix: a small `esc()` for the annotation and `\|` in table cells. Plausible.

**N5. The default check reporter is hard-coded.** `tests/testthat.R:40`. `test_check()` uses `getOption("testthat.default_check_reporter", "Check")`; the branch uses `CheckReporter$new()` whatever the option. Same behaviour unless someone sets the option, and only with the variable set. Fix: keep as is and say so in the comment, or resolve the option. Verified by reading testthat 3.3.2.

**N6. Small text inaccuracies.**
* `tests/testthat/test-test-times-report.R:1`: "dev/test-times-report.R is not in the built package". It is in the source tarball (`dev/` is not in `.Rbuildignore`; only `dev/vignettes`, `DESIGN.md`, `CONFIG-SPEC.md` are), just not in the installed package. Same for `tests/testthat/_test-times.csv`, which ships in the tarball (harmless).
* The CSV column `tests` is testthat's `nb`, the number of expectations (a file with one failing and one erroring test records 1). Rename to `expectations` or say so in the header.
* On push runs (every dev push) the summary always carries "The list of changed test files was not available"; say "push run: no PR diff" instead.
* CONTRIBUTING.md:79 repeats line 71's `OPAL_EXTENDED_TESTS` sentence; one of them could point to the other.

## Design questions

**D1. The 15-minute budget is already exceeded at the dev tip.** `.github/CONTRIBUTING.md:76`. The baseline run's test phase alone was 988 s (16.5 min) and the release job 24 min; the fast run's job was about 18 min. Is the budget for the whole job or for the test step, and should the summary print the total against it? As written, every contributor starts over budget. Suggest: state the dev figure next to the budget, and print "suite total X min against a budget of Y" in the summary (normalised, with S1).

**D2. Baseline source.** The committed CSV was chosen over the latest dev push run's artifact (which would need a run lookup and a cross-run download in every PR run; not tested here). With the speed normalisation of S1, a committed baseline only needs refreshing when the suite's *shape* changes, which makes the committed file a reasonable choice; S4's rule keeps it from nagging. Worth one line in the PR text.

**D3. DESIGN.md §2, 6, 7, 8.** No engine, contract or format change; nothing in §6-7 is touched. The only forward point: if opal later sets `Config/testthat/parallel: true`, the `MultiReporter` with a `ListReporter` subclass should be rechecked (parallel runs need reporters that support it; per-file wall time from S3 would then be per worker).

## Conditions

1. **Baseline from a hosted run: holds.** `_test-times.csv` minus its `#` header equals run 50012900256's `test-times` artifact byte for byte (78 files, 980.84 s). Run 50012900256 is `tmp-329-times` on `tmp-329-baseline`, release leg, success.
2. **Check behaviour unchanged: holds.** Rerun here with the branch's `tests/testthat.R`, two passing test files and a file with a failing and an erroring test: exit 1 both with `OPAL_TEST_TIMES_FILE` set and unset; output identical apart from timings; the CSV is written on failure too (`MultiReporter` calls every `end_reporter()` before `test_check()` stops). Plain `R CMD check` of the built tarball with `NOT_CRAN`, `OPAL_TEST_TIMES_FILE`, `OPAL_SOURCE_ROOT` and `OPAL_EXTENDED_TESTS` all unset (only `_R_CHECK_FORCE_SUGGESTS_=false`, because this container has no `quarto` R package): tests OK, 2 NOTEs from before this PR, no CSV written; "checking for unstated dependencies in 'tests' ... OK", so the R6 note is gone. CRAN and local runs take the `else` branch, which is exactly `test_check("opal")`.
3. **Changed files from the PR diff, with a fallback: holds.** See "pull_request path".
4. **Report step `always()`, never fails the job: holds.** `if: always() && ...`, `continue-on-error: true`, `|| true` after `Rscript`, and `main()` catches every error into a summary line. The upload step is also `always()`, `continue-on-error`, `if-no-files-found: ignore`. Demo run 50021763967 passed with two warnings.

## pull_request path (item 3)

Not run hosted; simulated locally and reasoned through. It works for a fork PR into upstream.
* On `pull_request`, the checkout `ref` is `github.ref` = `refs/pull/<n>/merge`, the merge of the PR head into the base tip. `fetch-depth: 2` fetches that commit and both parents.
* Simulation: merged `e7a196b` into `80a27ec` with `--no-ff`, exposed it as `refs/pull/1/merge`, fetched it with `--depth=2` into an empty repository and ran the step's command. `HEAD^1` = `80a27ec` (base), `HEAD^2` = `e7a196b`, and `git diff --name-only HEAD^1 HEAD -- tests/testthat` listed exactly the two test files the PR changes. Exit 0.
* Fork PR context: `pull_request` from a fork runs with a read-only token and no secrets. The step needs neither (git on the already-fetched merge commit, a local R script, an artifact upload, which fork PRs may do). `github.event_name` is `pull_request` for fork PRs. A PR with merge conflicts gets no merge ref and no CI run at all, so there is no partial case.
* Fallback: on push and schedule the list is not built and the script notes it (N6 wording); if `git diff` fails the list is removed and the same note appears.
* `basename()` on the list matches the CSV's file names; helper, snapshot and fixture paths under `tests/testthat/` cannot match a `test-*.R` name. Renames: `git diff --name-only` reports the new name (rename detection on by default), which is the name in the CSV.

## Contract sweep (item 4)

`main()` run with `OPAL_TEST_TIMES_BASELINE` pointed at each case; every case ends in a readable summary, none errors out of `main()`:

| Input | Result |
| --- | --- |
| Current CSV missing / empty file / header only | "No per-file test times were recorded." |
| Baseline missing / empty | Totals and table, note "No baseline ... changes are not shown" |
| Identical to baseline, empty changed list | +0%, no warning |
| File only in baseline (deleted) | Total compared with full baseline (-14%), no note (N2) |
| File only in head, 61 s | "new", per-file warning (correct) |
| Renamed 137 s file, in changed list | per-file warning with no time change (S2) |
| All-zero head / all-zero baseline | -100% / no percentage; no error |
| Partial results (failed run, 10 files) | "-89% against the baseline" with no note (N2) |
| `NA` or non-numeric seconds | "The report could not be produced: ..." (N3) |
| Non-ASCII file name (`test-données-é.R`), in changed list | correct row and matching |
| `|` in a file name | table row broken (N4) |
| Duplicate row | counted twice (N3) |
| Slow runner x1.26, unchanged | total warning (S1) |
| Changed list with CRLF and blank lines | `trimws()` handles it |

## Five areas

* **Bugs:** S1-S4, N1-N4 above.
* **Consistency:** CONTRIBUTING's budget section matches `OPAL_EXTENDED_TESTS` as merged in PR 324: `skip_unless_extended()` in `tests/testthat/helper-skip.R:22` checks `identical(Sys.getenv("OPAL_EXTENDED_TESTS"), "true")`, set only in `test-coverage.yaml:26`; used in `test-opal-baseline.R:79`. The 25% / 60 s / 15 files / artifact name in CONTRIBUTING match the script and the workflow. The pr-draft matches the diff and carries `Test-time rationale:` and "NEWS: none". Budget figure: D1.
* **Downstream:** nothing in `R/` changes; no export, documentation or fixture change. The oldrel and renv legs set `OPAL_TEST_TIMES_FILE` to `''`, so they take the unchanged path. `test-coverage.yaml` does not set the variable. `benchmark.yaml` (#319's area) and `_pkgdown.yml` (#248's) are untouched.
* **Test integrity:** `test-test-times-report.R` runs in CI: it appears in run 50018009822's CSV (`OPAL_SOURCE_ROOT` is set job-wide in `R-CMD-check.yaml:34` and in `test-coverage.yaml:23`), and in the local full suite below. It skips under plain `devtools::test()` without `OPAL_SOURCE_ROOT`, like the catalogue test. Its four tests cover thresholds, the new/changed rule, degradation and the top-15 limit; they need cases for S1 and S2's new behaviour. No existing test was changed or skipped.
* **Design questions:** D1-D3.

## Verification

* Full suite at `e7a196b`, `NOT_CRAN=true`, `OPAL_SOURCE_ROOT=/home/user/opal`, installed package: `[ FAIL 0 | WARN 32 | SKIP 5 | PASS 12046 ]` over 79 files. The skips are the usual ones (extended, benchmark, self-test, one wcpo_bet case). `test-test-times-report.R` ran: 4 tests, 10 expectations, none skipped or failed.
* Plain `R CMD check --no-manual --ignore-vignettes` of the built tarball, test variables unset: tests OK, `Status: 2 NOTEs`, both from before this PR (`.renvignore` hidden file; `head`/`tail` without `utils::` in `R/`, also in the hosted runs). No times CSV written. "checking for unstated dependencies in 'tests' ... OK".
* Hosted runs read: 50012900256, 50018009822, 50021763967 (jobs, logs; artifacts of the first two; the demo's artifact host was refused by this session's network).

## Fix check (c8fdaaa on fork `tmp-329-review-fixes`)

Scope: the fix diff `e7a196b..c8fdaaa` (6 files, +210/-53), a mutation check, the touched test file, and the edge cases the orchestrator listed.

**Result: S1, S2, S3 and N1-N6 fixed; S4's code is fixed but its test does not cover it (one should-fix: a missing test). One new nit.**

### Mutation check
Each fix reverted in a copy of `dev/test-times-report.R`, then `test-test-times-report.R` run against it (unmutated: 7 of 7 pass, none skipped):

| Reverted | Failing test |
| --- | --- |
| S1 normalisation (`speed <- 1`) | "runner speed differences do not warn, a uniform backstop does" |
| S1 raw 60% backstop | the same test |
| S2 growth condition on changed files | "a changed slow file warns only if it grew, a new one if over 60 s" |
| S4 rule (back to `is_new \| file %in% changed` with a diff) | **none: the mutant passes** |
| N2 baseline total over common files only (back to the full total) | none (the note is computed separately, so the test still finds it) |
| S3 file wall time (`tests/testthat.R`) | not testable in the suite; checked by hand below |

**F1 (should-fix). S4 has no test.** `tests/testthat/test-test-times-report.R:58-60` checks that a slow file *in the baseline* but not in the diff is not flagged, which passed before the fix too. The S4 case is a file *absent from the baseline* (a stale baseline) that is not in the PR diff. Failure scenario: a later edit restores `is_new | ...` and stale-baseline files warn on every PR again, with the suite green. Verified (mutant passes). Fix: add `stale <- rbind(b, data.frame(file = "test-merged-earlier.R", seconds = 90))`, `expect_equal(n_warn(e$test_times_report(stale, b, "test-r01.R"), "took"), 0)`, and the same with `NULL` gives 1 warning (already covered by the "without a PR diff" test).

**F2 (nit). The N2 total change is untested.** Add to the partial-run test: `expect_match(summary, "raw \\+0%")` for `b[1:6, ]` against `b`.

### S3 by hand
The fixed `tests/testthat.R` in a scratch test directory: the file with a 4 s file-level `Sys.sleep()` is recorded as `seconds` 4.02, `test_seconds` 0.01. With a deliberately failing test: exit 1 with the variable set and unset, output identical apart from timings, CSV written. Condition 2 still holds. On hosted run 50032955710 the wall-time and per-test sums agree to 1.7 s over 80 files (1085.8 against 1084.1 s), so the old baseline (per-test sums) is comparable with the new `seconds` (wall time).

### Edge cases (orchestrator's list and more)
`test_times_report()` on the real baseline; every case gives a readable summary, none errors:

| Case | Result |
| --- | --- |
| Fewer than 8 reference files (all but 5 of the files of 5 s or more changed) | speed 1, note "Fewer than 8 reference files" |
| All files changed | the same |
| PR deletes 6 files of 5 s or more | baseline total over the remaining files (812 s, +0%), note "6 baseline file(s) have no time in this run" |
| Baseline without a `seconds` column | `read_times()` gives NULL, note "No baseline ... was readable" |
| Speed ratio 0 (every current time 0) | speed reset to 1; "-100%", no warning |
| Reference baseline times all 0 | no reference files (they need 5 s or more), speed 1, note; the total warns (+1795% on a 52 s baseline), which is correct for such a baseline |
| Inf current times | "Inf s", a total warning; no error |
| Negative times | "-200%", no warning; no error |
| All current rows non-numeric | "0 s over 0 files" and notes for both |
| NA file name | the row is dropped, but the note says "missing or non-numeric time" (F3) |
| Slow runner x1.26, unchanged | speed 1.26, adjusted +0%, no warning (S1 fixed) |
| Slow runner, `test-opal-setup.R` touched (+2 s) | no warning (S2 fixed) |

**F3 (nit).** `dev/test-times-report.R` `clean_times()`: a row with a missing file name is reported as "a missing or non-numeric time". Say "a missing file name or time".

### Design note (no change asked)
When the speed is not estimated (a PR that changes most of the slow test files), the factor falls back to 1, so runner noise can trip the 25% total warning again. The note says why; that is acceptable. Optionally, in that case use only the raw 60% threshold.

### Other checks
* CONTRIBUTING: the thresholds match the code (normalised total 25%, raw 60%, new file 60 s, changed file 60 s and growth over max(15 s, 25%)); D1's figure (16 min of tests, 24 min for the job) is now stated; the refresh duty (maintainer at the benchmark refresh, and a PR that adds or removes files updates its rows) answers S4's documentation half.
* N1: `Rscript --no-init-file` is in the workflow. The hosted run 50032955710 ran the tmp workflow's copy, which still lacks the flag, so the flag itself has not run hosted; it is a standard Rscript option.
* Hosted run 50032955710 (`tmp-329-review-run`, push, success): one annotation, for `test-zz-demo-slow.R` (90 s, new); no total warning.
* The pull_request path is unchanged by the fix (same step); the earlier simulation stands.

## Fix check 2: Gemini fixes (763acb2..ca817ba on fork `tmp-329-gemini-fixes`)

**Verdict: go.** No blocking or should-fix findings; one nit.

1. **Mutations.** The report's test file, 18 tests, run against a mutated copy each time (unmutated: 0 failed, 0 skipped). Every mutant fails exactly one test:
   * the worker's `FILE_GROWTH_MIN_REL <- 0` (spot-check) fails "the changed-file thresholds hold at their boundaries";
   * the worker's `& !no_file` revert (spot-check) fails "a row without a file name is reported as such";
   * my S4 mutant (no path filter in `changed_test_files()`) fails "changed_test_files() keeps direct test files only";
   * my S5 mutant (no aggregation of repeated files in `tests/testthat.R`) fails the timing-reporter test;
   * my B1 mutant (no field-count check) fails "read_times() ... rejects shifted columns";
   * my DQ1 mutant (the `parallel_support <- FALSE` line removed) fails the timing-reporter test.
   S4 on a real git diff: a repository with `tests/testthat/test-données.R` and `_snaps/test-a.R`. By default git prints the name quoted and octal-escaped. With `-c core.quotepath=false` it prints it raw, and `changed_test_files()` returns only `test-données.R`.
2. **B1.** The committed `_test-times.csv` has 4 columns and 79 files, including `test-test-times-report.R`. Without its `#` lines it is byte-identical to run 50146780424's `test-times` artifact and to the CSV printed in that run's job log. The run was push, success, release leg; its test phase took 1207 s. A 3-column baseline with one 4-field row is refused: `main()` reports "No baseline ... was readable" and no warnings, and does not shift columns.
   * Nit: that note does not give the reason. CONTRIBUTING documents it, so it is enough; adding "(rows with differing field counts)" would help.
3. **B2.** `testthat::test_local()` on the fix checkout, filtered to the report tests, with no `OPAL_SOURCE_ROOT`: 18 tests, 61 expectations, 0 skipped, 0 failed, about 13 s on this 4-core container. It used `load_package = "installed"`; `devtools::test()` finds the root through the same `test_path("..", "..")`.
4. **DQ1 and DQ2.** DQ1 is caught by the mutation above. DQ2: `OPAL_TEST_TIMES_FILE`, the report step and the upload step are all gated on `r == 'release' && startsWith(os, 'ubuntu')`.
5. **R CMD check** of the built ca817ba tarball, run as CI runs it (`--no-manual --ignore-vignettes`, with `NOT_CRAN=true`, `OPAL_SOURCE_ROOT` and `OPAL_TEST_TIMES_FILE` set; `_R_CHECK_FORCE_SUGGESTS_=false` for this container):
   * tests OK, `Status: 2 NOTEs`, both from before this PR (`.renvignore`; `head`/`tail`). "checking for unstated dependencies in 'tests' ... OK".
   * The per-file CSV has 4 columns and 79 files.
   * `Rscript --no-init-file dev/test-times-report.R` from the checkout root, with a changed list, gave this summary: 1121 s over 79 files; raw -7% and adjusted +1% at speed 0.92 against the new baseline's 1200 s; the 15-row table with runner-adjusted changes; no warnings; exit 0.
