# Pre-PR review: #350, branch `350-attach-retry` (reviewer prompt v2)

* Head `e268f7ec`, base `upstream/dev` `12864ad3`; also reviewed merged onto
  current dev `b69f483b` (merges cleanly; all runs below used that merge,
  installed in `/tmp/lib-pr`, against dev `b69f483b` in `/tmp/lib-dev`).
* R 4.6.2 (prebuilt env), Linux. Scripts in `review-scripts/` next to this file.
* Decisions applied: (1) retry only, no harvest cap; (2) public
  `opal_attach_fit()` unchanged, successful attach bit-identical; (3) retry
  only after the fresh-start attach errors, and says so; (4) OSA and
  simulation invariant on a retried random-effect fit; (5) fit paths.

Summary: **0 blocking, 4 should-fix, 6 nits, 2 design questions.** The
change does what the issue asks: the io-yft result reproduces, every path in
decision (5) retries correctly, a successful attach is bit-identical to dev,
fixed-effect fits are untouched, and OSA/report on a retried fit match a
plain one. The should-fix items are about the retry leaving no trace, docs
that say the opposite of the code, no test of the `opal_fit()` wiring, and
two claims in the PR text that the measurements contradict.

## Findings

### Should-fix

**S1. A retried fit is indistinguishable from a plain one, yet behaves
differently afterwards (verified).** `R/opal-lifecycle.R:164-169`.
The retry is only a `message()`. Nothing is stored in
`fit$diagnostics$optimisation`, and `opal_multistart()` (which records each
start's *warnings*, `R/opal-multistart.R:340-346`) does not record it either.
But a fit that needed the retry:
* has a path-dependent `last_par_best` (differs from the plain fit by
  1.6e-9 on opakapaka, 1.8e-9 on the small model), which is exactly what #261
  and the `opal_attach_fit()` docs promise does not happen;
* cannot be re-attached with the public `opal_attach_fit()`, neither to
  itself nor (the cache pattern of `vignettes/io-yft-new-interface.qmd:439`,
  `data-raw/generate-io-yft-fits.R:326`,
  `dev/generate-object-portability.R:17`) to a fresh object with the stored
  `opt`.

```r
# review-scripts/11.R (opakapaka, rdev_y random, inner Newton maxit = 2 so the fresh attach fails)
y   <- opal_obj(inputs$data, inputs$parameters, inputs$map, random = "rdev_y",
                makeadfun_args = list(inner.control = list(maxit = 2L)))
fit <- opal_fit(y, check = FALSE)
#> The final attach from the configured random effects failed (`obj` does not reproduce `opt$objective` at `opt$par`.); retrying from the fitted random effects.
any(grepl("retr|attach", names(unlist(fit$fit$diagnostics))))   #> FALSE
opal_attach_fit(fit, fit$fit$opt, check = FALSE)
#> ERROR: `obj` does not reproduce `opt$objective` at `opt$par`.
opal_attach_fit(y, fit$fit$opt, check = FALSE)
#> ERROR: `obj` does not reproduce `opt$objective` at `opt$par`.
opal_read(<saved fit>)   #> ok (rebuilds from the stored modes)
# review-scripts/04.R (small model, forced first failure)
identical(within(plain$fit$diagnostics$optimisation, rm(elapsed)),
          within(retried$fit$diagnostics$optimisation, rm(elapsed)))   #> TRUE
```
On dev both re-attaches fail the same way, and so does the fit itself, so
nothing regresses. But a user who saves the fit (or its `opt`) cannot later
find out why re-attaching fails. Suggested fix: record the retry in the
optimisation record, e.g. `optimisation$attach <- list(retried = TRUE,
error = conditionMessage(e))`. Diagnostics are not part of the fit identity,
so a successful attach stays bit-identical. List it in `opal_fit()`'s
optimisation-record docs and add one sentence to `opal_attach_fit()`'s
description: a fit that `opal_fit()` attached through the retry may not
re-attach from the configured random effects.

**S2. The comment and test title say the opposite of what the code does,
and `opal_fit()`'s docs do not mention the retry (verified by reading;
DESIGN §6.12).**
* `R/opal-lifecycle.R:463-464`: "The attach runtime starts its inner
  optimisations from the modes found here, not from the configured random
  effects." It starts from the configured random effects and uses the modes
  only for the retry.
* `tests/testthat/test-attach-random-start.R:1`: the title "opal_fit's attach
  starts its inner optimisations from the fitted modes" has the same error.
* `R/opal-fit.R:489-494` (roxygen of `opal_fit()`): it says a refit starts
  each inner optimisation from the configured random effects "as a first fit
  does". It should add that if the final attach fails from there, it is
  retried once from the modes found by the optimisation, with a message.
