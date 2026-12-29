# Status: stage 1b from #301 on

Newest at the bottom. Choices of the user have the word DECISION.

* 2026-12-25: started, by the user's message. `HANDOVER.md` and the brief copied from the first 1b
  session. Checked against the code (`300-likelihoods` 3db7469e, `dev` ca85ff29): corrections at the
  top of `HANDOVER.md`. That session finishes #300; its branches are not touched here.
* 2026-12-25: first fits on the new engine, legacy preset: three bundled models end at 0.2.0's
  optimum. Details and two false alarms explained: `prs/301-object-workflow/design.md`, section 2.
* 2026-12-25: design of #301 reviewed (29 findings, 14 must-fix, all taken) and revised: six pull requests, A to D.
  Running: worker on A (`301-one-tape-builder`), author of the hand-worked tests.
* 2026-12-25: #409 fixed on the fork, `409-len-mid-workspace` 880cb8c6; its test fails on `dev` at each refusal. Whole suite
  running; not ready to open.
* 2026-12-25: #411 (memory with random effects) taken over from the milestone 1 session. Ask the user, after the
  first question: also for today's engine?
* Questions for the user, one at a time: (1) when the new engine becomes the default (design of #301, section 3; asked
  2026-12-25); (2) #411 for today's engine; (3) #360 as a pull request of its own.
* 2026-12-25: #301: hand-worked tests written (96, no engine yet), 16 questions ruled on (design, section 11). #409: whole suite (40,651 checks, 0 failures) and package check pass; review running.
* 2026-12-25: review of #409: 4 should-fix, 3 nits. All taken but one (the NEWS sentence stays under 0.2.9001, where it is true).
  Older saved fits are now covered too. Tests that touch the fixes are being run again.
* 2026-12-25: found beside it: any missing field of a data list can come from the workspace (`issue-draft-01-fields-from-workspace.md`,
  reproduced for 16 fields). For the user to post. Ends with #309.
* 2026-12-25: #409 ready at bc6ecfb2. The reviewer's fix check found that my fix refused sound older fits; corrected as proposed,
  with a test; 48 files that touch it: 7,307 checks, 0 failures. Merges with #300 without conflict. Opens with `open-pr.sh 409`.
* 2026-12-25: #301 part A built (`301-one-tape-builder` 9e918f7a): whole suite 40,649 checks, 0 failures; two mistakes that no test noticed now have one. Read by me; package check and a fresh review running.
* 2026-12-25: #301 part A ready at 03ba3807: package check passes; the review found no difference from `dev` and one more unnoticed mistake (MCMC started from the start values), which now has a test. Opens with `open-pr.sh 301a`.
* 2026-12-25: #316 started (setup reports every problem at once), brief in `prs/316-setup-hardening/`.
* 2026-12-25: #316 built (9 commits, local); whole suite 44,715 checks, 0 failures. Package check and an Opus review running.
* 2026-12-25: **question for the user (4), not asked yet:** a Dirichlet-multinomial fleet whose `length_comp_theta` row was deleted is
  fitted with theta = 1, fixed, without a message. Checked by me on `io_yft_obs` (default preset, start values, dev): all 16 rows deleted,
  308 -> 292 parameters, objective 18,218.64 -> 18,192.85. Recommendation: `opal_setup()` refuses it and names the fleet and the command
  (`parameter_values(..., estimate = TRUE)`, or `weights(distribution = "multinomial")`). It would refuse a model that runs today, so it is the user's call.
  Dropped rows of `initial_f` (unfished start), `index_creep` (no creep) and `initial_deviation` (none) mean what a user would expect: left as they are.
* 2026-12-25: #316: package check passes. Review: nothing newly refused that ran, but one mistake gives several problems in 4 cases; all 10 points back to the worker (`prs/316-setup-hardening/review.md`).
* 2026-12-25: #316: ten points fixed (ee3ea7ce, suite 44,945 checks, 0 failures); fix check and package check running.
* 2026-12-25: #316 fix check: 4,806 configurations, accepted inputs identical; the last points fixed by me (names with accents from
  `read.csv()`, two missing tests, limits of the fuzz test per model). Whole suite, mutations and package check running on the final code.
