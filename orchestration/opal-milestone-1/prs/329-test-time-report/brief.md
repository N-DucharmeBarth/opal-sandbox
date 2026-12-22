# #329 test-time report: worker brief (wave 3 orchestrator, 2026-12-17)

Issue: upstream #329; the text is in `../../issue-draft-27-test-time-report.md`. Background: PR 324 (#321) profiled test time per file and added `OPAL_EXTENDED_TESTS`. See its notes, `../321-wcpo-bet-baseline/notes.md`, on sandbox branch `claude/opal-milestone-1-321-wcpo-bet-baseline`, and the devlog entry `2026-12-17-opal-pr-324-sc22-bigeye-fixture.md`.

Base: upstream `dev` 80a27ec or later.
* Fork branch: `329-test-time-report`.
* Sandbox branch: `claude/opal-milestone-1-329-test-time-report`.

Two other milestone 1 PRs run in parallel and touch nearby files: #319 (the benchmark harness and `benchmark.yaml`'s smoke profile) and #248 (a vignette, `_pkgdown.yml`). Don't edit those areas. If you need to edit `.github/CONTRIBUTING.md`, keep it to one short section.

## Target (checkable)
1. **Per-file durations on every PR, from the test run CI already does.** Do not run the suite a second time.
   * The release `R CMD check` job runs the tests through `tests/testthat.R`. Find a way to record per-file times there, for example:
     * a reporter that writes a CSV when an environment variable is set;
     * or testthat's own timing output, parsed from `tests/testthat.Rout(.fail)` in the check directory.
   * Write a table of the 15 slowest files, with the change against dev, to `$GITHUB_STEP_SUMMARY`, and upload the CSV as an artifact.
2. **Dev baseline:** either the latest dev push run's artifact, if a fork PR's read-only token can download it, or a committed `tests/testthat/_test-times.csv`, refreshed with the benchmark baselines. Choose one and justify it in the design message.
3. **Soft check:** a `::warning::` annotation, never a failure, when the suite total grows by more than about 25% against dev, or when a new or changed test file takes more than about 60 s. The PR text then carries `Test-time rationale:`; document that.
4. **Budget** in `.github/CONTRIBUTING.md`, in one short section:
   * about 15 min for the release check job;
   * heavy end-to-end tests behind `OPAL_EXTENDED_TESTS`, which only test-coverage sets;
   * prefer cached builds and the smaller bundled models.
5. **Acceptance demo:** on a throwaway `tmp-329-*` fork branch, a 90-second test file produces the warning, and the job still passes. Fork Actions are enabled. Check which workflows run on fork pushes, and use a temporary push-triggered workflow if needed. It never goes into the PR. Report the run ID.

Out of scope: `render-rmarkdown.yaml`'s cost on fork pushes (a #248 finding). Mention it in the notes, but don't change it.

## Rules
* Send a short early design message, then wait for my answer. Cover:
  * how per-file times are captured without a second test run;
  * the baseline source;
  * where the summary and the warning are produced;
  * the files you will change.
* R set-up: `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1` from sandbox main, in the background. Read the brief with `git show`, without switching that checkout.
* Push the PR branch only until the pre-PR review. After any review, fixes go to `tmp-*` fork branches only.
* Before reporting ready: run the full suite with NOT_CRAN=true and OPAL_SOURCE_ROOT set, and R CMD check. The NEWS entry, if any, goes in pr-draft.md.
* No `code-review` skill. Report to the orchestrator (session_01DnfY2KFsN352tQp3kpf3R6) with send_message, and never quote external text.