* `R/opal-lifecycle.R:132-133`: the comment says the retry happens "because
  the inner optimisation does not converge". It happens on any error (see N3).

Fix: reword the comment and the test title, add the sentence to `opal_fit()`'s
`@details` and re-document.

**S3. Nothing tests the `opal_fit()` wiring; a mutation that removes it
survives (verified).** With `.opal_optimise_attach()` changed to
`random_start = NULL` (dev behaviour), `test-attach-random-start.R`,
`test-random-effect-validation.R`, `test-opal-phases.R` and
`test-attach-diagnostics.R` all pass. Both new tests call the internal
`.opal_attach_fit()` directly. The first mocks `opal_fit` so that every
attempt fails, so it never shows a retry that *succeeds*. The brief asked for
"a fast test on a small model where the fresh start is made to fail".
* Natural failure: `opaka_inputs()` (rdev 0, `log_sigma_r` mapped off) with
  `makeadfun_args = list(inner.control = list(maxit = 2L))`. It errors on dev
  and completes through the retry on the PR (objective 1863.90978826), but
  takes about 70 s (`review-scripts/13.R`). `small_opal_object(TRUE)` does not
  fail for maxit 1-3.
* Fast alternative: through `opal_fit(small_opal_object(TRUE))`, mock the
  legacy `opal_fit` to fail on the first `obj=` call only and otherwise call
  the original (a counter in `local_mocked_bindings`). Then assert: the fit
  completes; the message appears; the second attempt's
  `obj$env$last.par.best[random]` equals the optimising runtime's modes, not 0;
  `fit$opt` is identical to an unforced fit's. (`review-scripts/04.R` does
  this outside testthat; with the S1 fix, also assert the record.)

**S4. Two claims in `pr-draft.md` are wrong (verified; found in pass 2).**
* "Small model with a forced retry: `last_par_best` identical to the plain
  attach (max abs difference 0 ...), so simulation and OSA ... are
  unaffected by construction". Through `opal_fit()` with a forced first
  failure, `last_par_best` differs from the plain fit by **1.76e-9** (small
  model, `04.R`) and **1.65e-9** (opakapaka, `07.R`); `fit$opt` is identical.
  The worker's zero probably comes from calling `.opal_attach_fit()` with
  modes from a separate plain attach, not the optimising runtime's. The
  invariant still holds in practice (OSA residuals equal to print precision,
  report within relative 1.7e-9), but it is close, not "by construction", and
  "the attached state, which is unchanged" is false after a retry. Reword:
  after a retry `last_par_best` can differ in about the 9th significant
  digit; report and OSA agree to that precision (give the measured numbers).
* "a length mismatch is not retried": it *is* retried. The length check runs
  inside the retry, after the first attempt failed (N4).
* Not checked by this review: the full-suite count (12628/0/57) and the
  R CMD check result. The io-yft numbers agree (objective 12429.26447; 114 s
  in total here against 193 s there, which is machine-dependent).
* The base is now `b69f483b`: rebase before opening (it merges cleanly).

### Nits

**N1. Message punctuation (verified).** The inner message ends in a period
and is wrapped in parentheses, which gives "... at `opt$par`.); retrying from
the fitted random effects." With the BLAS note appended it can run to several
sentences inside the brackets. Suggest: "The final attach from the configured
random effects failed: <msg> Retrying from the fitted random effects."

**N2. When the retry also fails, the error does not say that both attempts
failed (verified, `review-scripts/10.R`).** The user sees the message, then
the retry's plain error (`forced attach failure`). Suggest catching it and
re-raising with "... and again from the fitted random effects: <msg>",
keeping the class.

**N3. Any error is retried (plausible, minor).** Deterministic failures (a
layout or bounds error, or the BLAS diagnosis) also rebuild a second runtime
and fail again. In practice `opal_fit()` cannot produce layout or bounds
errors here, so this is mostly cost and a misleading message. Narrowing the
retry is optional; fix the comment (S2) either way.

**N4. `random_start`'s length is checked only after a failed first attempt,
with `stopifnot()` (verified by reading).** The test comment "no retry of a
length error" (`test-attach-random-start.R:33`) is inaccurate: the length
error comes *from* the retry. This is internal only. Check the length before
the first attempt, or fix the comment.

**N5. A test leaks the retry message to the console (verified).** The
`random_start = modes[-1]` expectation (`test-attach-random-start.R:37-38`)
is not wrapped in `expect_message()`/`suppressMessages()`, and the message is
printed during `devtools::test()`.