* Later, own small pull request (changes which parameters are free): `index_extra_sd` of an index with `use = FALSE` stays estimated, without a message.
* 301 B1: the new engine's records sort fleet and index names with method "radix"; after #316 setup marks them UTF-8, stored v6 configurations are not marked.
* 2026-12-25: the user's words, passed on by the first 1b session: #300 stays with it, this session takes over with #301. As planned.
* 2026-12-25: **my mistake:** my suite runs did not set `NOT_CRAN=true`, so about 324 `skip_on_cran()` tests were left out for #409, #301 part A and
  my last run of #316 (the #316 worker's runs had them). Both opened-for-the-user branches are on hold in `open-pr.sh` until the 37 files pass with it.
* 2026-12-25: the 37 files with `skip_on_cran()` tests pass with `NOT_CRAN=true` on all three branches (409: 9,011 checks, 301a: 9,011, 316: 9,549; 0 failures).
  Hold lifted. **#316 ready at 4dac4085** (whole suite 44,953 checks, 0 failures, 32 skipped; package check passes; its three last mutations are caught).
  `rt.R` now sets `NOT_CRAN`; every brief says it from now on.
* 2026-12-26: the user asked for a review of the two ICCAT case studies against opal's plan: `iccat-review/README.md`, with a prototype.
  Selectivity by length averaged within an age is a gap that the new engine repeats and no issue covers; proposal: a pull request of its own in
  stage 1b (`issue-draft-02-length-within-age.md`). Harvest limit: covered by #351, with one addition. **Waits for the user's answer.**
  The question on the new engine as default: the user will come back to it, do not ask again.
* 2026-12-26: **DECISION** (user): selectivity by length keeps its curve within an age, in stage 1b, own pull request after #300, default preset only.
  The user posts `issue-draft-02-length-within-age.md` in a day or so. Rules on fork branch `tmp-length-within-age` (ENGINE-SPEC R58); `prs/length-within-age/`.
  Running: code, and hand-worked tests by a second worker.
* 2026-12-26: length within age: built and pushed to `tmp-length-within-age` (c57977e6), agrees with SS3 for both ICCAT stocks; whole suite and review running.
* 2026-12-26: length within age ready at ee7ab0d7 (suite 47,284 checks, 0 failures; review in; gradient 0-4% longer as a rule). Waits for #300 to merge and for the number of the issue that the user posts; then rebase, whole suite again, `<issue>-length-within-age`.
* 2026-12-26: Gemini prompts written for #409, #301 part A, #316 and length within age (`prs/<branch>/gemini-review-prompt.md`; set-up lines tried). They were missing, though
  ORCHESTRATION asks for one before each code pull request opens; the user was told the first three were ready to open. Heads frozen: bc6ecfb2, 03ba3807, 4dac4085, ee7ab0d7.
* 2026-12-27, 07:13Z, from the first 1b session: Gemini found nothing blocking in #300; its freeze is over and the head changes today (on `dev` ca85ff29; final head announced for about 13:30Z).
  Two repairs: residuals of compositions with random effects take p at the mode given the earlier bins (residual functions only); `setup_dirichlet_zero` waits for #301.
  * **New task for #301:** `setup_dirichlet_zero` is held back for a model that the 0.2.0 engine runs, unless its own data have an empty bin too; #301 turns it on, like `setup_share_conflict`.
  * Length within age: move onto the new head when it is announced; the residual functions changed there, so check them again under `"selected"`. Its Gemini prompt names fixed commits and stays valid.
* 2026-12-27: issue posted by the user: **#417**. Branch now `417-length-within-age` (2c25f5b8: ee7ab0d7 with the number in the text; `tmp-length-within-age` is superseded), folder `prs/417-length-within-age/`. The user has the Gemini prompts of #409, #301 part A and #316.
* 2026-12-27, 07:23Z, from the milestone 1 session: it told the user to hold the Gemini review of #417 until #300 is merged and #417 is rebased. Agreed: one review, on the final code, and nothing is lost,
  because #417 cannot open before #300. The prompt gets the new commits then. Open pull requests of that session: 416 (0.2.9002, a new NEWS heading) and 418 (benchmark baseline); it says both merge with our three.