**N6. The retry costs a full rebuild (verified on io-yft).** The retry builds
a new runtime (tape plus Hessian taping), not just one evaluation. On io-yft,
the fresh attach errored after 57 s and the retry finished at 114 s (57 s),
not the 4.5 s of the issue's evaluation-only row. Any time quoted in the PR
text should be the measured attach time.

## Design questions (never blocking)

**Q1. No public route to a retried attach.** Decision (2) keeps
`opal_attach_fit()` unchanged, so the only way to re-attach a fit that needed
the retry is to refit. Custom-optimiser and cache workflows
(`io-yft-new-interface.qmd`, data-raw generators) would need one if a
bundled random-effect model ever hit this. Options for later (stage 1b, with
#351): an exported `random_start =` (or `inner_start = "modes"`), or an error
hint in the non-finite/"does not reproduce" error saying that `opal_fit()`
retries from the modes.

**Q2. Retry from the fitted modes, or reuse the fresh-start runtime.** The
retry discards the first runtime and tapes again (N6). Reusing it with the
modes set would save the build time on large models (57 s on io-yft), at the
cost of a runtime whose RTMB state went through a failed inner solve. Worth a
measurement before 1b.

## Entry-path table

The behaviour change is reached only through `opal_fit(<opal_obj>)` →
`.opal_optimise()` → `.opal_optimise_attach()`.

| Entry | Reaches the retry? | Tested here | Result |
| --- | --- | --- | --- |
| New configuration (`opal_config()` + `opal_setup()` + `opal_obj()`) | yes | io-yft RE config, through `.opal_attach_fit()` with the study's optimum (`06-ioyft.R`) | fresh attach error at 57 s; retry objective **12429.2644727** (PR claims 12429.26447); re-evaluated from the stored fit 12429.2644727 |
| `opal_obj()` from inputs (bundled opakapaka) | yes | forced failure (`07.R`) and natural failure, maxit 2 (`01.R`, `11.R`) | dev errors, PR completes; opt identical to the plain fit |
| `opal_from_legacy()` / legacy preset | yes (same `opal_fit()` path) | not run separately | plausible-clean: same code path |
| `init_from()` | yes (start values only) | not run separately | plausible-clean |
| `opal_read()` of a stored retried fit | rebuild, not the retry | `04.R`, `11.R` | reads; `last_par_best` identical; rebuild starts from the stored modes (`.opal_obj_make_runtime()`'s fitted branch) |
| `opal_from_fit()` / legacy `opal_fit(data, obj, opt)` | no | by reading | unaffected |
| Bundled models | opakapaka yes; io_yft yes when random; wcpo_bet/opal_baseline only if made random | opakapaka, small model | see above |
| Sandbox case-study converters | yes, via `opal_fit()` | not run | plausible-clean |
| Public `opal_attach_fit()` | no (decision 2) | forced failure (`04.R`) | errors, no retry (as intended) |
| Fixed-effects fit | no (`random_start = NULL`) | forced failure (`04.R`) | errors with the forced error, no retry: untouched |
| Phases (`opal_phases(b, rdev_y = 2)`) | yes (last phase's runtime) | `04.R` | retried, completes |
| `opal_fit(fitted, start = )` refit | yes | `04.R` | retried, completes |
| `opal_update(fitted, control = )` then `opal_fit()` | yes | `04.R` | retried, completes |
| `opal_multistart()` / `opal_jitter()` | yes, per start | `04.R` | retried, completes; **not recorded in the table** (S1) |
| `opal_profile()` (`opal-sensitivity.R:82,175`) | yes, via `opal_fit()` | by reading | retries per candidate; the message prints per candidate |
| Shared / mapped random effects (`map$rdev_y` factor) | yes | `10.R` | lengths match; retried, completes |
| Random effects all mapped off | no (`env$random` empty) | `04.R` (first attempt) | no retry, as it should be |

## Caller sweep

| Changed item | Reader/writer | Verdict |
| --- | --- | --- |
| `opal_attach_fit()` (now a wrapper) | `R/opal-sensitivity.R:80` (no active parameters) | not affected: same behaviour |
| | vignettes `io-yft-new-interface.qmd:188,439`; `dev/vignettes/bet.qmd:599`; `dev/generate-object-portability.R:17`; `data-raw/generate-io-yft-fits.R:326`, `generate-assessment-example.R:19` | not affected (no retry, unchanged); see S1/Q1 for retried fits |
| | tests (`converged-at-bounds`, `osa-residuals`, `opal-compare`, `opal-object`, `opal-phases`, `random-effect-validation`, `projection-workflows`, `attach-diagnostics`, `io-yft-new-interface-refined`) | not affected; `random-effect-validation` and `attach-diagnostics` run: pass |
| `.opal_attach_fit()` (new) | `.opal_optimise_attach()` only | affected (intended) |
| `.opal_optimise_attach()` | `.opal_optimise()` only (`opal_fit`, multistart, profile, phases via it) | affected (intended); comment wrong (S2) |
| `x$fit$last_par_best` (now path-dependent after a retry) | `.opal_obj_make_runtime()` (`opal-object.R:481-490`, 1e-6 tolerance), `opal_check()` (`opal-lifecycle.R:875`), `opal-io.R:45`, `.opal_residual_result()` | rebuild from the stored fit works (verified); OSA/report match (below) |
| retry message | none (not a condition class) | `opal_multistart()` does not capture messages (S1) |

## Simulation and OSA invariant (decision 4)

* Small model (`small_opal_object()`, rdev random, forced first failure,
  `review-scripts/04.R` and `05`): OSA residuals identical to print precision
  (0.0004772638, -0.000455534 both); report max relative difference 1.8e-9.
* Opakapaka (rdev random, forced first failure, `07.R`/`09.R`): `fit$opt`
  identical; `last_par_best` max |diff| 1.6e-9; every numeric `opal_report()`
  element within relative 1.7e-9 with identical NA patterns. `opal_check()`
  gives the same outcome for both (fails on max gradient 0.0011 > 1e-3, same
  for the plain fit: pre-existing). The opakapaka OSA comparison was still
  running at the time of writing (random-effect OSA is slow: over 20 min);
  the result will be appended if it finishes.
* Simulation: `opal_rtmb(fit)$simulate()` errors for opakapaka with
  `rdev_y` random **on dev as well** ("number of items to replace is not a
  multiple of replacement length" in `do_dynamics`). So simulation of a
  random-effect fit cannot be compared, retried or not. This is pre-existing
  and outside this PR, but worth an issue (`review-scripts/08.R`;
  three call forms all fail on dev).

## Checked and clean

* A successful random-effect attach is bit-identical to dev: an opakapaka
  `opal_fit()` on dev and on the PR gives identical `fit$opt` and
  `last_par_best` (`identical()` TRUE).
* #261's test (`test-random-effect-validation.R`) passes unchanged on the PR.
* The retry happens only after an error; the public function never retries;
  fixed-effect fits never retry.
* The inner start really is taken from `last.par.best[random]`:
  RTMB/TMB's `random.start` default is `expression(last.par.best[random])`,
  and the natural maxit-2 failure is fixed by the retry, so the start
  takes effect.
* The cache is not left suspended after a failed first attempt
  (`.opal_cache_suspended()` restores the state with `on.exit`); each attempt
  builds a fresh runtime.
* Touched tests from a fresh checkout with plain `devtools::test()`, no
  environment variables: 2 + ~45 expectations pass, nothing skips.
* No paths, encodings or quoting that would differ on Windows or macOS; no
  Rd changes in the diff.
* io-yft measured result reproduced (table above).

## Pass 2: tests and the worker's claims

* Would an existing test catch the pass-1 findings? S1: no (no test looks at
  the record). S2: no (docs). S3: it *is* the missing test. N1/N2: no; the
  first test's `expect_message(..., "retrying ...")` only matches a
  substring. N4/N5: visible in the test file itself.
* Mutation checks:
  * `random_start = NULL` in `.opal_optimise_attach()` (no retry from
    `opal_fit()`): **survives** all of `attach-random-start`,
    `random-effect-validation`, `opal-phases`, `attach-diagnostics` (S3).
  * The `.opal_attach_fit()` retry itself: the mock test would fail if the
    handler were removed (it expects two starts and the message): caught.
* Test leaks and weakened assertions: no existing assertion weakened
  (`test-random-effect-validation.R` unchanged); one message leak (N5).
* The worker's tests "error on dev" only because `.opal_attach_fit` does not
  exist there, not because of the behaviour (S3).
* Claims checked: S4 above.

## Earlier reviews

No earlier review file exists for this PR (only `brief.md`): every finding above is **new**.

## Addendum (2026-12-19, after the orchestrator's request): opakapaka OSA

The full `opal_osa()` on the opakapaka random-effect fit did not finish in
75 min. The CPUE-only `oneStepPredict()` over all rows did not finish in
25 min either: it takes about 13 s per observation. So I compared the same
call that `opal_osa()` makes for random-effect CPUE (`oneStepPredict(...,
"cpue_log_obs", method = "oneStepGeneric")` on `opal_rtmb(x, fresh = TRUE)`)
on the first 3 CPUE observations, plain fit against retried fit
(`review-scripts/24.R`):

| obs | plain | retried |
| --- | --- | --- |
| 1 | 0.1332819 | 0.1332819 |
| 2 | 0.1683015 | 0.1683015 |
| 3 | 0.3176129 | 0.3176129 |

Max |difference| 2.8e-13 (relative 1.7e-12). Together with the small
model's full `opal_osa()` (identical residuals) and the report comparison
(relative 1.7e-9), the OSA invariant holds after a retry. The composition
OSA residuals of opakapaka were not compared (too slow).

Simulation: the random-effect `simulate()` failure is pre-existing on dev and
explained in `orchestration/opal-milestone-1/issue-draft-35-simulate-random-effects.md`
(cause: the random deviations are used in the dynamics before the `dnorm()`
that fills them under `simulate()`; a fix that moves the recruitment priors
up was verified in the sandbox). With that fix applied, simulation of a
retried fit could be compared; this was not done here.

## Fix check (2026-12-19): fork `tmp-350-review-fixes` at `45e327ea`

The branch is rebased on dev `b69f483b` (dev is an ancestor). Scripts:
`review-scripts/mut.py`, `30.R`-`32.R`.

**Verdict: ready.** Every finding is fixed or answered in the PR text; each
fix's mutation is caught; the full suite is green; fits without a retry are
unchanged in content, identity and memory.

| Finding | Fix | Check |
| --- | --- | --- |
| S1 no trace | `fit$diagnostics$optimisation$attach = list(retried = TRUE, error = <first error>)`, only after a retry; docs in `opal_fit()` and `opal_attach_fit()` | natural retry (opakapaka, inner maxit 2) stores it; it survives `opal_save()`/`opal_read()`; `opal_compare()` and `opal_phase_records()` accept the fit. Mutation (line removed): caught |
| S2 docs/comments | comment at the `.opal_optimise_attach()` call, the `.opal_attach_fit()` comment, test title and `opal_fit()` roxygen corrected; Rd regenerated | `roxygen2::roxygenise()` on the branch: no diff |
| S3 wiring untested | new test through `opal_fit(small_opal_object(TRUE))`, mock fails the first attempt only | mutations caught: `random_start = NULL` and retry from zeros |
| S4 PR text | `pr-draft.md` (cbc3f208) | claims now match the measurements (1.65e-9/1.76e-9 "about 1.7e-9"; length error from the retry; io-yft 114-193 s) |
| N1 message | "... failed: <msg> Retrying from the fitted random effects." | seen in a natural retry; mutation (old text): caught |
| N2 both failed | the retry's error is re-raised naming both attempts | mutation (wrap removed): caught. Minor: the re-raised error is a plain `simpleError` (the original class is not kept; nothing reads it today) |
| N3 any error | comment now says "errors (the inner optimisation fails ..., say)"; PR text states it | ok |
| N4 length check | test comment corrected; the check still runs in the retry (internal only) | ok |
| N5 message leak | `suppressMessages()` added | no output from the test file |
| N6 cost | PR text gives the measured times | ok |

Removing the retry entirely is caught too, and the unmutated file gives 0
failures out of 19 expectations.

**Fits without a retry, `opal_fit()` on opakapaka, fix branch against dev
`b69f483b`** (`30.R`/`31.R`; `elapsed` excluded from the comparison):

| model | `fit` identical | identity identical | `attach` field | `object.size` | serialized bytes | time | max memory |
| --- | --- | --- | --- | --- | --- | --- | --- |
| fixed effects | TRUE | TRUE | absent | 183648 = 183648 | 108753 = 108753 | 2.0 s vs 2.0 s | 336 vs 336 Mb |
| `rdev_y` random | TRUE | TRUE | absent | 161288 = 161288 | 96943 = 96943 | 97.9 s vs 90.3 s (dev first) | 345 vs 335 Mb |

The random-effect time and memory differences are run-to-run noise in this
shared container (the fix branch was faster).

**Tests**
* `test-attach-random-start.R`: 19 expectations pass.
* Full suite, plain `devtools::test()` without environment variables:
  13739 expectations, 0 failures, 0 errors. The 21 skipped tests are all
  opt-in gates (16 extended, 2 self-test, 1 benchmark, 1 installed-package,
  1 wcpo_bet data), none in the touched files.
* R CMD check: not re-run here (the worker reports 0/0/2 NOTEs already on
  dev).

The worker's 58-skip count and mine differ because of what is counted
(expectations against tests), not because of a failure.

Open (not blocking): the PR text could point to the simulate issue draft
(`orchestration/opal-milestone-1/issue-draft-35-simulate-random-effects.md`)
instead of only saying the failure is pre-existing.