* 2026-12-27: #300 final head d8becfe0 (on `dev` ca85ff29; the user opens the pull request). **#417 moved onto it: 5bed7733**, no conflicts, code unchanged. Whole suite: 173 files, 47,467 checks,
  0 failures, 37 skipped (extended or optional). The new residuals with random effects run with the length curve in #300's own tests against integration (shares differ by up to 0.009 from the average form there).
  After #300 merges: #417 onto `dev`, new commits in its Gemini prompt, then the prompt to the user.
  * **#301, new task:** remove `.opal_adapter_dirichlet_zero()` and its handler (`R/opal-setup.R`) and the restart (`R/engine-records.R`), so that `setup_dirichlet_zero` is reported.
  * **#312, new task:** the help of `opal_osa()` states the limit in ENGINE-SPEC R7 (two values of the random effects that fit equally well) and the cost per bin.
* 2026-12-27: Gemini reports of #316, #409 and #301 part A received (`prs/<branch>/gemini-review.md`, `gemini-triage.md`). Fixes on `tmp-316-gemini` 8265dbd1, `tmp-409-gemini` 64881ed3, `tmp-301a-gemini` 60861490;
  Claude review of the fixes and the whole suites of 316 and 409 running. The pull request branches move after both. Follow-up issue: `issue-draft-03-setup-gaps.md`. #417 on #300 d8becfe0: extended tests 4,466 checks, 0 failures.
* 2026-12-27, 14:17Z: `dev` is 31d9c9fb (416 and 418 merged); #300 open as pull request 419 at d8becfe0.
* 2026-12-27: review of the fixes after Gemini: #409 (0d36c307) and #301 part A (005f895d) sound; #316 needed two more rounds (labelled numbers refused; the rule that keeps a mistake in `parameters`
  from being reported again for `phases`), now 7c348e36, last check and whole suites of 316 and 409 running (scratch `suite.sh`).
* 2026-12-27: pull request branches moved to the reviewed fixes: 409 0d36c307, 301a 005f895d, 316 453de798 (whole suites, extended tests and package checks pass). The user opens them with `open-pr.sh all`. The three and #417 merge one after another without conflict.
* 2026-12-27: opened by the user: **420** (#409, 0d36c307), **421** (#301 part A, 005f895d), **422** (#316, 453de798). This session cannot read upstream's checks (`gh api` refused, git only): the user runs
  `check-prs.sh 420 421 422`, which only reads, and pastes the report.
* 2026-12-27, 19:15Z, from the milestone 1 session: its monitor session can read upstream's checks and sends the results for 420, 421 and 422; `check-prs.sh` is the fallback. #300 (419) is green and waits for the user's merge.
  423 open (benchmarks time the Opakapaka build on pull requests). **#301, new task** (relayed as the user's decision of today): add `io_yft_makeadfun` to the benchmarks when they run on the new engine.
* 2026-12-27: CI monitor of this job, asked for by the user: session_01DnfY2KB9boEqVvwdadVyGp (Haiku, opened on the upstream repository, which is what lets it read the checks; read only; brief in
  `prs/ci-monitor/brief.md`). It watches 420, 421 and 422; send it new numbers with `send_message` and fetch its replies with `list_events` (kinds `result`): it never messages sessions, because that stops at a permission prompt. `check-prs.sh` for the user is the fallback.
* 2026-12-27, 19:35Z: **#300 merged** (PR 419, `dev` c71174c9). #417 rebased onto it: 27a2ffba, no conflict, every commit unchanged (`git range-diff`); whole suite running, then the extended tests, then the push and the Gemini prompt.
  From the milestone 1 session: it runs the affected tests of 420 to 423 together with #300; leave `test-engine-predict.R`, `test-engine-objective.R` and `test-spec-300-likelihoods.R` alone until the small pull request `300-test-times` is merged;
  `io-yft-new-interface.qmd` line 221 ("rounds the counts") is wrong once the new engine is the default: fix with #301 or #306.
* 2026-12-27, user decision relayed by the milestone 1 session (#340 part B, #309): keep the fork branch `tmp-340-reference-results` (69845702; `nuts-fixed-long.rds` and `nuts-estimated.rds`, each with its quantities file) until the new engine
  has been compared with it, and ask the user to delete it just before #309. The normal comparison needs only `dev/vignettes/io-yft-random-effects-cache.rds`.
* Roles agreed with that session: 420, 421 and 422 (checks, merge commands) are ours; 423 and `300-test-times` are not.
* 2026-12-27, 20:05Z: #417 pushed at **27a2ffba** (whole suite 173 files, 47,467 checks, 0 failed, 37 skipped; `R/` and tests unchanged from 5bed7733 except the benchmark baseline; extended tests running again). Gemini prompt ready.
  **420: `ubuntu-22.04 (oldrel)` fails** (FAIL 2: `test-length-grid.R` 395 and 411, "saved fit runtime identity does not match"); every other check passes. Probably the tests: they compute a checksum with `saveRDS()`, and R <= 4.5 writes the growable bit.
  R 4.5 being set up in `/opt/r45` to reproduce. 420 is not merged until this is fixed; 421 and 422 still running.
* 2026-12-27, 20:25Z: cause of 420's failure: two new tests read the bundled Opakapaka fit (written under R 4.6.2) in the exact mode, which R 4.5 refuses; the checksum guess above was wrong. Now `integrity = "portable"`, as in `test-golden-opaka.R`.
  420 moved to **399ed1cf** (tests only). On R 4.5.3 the file gave 2 errors before and 127 checks, 0 failed, after. 421, 422 and #417 add no test that reads a stored file. R 4.5 stays in `/opt/r45` (opal in `/opt/lib409r45`; SparseNUTS is a stand-in there):
  run new tests that read files on it before a pull request opens. Gemini review of #417 started by the user: 27a2ffba is frozen.
* 2026-12-27, 20:40Z: `OPEN-ITEMS.md` here is now the one list (taken over from the milestone 1 session). #417 extended tests: 18 files, 7,554 checks, 0 failed, 9 skipped. **421: every check passes on 005f895d**, read to the end; merge command given to the user.
  `bet_fit` in the memory job takes 60 instead of 43 evaluations in 420 and 421 alike (against the older baseline those branches carry; not gated), so neither causes it. 420 (399ed1cf) and 422 still running.
* 2026-12-27, 20:55Z: **422: every check passes on 453de798** (release, renv, oldrel, coverage 94.22%, reference, timing, memory), read to the end; the benchmark tables could not be downloaded (storage host refused), so measured here with the harness of `dev`:
  `opaka_setup` 12.89 MB against 12.61 before (gate on `dev` 13.87), 0.171 s against 0.163; `io_yft_setup` 1.216 GB against 1.211. Merge command given to the user. 420 still running.
* 2026-12-27, 21:42Z: **420: every check passes on 399ed1cf** (oldrel too: 46,881 checks, 0 failed), read to the end; merge command given. One notice: the test suite is 27% above the time baseline. That run contains #300 (merged before it), whose tests the baseline lacks;
  421 and 422, tested before #300, had no such notice. `300-test-times` shortens them and the time baseline is refreshed after it (milestone 1 session). 421 and 422 are not merged yet. The CI monitor is idle and stays for #417.
* 2026-12-28: Gemini's review of #417 (`prs/417-length-within-age/gemini-review.md`): one real error, reproduced here. With a weight at age beside a length-weight relationship, fish beyond the length bins were counted in weight (hand-worked case: catch 37 reported, 12.8 left the water) and the gradient could be wrong by up to 1e24.
  Fixed on `tmp-417-gemini` (5f647288) with tests that fail on the old code; all eight findings taken, design questions in OPEN-ITEMS. Whole suite and the Claude reviewer's check are running. 421, 422 and 420 are not merged yet (`dev` c71174c9).
* 2026-12-28: reviewer's check of the fix: nothing blocking, formula right in value and gradient, legacy preset the same to the last bit. Wording corrected: only a class with *almost no* fish on the bins (part near or below 1e-12) falls to 0; one partly outside is rescaled to the bins, as in 0.2.0 (#304).
  Gemini's point 6 is solved in the spec, not the code: the code change broke 23 tests with small hand-made inputs (`engine-likelihood`, `engine-predict`), and mixed versions do no harm without a curve at length. Head now `tmp-417-gemini` a0ffc3ba; whole suite running again from `/home/user/opal-417-suite`.
* 2026-12-28: #417 at a0ffc3ba: whole suite 47,554 checks, 0 failed, 37 skipped. Extended tests and the package check running; then the pull request branch moves and the user opens it (`open-pr.sh 417`).
* 2026-12-28: #417: extended tests (18 files) 0 failed, package check 2 known NOTEs; pull request branch `417-length-within-age` moved to a0ffc3ba. **The user opens it:** `open-pr.sh 417`. Then the CI monitor watches it.
* 2026-12-28, 02:30Z: **421, 422, 420 merged** (`dev` 7e3bd0b7, checked in git; fork `dev` moved along). #316 and #409 closed by the user. #417 is open as **425** (a0ffc3ba), CI monitor on it, report read at 03:25Z; it merges on the new `dev` without conflict, whole suite of the two together running
  (`/home/user/opal-next`). Devlog entry pushed. Asked by the user: `opal_fit()` uses `.opal_make_tape()` already, `rebuild_opal_object()` stays apart until #309 (old class, 0.2.0 engine only, ignores `prior_mapped_only`). **#301 B1 started**: branch `301-object`, brief in `prs/301-object/brief.md`.
* 2026-12-28: **user: the code of #301 gets a second Claude reviewer (another, stronger model) before Gemini, for design and to try to break it.** Order for each code part (B1, B2, B3, C, D): worker; the usual review and this one side by side on one frozen head, independent; fixes; both check their findings; Gemini. Brief: `prs/301-object/review-brief-design-and-break.md`. Model when starting it: the one the user named in chat.
* 2026-12-28, 03:20Z: **#301 B1 built** (78edb413, `tmp-301-object`; whole suite 48,259 checks, 0 failed; default engine the same as on `dev`). Both reviews started on the frozen head. Rulings: the class `opal_inner_failed` may stay on both engines (same text, class added; goes into the pull request text);
  the warning about a changed signature is accepted during stage 1b. 423 and 424 merged (`dev` ae560b07); #417 tested with them: 0 failed. After the reviews: rebase onto `dev` with 425.
* 2026-12-28, 03:47Z: **425: every check passes on a0ffc3ba** (oldrel, release, renv 47,423 checks each, 0 failed; coverage 94.13%; benchmarks all pass), read to the end; merge command given. The usual review of #301 B1 is in (`prs/301-object/review.md`): one blocking, `opal_compare(f = )` stops at the gate on the default engine; fixes wait for the second review.
* 2026-12-28, 04:00Z: second review of #301 B1 in: nothing blocking, no silent wrong result in normal use; five should-fix (stored inputs without a layout check, mark lost when a runtime is copied, 11 test gaps of 64 deliberate mistakes). Rulings on both reviews: `prs/301-object/triage.md`; the worker fixes. Earlier ruling on `opal_inner_failed` changed: v7 only.
* 2026-12-28: **#301 B1 fixes (2a8dac7d) checked by both reviewers: nothing blocking**, default engine unchanged. Merged with `dev` ae560b07 and 425: 182 files, 48,946 checks, 0 failed, 38 skipped. Last small fixes with the worker (end of `prs/301-object/triage.md`), then the Gemini prompt `prs/301-object/gemini-review-prompt.md` goes to the user. 425 not merged yet.
* 2026-12-28: **425 merged** by the user (`dev` 96d9bf53, checked in git; fork `dev` moved along), #417 closed. Devlog entry pushed. The #301 B1 worker merges this `dev` into its branch and runs the final checks on that.
* 2026-12-28: **user: check the whole new engine against the design plan** (DESIGN 7, stages 2 to 11b, 8.2), by the second reviewer, with small documented prototypes. Job folder `orchestration/opal-engine-design-check/` (`brief.md`), on 001a894f (dev + #417 + B1 at 2a8dac7d). Report only; findings go to the user before anything is changed.
* 2026-12-28: **design check of the whole engine in** (`orchestration/opal-engine-design-check/report.md`, five prototypes, all rerun by the orchestrator: every check passes). Nothing blocks a later stage. It recommends one change before #301 B2: curves and records by partition (no change in results). Waits for the user. #301 B1 frozen at 643c1c17; extended tests and the whole suite on it are running, then the Gemini prompt goes out.
* 2026-12-28: **user: curves by partition now**, before #301 B2, as a pull request of its own (design check, decision 1). User's idea for it (a fleet in one area; one curve at length for all sexes and morphs; curves at age may differ by partition) goes to the second reviewer and is then discussed: `prs/301-curves-by-partition/idea-selectivity-by-partition.md`. Nothing is built before that.
* 2026-12-28: **#301 B1 at 643c1c17: whole suite 48,996 checks in 182 files, 0 failed, 38 skipped; extended tests 7,320 checks, 0 failed.** Gemini prompt given to the user (`prs/301-object/gemini-review-prompt.md`); head frozen. Review of the selectivity idea in: recommended as default with exceptions on request; waits for the user, and the curves-by-partition work with it.
* 2026-12-28: **user: selectivity at length is one curve per fishery for all partitions by default; on request different curves for partitions of any kind (sex, growth morph, both).** A fishery fishes in one area; selectivity at age may differ by partition. Worker started on `301-curves-by-partition` (base 96d9bf53, pushes `tmp-301-partition`), brief in `prs/301-curves-by-partition/`. Then the two reviews side by side, fixes, Gemini.
* 2026-12-28: **user: "Add both now"**: a set of partitions for each composition sample (a females-only sample), and the length-to-weight conversion of samples by partition. In the brief of `301-curves-by-partition`; the worker is told. Its way of naming curves (a long table `selectivity` beside `biology`) accepted with three conditions.
* 2026-12-28: `301-curves-by-partition` built by the worker, both additions included; head **5d734b1c** frozen (`tmp-301-partition`). Both reviews started (`review-brief.md`).
* 2026-12-28: second review (design and breaking) of 5d734b1c: nothing blocking, 4 should fix. Fixes wait for the usual review.
* 2026-12-28: both reviews of 5d734b1c in, nothing blocking; triage F1-F10 in `prs/301-curves-by-partition/triage.md`, with the worker. Then both reviewers check the fixes, then the Gemini prompt.
* 2026-12-28: F1 to F10 fixed; new frozen head **12973921** (`tmp-301-partition`). Both reviewers check the fixes.
* 2026-12-28: Gemini reviewed #301 B1 (643c1c17): 2 "blocking", 7 should-fix, 2 nits; no wrong number. Triage in `prs/301-object/triage-gemini.md`; worker fixes. Most important: two warnings of 0.2.0 missing under the legacy preset.
* 2026-12-28: stage 1a closed; upstream `dev` is **07db2d71** (426: documents and the test-time table only). 643c1c17 and 12973921 both merge with it without conflicts; merge it in before each pull request opens.
* 2026-12-28: fixes of `301-curves-by-partition` confirmed by both reviewers; one more found (V1: `retention` of form "none" refused), with the worker. Then the Gemini prompt with the new head.
* 2026-12-28: sandbox PR 40 merged by the user; milestone 1 session closes. `OPEN-ITEMS.md` here is now the only list (compared with theirs; the points of the design check for later stages added).
* 2026-12-28: `301-curves-by-partition` at **3f263d40** (frozen, contains dev 07db2d71): V1, V2 fixed; whole suite 49,095 checks, 0 failures. **Gemini prompt given to the user.** Running beside it: extended tests, and the reviewer runs all of setup's models through the engine once more.
* 2026-12-28: usual reviewer on 3f263d40: 958 models of the test files, none refused; nothing left to fix. With Gemini's fixes: a clear message for the reserved distribution `dirichlet_multinomial_linear`.
* 2026-12-28: extended tests on 3f263d40: 18 files, 7,715 checks, 0 failures, 9 skipped (need opal 0.2.1). Waiting for Gemini on this part, and for the worker on #301 B1.
* 2026-12-28: #301 B1: Gemini's findings fixed; head **cc06414a** (with dev 07db2d71) frozen on `tmp-301-object`. The usual reviewer checks the fixes; then branch `301-object`, `open-pr.sh 301b`, the user opens it.
* 2026-12-28: #301 B1: check of the fixes: nothing blocks, X1 to X3 with the worker (worktree `/home/user/opal-301x`, branch `301-object-x`, same `tmp-301-object`).
* 2026-12-28: #301 B1: X1 to X3 fixed, head **e7564735**, diff read by me; whole suite and `R CMD check` running on it. Then push `301-object` and give the user `open-pr.sh 301b`.
* 2026-12-28: #301 B1 at **e7564735**: whole suite 183 files, 49,171 checks, 0 failures, 38 skipped; `R CMD check` 2 known notes. Pushed as `301-object`; **the user has the command to open it** (`open-pr.sh 301b`). After opening: CI by the monitor, rows of `_test-times.csv` from its artifact.
* 2026-12-28 (Hawaii): the user opened **pull request 428** (#301 B1, `301-object`, e7564735) and posted **issue 427** (gaps in the checks of `opal_setup()`, from `issue-draft-03-setup-gaps.md`). Gemini review of the curves by partition started. The monitor watches 428.
* 2026-12-28 (Hawaii): Gemini reviewed the curves by partition (3f263d40): 4 "blocking", 3 should-fix, 3 nits; no result of a model of today concerned; its own calculation agrees with the engine to 1e-14. Triage in `prs/301-curves-by-partition/triage-gemini.md`; worker fixes.
* 2026-12-28 (Hawaii), user: **"Start both"**: #377 `opal_tune_sigma_r()` on today's engine (`prs/377-tune-sigma-r/brief.md`) and the trial with RTMB 3.0 and TMB 1.9.27 (`orchestration/opal-rtmb-3-trial/brief.md`), each in a session of its own. #302, #303 and #304 follow side by side when 428 and the curves by partition are merged. The user asks whether a maintenance milestone is needed: answered with a recommendation, open.
* Sessions: #377 `session_01DnfY2J1yS3PVJEJwHLVGMT` (branch `claude/opal-377-tune-sigma-r`), RTMB trial `session_01DnfY2HU53PpW8emMJWcYvz` (branch `claude/opal-rtmb-3-trial`). Both keep running until told otherwise; their reports come by `send_message`.
* 2026-12-28 (Hawaii), **user: no 0.2.5 maintenance milestone for now; decide after the RTMB 3.0 trial.** The user adds that earlier maintenance releases were cherry-picked from `dev`: do it that way if one comes, so fixes go to `dev` first, as small commits that can be picked.
* #377: design note in (`design.md` on `claude/opal-377-tune-sigma-r`), accepted with two additions: the slope must change sign from negative to positive for "ss3"; the last fit is attached to the error, marked as no estimate. Told to keep the function free of dev-only code where it costs nothing, for a possible 0.2.5.
* 2026-12-29, 04:50Z: **428 (#301 B1): every check passes on e7564735**, logs read to the end by the monitor, results read here: release, renv and oldrel 49,037 checks, 0 failures, the 2 known notes; coverage 94.39%; reference 336 checks; timing: no row outside its limits (largest median +0.5%), based on dev 07db2d71, the present tip. The two extra warnings on oldrel are the known message on a file written by another version of R. Merge command given to the user. The 11 new rows of `_test-times.csv` go into the curves by partition, so that 428 need not run again: `test-object-v7.R` 56.8 s/271, `test-opal-gate.R` 5.09/492, `test-engine-messages.R` 24.62/37, `test-spec-301-engine.R` 0.93/53, `-gate.R` 0.01/2, `-object.R` 4.67/43, `-save.R` 1.65/21, `-settings.R` 1.54/6, `-update.R` 0.28/32, `test-engine-length-within-age.R` 2.13/175, `test-spec-length-within-age.R` 3.13/377 (run 52437277608, artifact 18111787722).
* Curves by partition: Gemini's points fixed at 77e01aec (`tmp-301-partition`); usual reviewer (tests, numbers) and Fable reviewer (is the table of partition places complete) check it. After the merge of 428: merge dev in, add the rows above, whole suite, PR branch.
* 2026-12-29, 06:40Z: **RTMB 3.0 / TMB 1.9.27 trial done** (`orchestration/opal-rtmb-3-trial/results.md`, copied from its branch): 0.2.4 and `dev` have the same test results old and new, the four bundled models are identical, random effects differ by 8e-10 at most. No 0.2.5 needed. The user is asked about a weekly check with the newest packages.
