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
* 2026-12-29, **user: prepare the weekly check with the newest CRAN and GitHub packages.** Fork branch `tmp-newest-packages` (one commit on `main` 9e5a9587, so that the same commit can go to `dev` and to `main`); trial run on the throwaway branch `tmp-newest-packages-run` (run 52472053720 of the fork). It checks `main` (what users install) as well as `dev`: flagged for the user.
* 2026-12-28 evening (Hawaii): **428 (#301 B1) merged by the user** (dev 2085bf64, same tree as the checked e7564735). The curves by partition have dev merged in (tree unchanged, 50,451 checks hold); the usual reviewer checks the merge. **#301 B2 (fitting) started**, brief `prs/301-fits/brief.md`, worktree `/home/user/opal-301f`.
* 2026-12-29, 08:20Z: trial of the weekly check passes for `main` (10,644 checks) and `dev` (48,074); commands for the two pull requests given to the user (`open-pr.sh newest-dev`, `newest-main`).
* 2026-12-29, 08:35Z: **curves by partition ready: PR branch `301-curves-by-partition` = 103bd2cf** (859bef68, dev 2085bf64 merged in with no change, two words of ENGINE-SPEC from the merge check, Z1 and Z2). Merge check: nothing blocking. F3 stays out (confirmed: it refused right models). Command given (`open-pr.sh 301p`). After opening: CI by the monitor, every check read, then the merge command. B2 builds on 2ea131f4 and takes the text commit when this is merged.
* 2026-12-29, 09:25Z: **#377 `opal_tune_sigma_r()` ready for review** (fork `tmp-377-tune-sigma-r` 100af763, dev 2085bf64 in it): both methods answer in 120 of 120 of the study's data sets; the worker says that the -15% of `ss3` on yellowfin in the issue is a fault of the study's prototype. Review by a session of its own (`prs/377-tune-sigma-r/review-brief.md`), then fixes, then Gemini. Row in the gate table "#361, #373" confirmed.
* 2026-12-29: #377 reviewed (statistics right, numbers identical, yellowfin correction confirmed; two blocking points): `prs/377-tune-sigma-r/triage.md`, worker fixing.
* 2026-12-29: #301 B2 (fitting) built, c004276e: both engines agree on five models to 1e-11 in the objective. Four spec tests had a wrong premise; rulings given, worker correcting. Then the usual and the Fable review on one head (`prs/301-fits/review-brief.md`).
* 2026-12-29: three pull requests (`301p`, `newest-dev`, `newest-main`) wait for the user to open them.
* 2026-12-29: #301 B2: both reviews in, nothing blocking; `prs/301-fits/triage.md`, worker fixing.
* 2026-12-29: #377 fixes done, head 5009f5d4 frozen; the reviewer checks them. Texts for the user to post: `issue-comment-yellowfin.md`, `issue-draft-bias-adjust-goes-round.md` (after that check).
* 2026-12-29: #377: fixes checked, all solved; three small points (tests, texts) with the worker, then Gemini (`gemini-review-prompt.md`, SHA to fill in).
* 2026-12-29: #301 B2 fixes done, f85e1f80 frozen; both reviewers check (each also the other one's points). EPO bigeye does not have two minima: one flat minimum, the stop depends on rounding. `wcpo_bet` with the bundled inputs converges on both engines (0.2.0 from log_B0 = 15).
* 2026-12-29: #377 ready for Gemini at 8c2407db (frozen). Command given to the user for the prompt and for the two texts (`post-377-texts.sh`).
* 2026-12-29: #301 B2, second round: two texts, one false warning (shared parameter, weights 1 and 0), small points; worker fixing (`prs/301-fits/triage.md`).
* 2026-12-29: #301 B2: second round built, `tmp-301-fits` 0d27ad28 (suite 51,032 checks, 0 failures; 14 mistakes on purpose, all noticed). I read the difference. The usual reviewer checks it;
  then to Gemini (`prs/301-fits/gemini-review-prompt.md` is written). The false warning on a shared parameter was in 0.2.0's path too: fixed on both, no result changes.
* 2026-12-29: **#301 B2 ready for Gemini, frozen at 42470ee1** (`tmp-301-fits`; since the last whole suite only one sentence of the specification and tests in `test-lambdas.R`). Waits for the user's review run.
* 2026-12-29: user opened 429, 430 (weekly check) and 431 (curves by partition); monitor on all three. Gemini's review of B2 runs. **#377 on hold** at the user's wish: is averaging a bias adjustment that goes round worth it? Bigeye runs measure what the flip changes. Neither text for #377 posted, nor its Gemini review started, until that is settled.
* 2026-12-29: **#427 started** (user), worker session_01DnfY2FkfsgVG4KwX4MiUs3, sandbox branch `claude/opal-427-setup-gaps`, brief `prs/427-setup-gaps/brief.md`.
* 2026-12-29: **DECISION** (user): no issue and no change of code for `opal_bias_adjust()` going back and forth: on bigeye it moves B0 by 0.06% (`prs/377-tune-sigma-r/flip/`); its help says so. The half-step in `opal_tune_sigma_r()` stays. The #377 worker adds the text; then its Gemini prompt gets the new head.
* 2026-12-29: the user posted the yellowfin correction on #377 (issuecomment-8199187684).
* 2026-12-29: **#377 ready for Gemini again, frozen at 981898ac** (help and `dev/` texts only since 8c2407db; I read the difference).
* 2026-12-29, 23:45Z: **429, 430, 431: every check passes**, logs read to the end by the monitor, results read here. 431 at 103bd2cf: release, renv, oldrel 50,317 checks, 0 failures; coverage job 51,018; reference 336; timing all gates pass (fit and gradient within 0.3%, `io_yft` setup +2.1%). 429 on dev 49,037; 430 on main 10,644 (`main` has no reference job). Merge commands given to the user; 430 needs `--admin` (rule of one approving review on `main`).
  Row for `_test-times.csv`, to go in with the next pull request: `test-engine-partitions.R`, 24.01 s, test_seconds 23.93, 1271 expectations (run 52603546995).
* 2026-12-29: #427 built (`tmp-427-setup-gaps` e3131fae, suite 49,698 checks, 0 failures); review running. Open: imports whose 0.2.0 source had no theta pass with theta = 1 (worker's default); ruling after the review.
* 2026-12-30: #427 reviewed at f90e2b12: nothing blocking, eight points; rulings in `prs/427-setup-gaps/triage.md`, with the worker.
* 2026-12-30, 03:00Z: #427 fixes at 6ff3ce7c read by me (suite 49,775 checks, 0 failures). Missing: the message for weight 0 without a theta row on 0.2.0 (messages crossed); asked again. Then the reviewer looks at f90e2b12..head, then Gemini.
* 2026-12-30: #427 at 2650f012 (message for weight 0 added; suite 49,781 checks, 0 failures); read by me; the reviewer checks the difference; Gemini prompt written.
* 2026-12-30: Gemini's review of #301 B2 is in: 13 findings, 3 questions, none changes a result; rulings in `prs/301-fits/gemini-triage.md`, with the worker.
* 2026-12-30: **431 (curves by partition) merged by the user**: `dev` 537af4df, same files as the tested head. Fork `dev` follows. B2 and #427 merge cleanly; #377 has a conflict in ENGINE-SPEC only, solved after Gemini's report (frozen until then). 429 and 430 still open.
* 2026-12-30: #427 second look: weight 0 without a theta row breaks `simulate()` on the new engine and the build of imports on 0.2.0. My ruling on weight 0 withdrawn: the row is needed at every weight. With the worker; it merges `dev` 537af4df in.
* 2026-12-30: B2: Gemini's 13 findings fixed, head 5611a1d2; the usual reviewer checks the difference, then the pull request opens.
* 2026-12-30: #427 at 946fb70c (dev 537af4df in it; theta row needed at every weight; 51,132 checks, 0 failures); read by me, the reviewer looks at the last difference, then Gemini. Prompt updated.
* 2026-12-30: B2 ready: `301-fits` at 9992dbe1; `open-pr.sh 301f` given to the user. #427 at 946fb70c ready for Gemini, prompt given.
* 2026-12-30: the user opened **432** (#301 B2, head 9992dbe1) and started Gemini on #427 (946fb70c). CI monitor on 432.
* 2026-12-30: the user said to start **#304** (tails of the length grid): brief in `prs/304-length-grid-tails/`, worker session of its own. Default of the default preset is open until the numbers are in. Merge commands for 429 and 430 and the Gemini prompt of #377 given again.
  #304 worker: session_01DnfY2EqU55x8KrSZkyhjLS.
* 2026-12-30: the user merged **429 and 430** (weekly check with the newest packages): `dev` e0d3c1b2, `main` 2e944426; fork `dev` follows; 432 merges without conflict. Gemini on #377 (981898ac) started. The user asked for a pull request that brings the records to sandbox `main` now.
* 2026-12-30: sandbox pull request 41 opened as the user asked (records of this stage to `main`, `CLAUDE.md` points to the current open items; branch `claude/hopeful-tesla-5fjqj7`, 0f67e683). This branch stays the live copy.
* 2026-12-30: the user asked where this session ends. *(proposed, not decided)*: hand over when #301 is finished and #377, #427, #304 are merged; the next session takes the functions around a fit (#302, #303, #361 on) to #309 and #306.
* 2026-12-30: **DECISION (home: `HANDOVER.md`, top; devlog): hand over to a new orchestrator when #301 is finished**, with notes on how we work together (`WORKING-TOGETHER.md`, written today).
* 2026-12-30: #304: numbers in (worker, d4d95d04, no suite yet): `study/README.md` on `claude/opal-304-length-grid-tails`. I read the code and fit again before the question goes to the user.
* 2026-12-30: #304: my own fits of five models give the worker's numbers (Opakapaka and io_yft whole and cut; npo-swo shows its two minima as described) and its key equals a plain calculation to 1e-12. **Asked the user: `accumulate` as the default preset's value, from the day the new engine is the default?** Devlog entry of the handover decision pushed; pull request 41 green.
* 2026-12-30: **DECISION (home: DESIGN sections 9 and 11, ENGINE-SPEC 9.1, CONFIG-SPEC, with the pull request of #304; devlog): `length_grid_tails` is `"accumulate"` in the default preset, `"renormalise"` in the legacy one.** The value changes together with the default engine, because the 0.2.0 engine cannot run it.
* 2026-12-30: sandbox pull request 41 merged (a2ca754e); `main` merged into this branch, this folder unchanged by it. The user now has both logins of `gh` in the shell `cosyrauser` too (gh 2.106).
* 2026-12-30: Gemini's review of #427 is in: 12 findings, 3 questions; none changes a sound model; rulings in `prs/427-setup-gaps/triage.md`, with the worker.
* 2026-12-30: DECISION (user): new order and dates of the 33 open issues (`schedule/`, `README.md`); the user has the command for the board.
* 2026-12-30: Gemini's review of #377 is in: 11 findings, 2 questions, several confirmed here; rulings in `prs/377-tune-sigma-r/triage.md`, with the worker. The six choices go to the user one at a time meanwhile.
* 2026-12-30: DECISION (user), #377 choice 1: no reliable value is an error, as built; choice 2: the limit of the standard error stays at 0.5; choice 3: `"ss3"` gives its value without a warning, the difference to Stock Synthesis is documented (no option to hold the adjustment for now); choice 4: `"ss3"` counts deviations fixed at other values than 0; choice 5: range 0.05 to 3 and start as built; choice 6: both messages stay. All six decided, listed in `prs/377-tune-sigma-r/triage.md`.
* 2026-12-30: #304 built (fork `tmp-304-length-grid-tails` b86dcda9), Claude review started. Ruling: no message for a grid that starts too high (the fits show little effect there).
* 2026-12-30: **432: every check passed on 9992dbe1** (three R versions 50,972 checks, 0 failures; coverage 94.68%; reference 336; timing all 48 rows; memory), report read to the end. Memory table: seconds of `opaka_setup` +11% and `io_yft_gr` +10% are recorded there and not gated, against an older baseline; side by side with `dev` they are +0.8% and -0.7%. `test-object-v7.R` is not slower than on its base (90 s, 92 s here). Walk-through and merge command given to the user. Board dates set by the user.
* 2026-12-30: **432 merged** (08:13Z, `dev` c8b95748, checked in git; fork `dev` moved along; #301 stays open). Part B3 starts in a session of its own (`prs/301-names/brief.md`); part C when one of the running workers is done.
* 2026-12-30: user confirms the second reviewer (design, and trying to break it) for part B3 of #301 too, beside the usual review and before Gemini.
* 2026-12-30: the user asked for a review of the remaining 1b issues against the design plan and the new engine, by the stronger model: `prs/plan-check/brief.md`; runs in a session on upstream (read only), so that it can read the live issues.
* 2026-12-30: review of #304 in: nothing blocking, 3 to fix, 4 small; rulings in `prs/304-length-grid-tails/triage.md`, with the worker.
* 2026-12-30: plan check in (`prs/plan-check/`): nothing blocks, no cycle; findings checked and placed. Three choices for the user, one at a time: name `rdev_y` (first, before #301 C), #360, two function names of #311.
* 2026-12-30: **user: `rdev_y` becomes `rdev_est` on the new engine**, as a step of its own after B3 and before part C (few users yet; the exact name keeps scripts from reading shared or yearly deviations as one per step). I had first recommended keeping it.
* 2026-12-30: #360 taken up with the user; found that the bundled Opakapaka example grows one year ahead (`prs/360-min-age/notes.md`).
* 2026-12-30: **user: build #360** (first age class 0 or one step, default stays one step). Next question: correct the bundled Opakapaka example.
* 2026-12-30: **user: correct the bundled Opakapaka example right after #360**, own pull request; issue text drafted.
* 2026-12-30: #433 posted by the user (Opakapaka example); dates 27 to 30 January, after #360.
* 2026-12-30: **user: the tables of #311 take the names `get_recruitment()` and `get_selectivity()`**; the old two become internal with #311. All choices of the plan check are answered.
* 2026-12-30: board dates written by the user, #433 included ("all done").
* 2026-12-30: archived with the user's agreement: the RTMB 3.0 trial (session_01DnfY2HU53PpW8emMJWcYvz; results on `claude/opal-rtmb-3-trial`) and the plan check (session_01DnfY2HVCW31P7RhJdZFJg8; `prs/plan-check/report.md`). For a live read of an upstream issue now: the CI monitor.
* 2026-12-30: #304 fixes at 1c8fdd0a (dev c8b95748 in; 51,260 checks, 0 failed); the reviewer checks them. More than ruled: `setting()` recalculates the default fecundity at age, new message `setup_fecundity_length_grid_tails`.
* 2026-12-30: #427 fixes at a878397 (51,401 checks, 0 failed; 7,008 configurations as before); the reviewer checks them, the worker merges `dev` c8b95748. Then the user's Windows test on the merged head.
* 2026-12-30: #304 fixes checked: clean but for texts and two tests, with the worker; an older gap in the default fecundity gets an issue of its own.
* 2026-12-30: #304 frozen at fda19068 for Gemini's review (texts and two tests since the checked head).
* 2026-12-30: #427 fixes checked: nothing blocking, four small points and nits, with the worker (triage.md).
* 2026-12-30: #301 B3 built, frozen at 8bee2ff3 (`tmp-301-names`; 51,435 checks, 0 failed; four models equal on both engines). Both reviews started (`prs/301-names/review-brief.md`). Proposals a to c accepted unless a review speaks against them.
* 2026-12-30: #301 B3: design and breaking review in: one fault to fix before merging (start values from a bare parameter list of the new engine land in wrong rows, no message), four more should-fix, one for a ruling. Triage when the usual review is in.
* 2026-12-30: #301 B3: usual review in, nothing blocking; rulings in `prs/301-names/triage.md`, with the worker. Open for the user: number or blank in `opal_compare()` when catches, fixed sigma_r or bias adjustment differ. Notes for the rename: `prs/301-rdev-est/notes.md`.
* 2026-12-30: #377 fixes at 917536f1 (dev c8b95748 in; 120 + 2 + 1 studies rerun: "update" as before, "ss3" within 0.22%); the reviewer checks them, the worker repeats the whole suite.
* 2026-12-30: #377 fixes checked: one wrong value left in a rare case (deviation at its bound) and three small points, with the worker; a short check after that, then the pull request.
* 2026-12-30: #427 frozen at eeb3c4e0 (52,077 checks, 0 failed); last short look by the reviewer; the user's Windows test asked; then `open-pr.sh` key 427.
* 2026-12-30: #427: last look clean; branch `427-setup-gaps` pushed at eeb3c4e0, `open-pr.sh 427` ready, walk-through written. Waits for the user's Windows test.
* 2026-12-30: #377 at 52eeb08e: last points fixed, whole suite clean (52,185 checks, 0 failures); a short last look by the reviewer, then the pull request.
* 2026-12-30: #301 B3 fixes in, frozen at b9482067 (51,620 checks, 0 failed); both reviewers check them. Lines grew by 237 net: reviewers look for cuts.
* 2026-12-30: #301 B3 check, first of two reports: one fault of the fixes (stored new-engine fits refused), ruled in triage.md; sent to the worker with the second report.
* 2026-12-30: #377: last look clean but for one message text (N5), with the worker; then `open-pr.sh` key 377 and walk-through.
* 2026-12-30: #301 B3 check complete: nothing blocking; F1 to F3 and A with the worker; then Gemini.
* 2026-12-30: #377 frozen at 8b441afb, branch `377-tune-sigma-r` pushed, `open-pr.sh 377` ready, walk-through written. After the pull request: rows of the test times from its CI.
* 2026-12-30: **#377 opened as opal pull 434** (8b441afb), CI monitor asked. **#435 posted** (default fecundity, with #360). Gemini's review of #304 started by the user.
* 2026-12-30: **User's decision on `opal_compare()`**: number with a note, also when priors or weights differ; NA only for other observations, distribution or random effects (`prs/301-names/triage.md`); sent to the B3 worker.
* 2026-12-30: #427: the user's Windows computer has no R where the command looks. The test runs on GitHub's Windows machine instead: throwaway branch `tmp-427-windows`, run 52795254542 on the fork.
* 2026-12-30: #427 on Windows (run 52795254542): 476 + 355 + 1,195 + 790 checks, 0 failures. Ready for the user to open (`open-pr.sh 427`). `tmp-427-windows` can be deleted.
* 2026-12-30: #301 B3 at ae689056 (51,722 checks, 0 failed), decision on `delta` built; a short last look by the usual reviewer, then Gemini (prompt written).
* 2026-12-30: #427 opened as opal pull 436 (eeb3c4e0), CI monitor asked. Board dates written by the user, #435 included.
* 2026-12-30: Gemini's review of #304 in: nothing wrong with the calculation but NaN at an SD of 0; one false message with imports (required); rulings in triage.md, with the worker. No question for the user.
* 2026-12-30: #301 B3: last look clean, two texts with the worker, then Gemini.
* 2026-12-30: opal pull 434 (#377): every check green at 8b441afb (51,350 checks on three R versions, 0 failures; timing within bounds; 0.2.1 comparison 336 of 336). Merge command given to the user.
* 2026-12-30: #301 B3 frozen for Gemini at 07e09f3d; prompt given to the user.
* 2026-12-30: #304 fixes after Gemini in at 0fc571fe (51,294 checks, 0 failures); short last look by the reviewer; then merge dev (ENGINE-SPEC conflicts with #377) and open.
* 2026-12-30: **#377 merged** (opal pull 434), issue closed; `dev` = 4310f807. Gemini's review of #301 B3 started by the user. #304's worker merges dev.
* 2026-12-30: worker and reviewer sessions of #377 archived with the user's agreement; their study and review files are now in `prs/377-tune-sigma-r/`.
* 2026-12-30: #304: reviewer's last look at 0fc571fe clean (`check-gemini.md`); waiting for the worker's merge of dev, then PR branch, key 304, walk-through.
* 2026-12-30: #304 with dev 4310f807 merged: ad202c61, 51,672 checks, 0 failures. Opened after #427 (opal pull 436) is merged: both change the same lines of CONFIG-SPEC.
* 2026-12-30: opal pull 436 (#427): every check green at eeb3c4e0 (51,942 checks on three R versions, 0 failures; 336 of 336 against 0.2.1; timing within bounds), no conflict with dev 4310f807. Merge command given. After it: #304 merges dev (CONFIG-SPEC rows), then opened.
* 2026-12-31 (UTC): #301 B3: Gemini's review in, most points confirmed (6 blocking by its rank, all in comparing and starting values, none in the model's calculation); rulings in triage.md, with the worker; then a check by the usual reviewer.
* 2026-12-31 (UTC): **#427 merged** (opal pull 436); `dev` = a04317d4, fork's dev mirrored. #304's and #301 B3's workers merge it. #360 with #435 can start once #304 is merged (same code for the default fecundity).
* 2026-12-31 (UTC): worker session of #427 archived with the user's agreement.
* 2026-12-31 (UTC): the user asked for comments on the issues that the plan check changes: 14 drafts in `prs/plan-check-comments/` (281, 302, 303, 306, 308 to 311, 314, 360 to 362, 373, 398; live texts read), posted by the user with `post-comments.sh`.
* 2026-12-31 (UTC): the user posted the 14 comments of the plan check.
* 2026-12-31 (UTC): #304 merged with dev a04317d4: 3d7396dc on `304-length-grid-tails`, merge read by me; key 304 in open-pr.sh; waits for the worker's suite.
* 2026-12-31 (UTC): **user: start both**: #303 (outputs with standard errors, `prs/303-outputs/`) and the groundwork for #361 (bias adjustment of shared and weighted deviations, a study, `prs/361-shared-deviations/`), ahead of the dates. Next: #360 with #435 once #304 is merged.
* Sessions: #303 worker session_01DnfY2Jg6s1zext4JSbg9RQ; #361 study session_01DnfY2Fa87rBtKGY4VUdVru.
* 2026-12-31 (UTC): #303: design in and agreed (outputs only in the configuration, rows made with the tape; one stored Hessian with its validity, 0.73 MB on IO yellowfin; no cost when nothing extra is asked for).
* 2026-12-31 (UTC): #304 final: 3d7396dc, 52,642 checks, 0 failures; open command given to the user.
* 2026-12-31 (UTC): #301 B3: Gemini's findings fixed at efc3bc4b (dev a04317d4 merged; 53,201 checks, 0 failures); my runs of the findings give the right results; short check by the usual reviewer.
* 2026-12-31 (UTC): #301 B3: check after Gemini: two small fixes with the worker, then the pull request.
* 2026-12-31 (UTC): #303 built: 3e5097aa on `tmp-303-outputs`; review started.
* 2026-12-31 (UTC): #303's count of checks holds (sum of its csv); equal to #304's by chance (185 net new against 187).
* 2026-12-31 (UTC): #361 study, question 4 (weights on deviations) in; I checked the tables and Stock Synthesis' source (penalty times lambda, b does not follow). Asked the user: follow the weight (recommended, default preset) or warn.
* 2026-12-31 (UTC): #303: review clean of blocking points; 5 should-fix, rulings in triage.md, with the worker.
* 2026-12-31 (UTC): #301 B3 final: e17dec35 on `301-names` (53,274 checks, 0 failures), last diff read by me; key 301n; open command given to the user. Rename started on top of it (`prs/301-rdev-est/brief.md`).
* 2026-12-31 (UTC): #303 after the review: d2559143 (52,672 checks, 0 failures), reviewer checks the fixes; Gemini prompt written for that head.
* 2026-12-31 (UTC): #303: fixes checked, clean; d2559143 frozen for Gemini, command given to the user.
* 2026-12-31 (UTC): #361 study finished; report read by me. Waits for the user's decision on weights and for the rename.
* 2026-12-31 (UTC): #304 opened as opal pull 437 (head 3d7396dc); monitor asked. 301-names not opened yet.
* 2026-12-31 (UTC): #301 B3 opened as opal pull 438 (head e17dec35); monitor watches it.
* 2026-12-31 (UTC): **DECISION (user): the bias adjustment follows a weight on the deviations; no extra option** (`prs/361-shared-deviations/decisions.md`).
* 2026-12-31 (UTC): rename to rdev_est built: a8839b36 on `tmp-301-rdev-est` (53,402 checks, 0 failures, results identical); review by the reviewer who had tried it, then Gemini.
* 2026-12-31 (UTC): Gemini's review of #303 started by the user (d2559143).
* 2026-12-31 (UTC): rename: review in, nothing blocking, two small fixes with the worker; then Gemini.
* 2026-12-31 (UTC): rename frozen for Gemini at ec643924. Part C planned in three pull requests (starts and profile; grid; MCMC), rulings in `prs/301-profiles-mcmc/decisions.md`; C1 started.
* 2026-12-31 (UTC): opal pulls 437 (52,507 checks on three R versions) and 438 (53,218) green, 0 failures; timing gates passed (numbers not readable from here); both merged together by me: no conflict, 8 test files with 1,951 checks, 0 failures. Merge commands given.
* 2026-12-31 (UTC): #301 C1 (starts, profile) built: 81f33004 on `tmp-301-starts-profile` (53,530 checks, 0 failures; profile of opal_baseline 39 MB instead of 793); two reviews started; C2 (grid) started on ec643924.
* 2026-12-31 (UTC): #301 C1: review B in, nothing blocking (review-b.md); waiting for A.
* 2026-12-31 (UTC): **merged: opal pulls 437 (#304) and 438 (#301 B3)**; `dev` = 925b6f48, fork mirrored. Gemini's review of #303 in; rulings in triage.md, with the worker. #360 with #435 started.
* 2026-12-31 (UTC): worker session of #304 archived with the user's agreement.
* 2026-12-31 (UTC): #301 C1: review A in; both without blocking points; rulings in triage.md. Asked the user: names and units of `opal_profile()` on the new engine.
* 2026-12-31 (UTC): #360/#435: worker's choices agreed: min_age = 0 only on the new engine (as `accumulate`); growth starts at the model's first age, imports keep one step; default fecundity calculated at setup (NA in the table), so the recalculation of #304 goes *(proposed)*.
* 2026-12-31 (UTC): **DECISION (user): `opal_profile()` on the new engine takes the names and units of `opal_estimates()`** (`prs/301-starts-profile/triage.md`).
* 2026-12-31 (UTC): Gemini's review of the rename started by the user (ec643924).
* 2026-12-31 (UTC): #301 C1: fixes in at cad0cb56 (dev merged); names and units (decided) next, then the whole suite. C2 built at d5e100c6, suite running.
* 2026-12-31 (UTC): #301 C1: names and units built, def182a8; both reviewers check. Proposed next small pull request: the same names in opal_jitter() and opal_phases().
* 2026-12-31 (UTC): #301 C1: review B's check clean at def182a8; waiting for A.
* 2026-12-31 (UTC): #301 C1: review A's check in: one small fix, then suite and Gemini.
* 2026-12-31 (UTC): #301 C2 (grid) built: 077c860d on `tmp-301-grid` (53,678 checks, 0 failures); both reviewers of C1 look at it. C1 at 36caeebe, suite running.
* 2026-12-31 (UTC): #301 C2: review B in, nothing blocking. C3 (MCMC): trial done by the worker of C1 and C2, whose session is nearly full (87%); a new session builds it (`prs/301-mcmc/brief.md`). Found: `opal_mcmc(laplace = TRUE)` keeps no draws on today's engine either.
* 2026-12-31 (UTC): #301 C2: review A in too, nothing blocking; rulings in triage.md, with the worker.
* 2026-12-31 (UTC): #301 C3: design agreed (session_01DnfY2HpcoiHBws3qZUnSRk): draws keep their bias adjustment, compression around each evaluation, parallel chains stop when the installed opal is another one, `laplace = TRUE` repaired on both engines.
* 2026-12-31 (UTC): #303 after Gemini: a2588be9 (dev merged; 53,802 checks, 0 failures); reviewer's last look, then the pull request.
* 2026-12-31 (UTC): #303: last look clean; a2588be9 pushed as `303-outputs`, key 303; draft corrected; open command to the user.
* 2026-12-31 (UTC): #301 C1: 36caeebe frozen for Gemini (54,000 checks, 0 failures); prompt written; base for the diff on `tmp-301-c1-base` (throwaway). C2 fixes at e74f125d, suite running.
* 2026-12-31 (UTC): #360 and #435 built: 538fe5f5 on `tmp-360-min-age` (53,874 checks, 0 failures); review started.
* 2026-12-31 (UTC): #360/#435: review in, nothing blocking; rulings in triage.md, with the worker. For the user later, with numbers: hold the CV of length constant outside the reference ages, as Stock Synthesis does?
* 2026-12-31 (UTC): #301 C2: fixes at e74f125d (53,722 checks, 0 failures); reviewer A checks them; Gemini prompt written.
* 2026-12-31 (UTC): #360: effect of holding the CV of length measured, small; question to the user.
* 2026-12-31 (UTC): #301 C2: check clean; e74f125d frozen for Gemini.
* 2026-12-31 (UTC): #301 C3 (MCMC) built: 91f34d61 on `tmp-301-mcmc` (54,473 checks, 0 failures); two reviews started.
* 2026-12-31 (UTC): #301 C3: review B in, nothing blocking; waiting for A.
* 2026-12-31 (UTC): #360/#435: fixes at e78e57ae (53,931 checks, 0 failures); reviewer checks; Gemini after the user's answer on the CV of length.
* 2026-12-31 (UTC): #301 C3: review A: the draws are right; rulings in triage.md, with the worker, who merges profiles, grid and #303 first.
* 2026-12-31 (UTC): #360/#435: check in, two small fixes; holds for the user's answer on the CV of length.
* 2026-12-31 (UTC): #360/#435 at ba14b095, both points fixed; holds for the user's answer on the CV of length, then last suite and Gemini.
* 2026-12-31 (UTC): #301 C3: fixes at fe397bf9 with profiles, grid and #303 merged in (54,874 checks, 0 failures on the whole); both reviewers check, B also the merged whole.
* 2026-12-31 (UTC): #301 C3: review A's check: one ruling of mine was too strict (bound on one side), changed; waiting for B.
* 2026-12-31 (UTC): #301 C3: review B's check: the merged whole holds; one fix (stored results of a fit lost after sampling); then last suite and Gemini.
* 2026-12-31 (UTC): #301 C3 frozen for Gemini at ea1e15b6 (54,900 checks, 0 failures); last changes read by me; prompt written.
* 2026-12-31 (UTC): Gemini's review of the rename in; rulings in triage.md, with the worker.
* 2026-12-31 (UTC): #303 opened by the user as opal pull 439 (a2588be9); monitor watches it.
* 2026-12-31 (UTC): Gemini's reviews of #301 C1 (36caeebe), C2 (e74f125d) and C3 (ea1e15b6) started by the user.
* 2026-12-31 (UTC): **DECISION (user): the CV of length is held constant outside the reference ages, default preset only** (`prs/360-min-age/triage.md`).
* 2026-12-31 (UTC): **DECISION (user): readable names by default, internal ones as an option, in `opal_profile()`, `opal_phases()` and `opal_jitter()`; and a table that maps them** (`prs/301-parameter-names/decisions.md`).
* 2026-12-31 (UTC): **DECISION (user): two pre-releases, 0.2.9003 after #301 and 0.2.9005 after tables, plots and projections** (README).
* 2026-12-31 (UTC): Gemini's reviews of C1, C2 and C3 in; rulings in the three triage files. Profiles, grid and MCMC become one pull request (from `tmp-301-mcmc`), fixes by the worker of C3.
* 2026-12-31 (UTC): a worker session reports a warning on the seven-day usage limit (resets 2027-01-01 04:00 UTC): no new sessions until then but what is needed.
* 2026-12-31 (UTC): rename final: 978853a8 with #303 merged in by me: 4baf5353 on `301-rdev-est`; key 301r; to be opened after opal pull 439 is merged.
* 2026-12-31 (UTC): **user: do not hold back new work because of the usage limit.** Started: build of #361 with #373 (the study's session), #302 (new session), last part of #301: benchmarks, import, clean-up (new session). The names follow the fixes of C1 to C3.
* 2026-12-31 (UTC): #302: design agreed: numbers in the table, start from the model's own level of the index, a stored configuration always stays centred (differs from R41 and the issue: for the user, with the pull request).
* 2026-12-31 (UTC): #301, last part: plan agreed; handlers of the 0.2.0 engine stay until #309. To clear up: 20 gradients with random deviations take 8.1 s on the new engine and 3.8 on 0.2.0 (one run; memory 0.61 against 1.89 GB).
* 2026-12-31 (UTC): #361 + #373: design agreed, two pull requests (map and density; adjustment and the three functions). Asked the user: should `init_from()` leave fixed values of the configuration alone? (recommended: yes)
* 2026-12-31 (UTC): **DECISION (user): `init_from()` keeps fixed values by default, an option replaces them; both well documented with minimal examples** (`prs/361-deviation-map/decisions.md`).
* 2026-12-31 (UTC): #360/#435 at 3913e371 with the CV rule (54,044 checks, 0 failures); reviewer's short look, then Gemini.
* 2026-12-31 (UTC): opal pull 439 (#303) green (53,658 checks on three R versions, 0 failures); merge command to the user, then the rename (key 301r).
* 2026-12-31 (UTC): random deviations: the slower gradients come from the compression of the Hessian, not from the new engine (Opakapaka, one run: 20 gradients 10 s with, 5.9 without, on both engines; build 3.5 against 12.7 s; memory 0.6 against 2 GB). Whole fits run on hosted machines (`tmp-301-laplace`).
* 2026-12-31 (UTC): #360/#435: third look: four points, one of numbers (0.2.0 engine with K multipliers), with the worker.
* 2026-12-31 (UTC): #301 last part: benchmarks: equal code passes 6 of 6 hosted runs, a slow-down on purpose fails the gate; four new cases. Random deviations: table in OPEN-ITEMS; my statement to the user that both engines take the same time was from a busy machine and is corrected.
* 2026-12-31 (UTC): #302: study on the prior of the uncentred q in, numbers checked by me: SD 5 moves B0 by at most 0.36% (0.04 SE) with full data, SD 1.5 by up to 4%. Asked the user to confirm SD 5. Upper bound of 10 times the start for strongly depleted stocks: with the worker.
* 2026-12-31 (UTC): #301 profiles, grid, MCMC as one: 8f3582cd on `tmp-301-mcmc` (55,104 checks, 0 failures); both reviewers look at the fixes since ea1e15b6; the other workers base on it. Readable and internal names started (new session).
* 2026-12-31 (UTC): readable and internal names: design agreed (`names = c("readable", "internal")`, `opal_parameter_names()`; session_01DnfY2HY68tBcj9J14nytev).
* 2026-12-31 (UTC): #301 profiles, grid, MCMC: review B's last look at 8f3582cd clean; waiting for A.
* 2026-12-31 (UTC): #301 profiles, grid, MCMC: review A's last look: code right, draft to complete; then branch `301-profiles-grid-mcmc`, key 301c, after the rename is merged.
* 2026-12-31 (UTC): #301 profiles, grid, MCMC final: f45de1b1 on `301-profiles-grid-mcmc`, last diff read by me; key 301c; to open after 439 and the rename are merged. Their merge closes #410; #411 stays open for today's engine.
* 2026-12-31 (UTC): #301 last part: both pull requests built (import 8db54c7c, benchmarks 8085efe7; 55,212 checks, 0 failures); review started; the worker studies the cost of the cap.
* 2026-12-31 (UTC): #360/#435 frozen for Gemini at 991d1649 (54,078 checks, 0 failures); last change read by me; command to the user.
* 2026-12-31 (UTC): **merged: opal pull 439 (#303)**, `dev` = 0e9e676f, fork mirrored; opened: opal pull 440 (rename, 4baf5353), monitor watches; Gemini's review of #360/#435 started by the user (991d1649).
* 2026-12-31 (UTC): **DECISION (user): the default prior on the uncentred catchability keeps SD 5, final** (`prs/302-catchability-unit/decisions.md`).
* 2026-12-31 (UTC): study of the cost of the cap finished: the cause of the slower gradients with random effects; no cheaper exact form; stays.
* 2026-12-31 (UTC): #302 built: 2e08abaf on `tmp-302-catchability-unit` (54,206 checks, 0 failures); review started.
* 2026-12-31 (UTC): #301 last part: review in: one blocking point (an error that stops right models), rulings in triage.md, with the worker.
* 2026-12-31 (UTC): #302: review in, nothing blocking; rulings in triage.md. Hyperstability with the uncentred q: numbers for a decision of the user.
* 2026-12-31 (UTC): #361/#373 built (both parts), last suites running.
* 2026-12-31 (UTC): #302: numbers on hyperstability in; asked the user: V relative to its unfished level under `"uncentred"` (recommended). Stock Synthesis: V to the power without a reference (SS_expval.tpl, read by me).
* 2026-12-31 (UTC): readable and internal names built: 189eafda on `tmp-301-parameter-names` (55,288 checks, 0 failures); review by the reviewer A of profiles.
* 2026-12-31 (UTC): #302: review worked in at 65ef635c (54,247 checks, 0 failures); waits for the user's answer on hyperstability, then the reviewer checks (also: a default prior is known by its lower bound; `.opal_same_number()` is relative now).
* 2026-12-31 (UTC): names: review in, nothing blocking; rulings in triage.md, with the worker; then Gemini.
* 2026-12-31 (UTC): random effects: runs of IO yellowfin in; question to the user next. #301 last part: fixes built (55,268 checks, 0 failures), last checks running.
* 2026-12-31 (UTC): #301 last part: fixes at d60d0906 (benchmarks, to be merged first) and d806760d (import); 55,268 checks, 0 failures; reviewer checks.
* 2026-12-31 (UTC): #301 last part: benchmarks ready (d60d0906), to be opened after profiles, grid and MCMC are merged; import: two small fixes, then Gemini.
* 2026-12-31 (UTC): **DECISION (user): hyperstability relative to the unfished stock under `"uncentred"`, provided that the estimated results do not change** (`prs/302-catchability-unit/decisions.md`).
* 2026-12-31 (UTC): #301 import frozen for Gemini at 67ff9d03, prompt written; benchmarks on `301-benchmarks` (d60d0906), key 301k, after 301c is merged. Asked the user: compression always on with a setting to switch it off (recommended).
* 2026-12-31 (UTC): **DECISION (user): with random effects the new engine always compresses the Hessian (saves memory), with a setting to switch it off** (`prs/411-memory-setting/brief.md`).
* 2026-12-31 (UTC): **DECISION (user): #411 on today's engine: it stays as it is, with only a clearer message.**
* 2026-12-31 (UTC): user out for most of the day (Hawaii), no Gemini reviews until back; merges and opening pull requests work from the phone. Collect: Gemini on #301 import, then the names and #302 when frozen; #360's report is with the user. Few messages.
* 2026-12-31 (UTC): #302: hyperstability relative to unfished built; same model as the other forms; fits from the default start can end in other optima. Tell the user in the evening.
* 2026-12-31 (UTC): opal pull 440 (rename) green (53,859 checks on three R versions, 0 failures); merge command to the user, then 301c. dev 0e9e676f: 4 of 5 runs green, coverage still running.
* 2026-12-31 (UTC): #361/#373 built in two stacked branches: 7cc164fc (map and density) and e12cd39d (bias adjustment, tuning, init_from); 55,295 checks, 0 failures; review started.
* 2026-12-31 (UTC): names frozen for Gemini at 93e6e44e (55,342 checks, 0 failures); prompt written.
* 2026-12-31 (UTC): #411 built: eaeaf5bf on `tmp-411-memory-setting` (55,202 checks, 0 failures); review by the reviewer of the last part of #301.
* 2026-12-31 (UTC): #361: review of part 1 in, nothing blocking; both parts become one pull request; part 2 in review.
* 2026-12-31 (UTC): #361/#373: review of part 2 in, nothing blocking; rulings in triage.md, with the worker.
* 2026-12-31 (UTC): #302: final head ddce3b13 with hyperstability relative to unfished (54,281 checks, 0 failures); reviewer checks, then Gemini.
* 2026-12-31 (UTC): #411: review in: code right, but the setting gains nothing in a fit; ask the user with a timing of a Laplace chain.
* 2026-12-31 (UTC): #302: check in: three small points, then Gemini.
* 2026-12-31 (UTC): #302 frozen for Gemini at 9c4168d6; prompt written.
* 2027-01-01 (UTC): #361/#373 in one branch, ceb56a25 (67,805 checks, 0 open failures); reviewer's second look, then Gemini.
* 2027-01-01 (UTC): #411: timings in (chain 19% faster without saving, 5 times the memory); the user is asked whether the setting stays.
* 2027-01-01 (UTC): #361: second look: one should-fix (typed ramps come out mixed), count of checks to be corrected (55,161, not 67,805); then Gemini.
* 2027-01-01 (UTC): user merged opal pull 440 (rename) and opened 441 (profiles, grids, MCMC; head f45de1b1; its merge closes #410). Next: read its checks to the end, walk-through, merge; then 301k (benchmarks).
* 2027-01-01 (UTC): #361/#373 frozen for Gemini at f7174240 (55,192 checks, 0 failures; 67,805 was a double count of printed lines); last diff read; prompt written. Gemini queue: import, names, #302, then #361.
* 2027-01-01 (UTC): **DECISION (user): #411: the setting to switch memory saving off stays, as an option**, after the timings (one fit mostly the same, a long chain 19% faster with 5 times the memory).
* 2027-01-01 (UTC): user: five Gemini reviews are fine: #411 gets one too (prompt for 7cde8563). Queue: import, names, #302, #361, #411; commands given.
* 2027-01-01 (UTC): #411: check of 7cde8563: one should-fix (message too often), two nits; worked in after Gemini.
* 2027-01-01 (UTC): #411: user: do the fix now; worker on it, then the Gemini prompt gets the new head.
* 2027-01-01 (UTC): #411 fixed: e86f91af, frozen; Gemini prompt points to it; whole suite running on it.
* 2027-01-01 (UTC): #411: e86f91af: whole suite 55,222 checks, 0 failures, 42 skipped; R CMD check clean (2 known notes).
* 2027-01-01 (UTC): Gemini on #360 in; five findings run again and true; triage with the worker. 441: R CMD check failed on R release, one test of MCMC in processes (both chains "initialization failed"), 54,974 other checks pass; C3 worker looks for the cause, also Copilot's four comments.
* 2027-01-01 (UTC): 441: cause found: the R package future, which parallel chains need, was nowhere asked for (StanEstimators only suggests it); fix 681d39b7 on `tmp-301-c-fixes` (diff read by me; reviewer checks); three of four Copilot comments true and fixed. ASKED the user: callr and future in Imports (recommended) or Suggests.
* 2027-01-01 (UTC): 441: reviewer: fix right, nothing blocking; five tests to add; waits for the user's choice (Imports or Suggests).
* 2027-01-01 (UTC): #360: Gemini's ten points fixed, b6127ebe (54,416 checks, 0 failures; merges with dev 23ffc0f1); reviewer's last check, then pull request.
* 2027-01-01 (UTC): 441: all four legs failed in the same test (future missing); dev 23ffc0f1 green. Pushed the fix to the branch of 441: c2c22bf1, with Suggests, so that CI shows that the lockfile restores; the user's choice on Imports may add a commit.
* 2027-01-01 (UTC): #360: last check in: two small rulings; then merged with dev, suite, pull request (branch 360-min-age).
* 2027-01-01 (UTC): #360/#435 ready: 360-min-age at 349fe0c7 (dev 23ffc0f1 merged; 54,881 checks, 0 failures); last diff read by me; key 360; command to the user.
* 2027-01-01 (UTC): 441 at c2c22bf1: lockfile restores, chains run in CI, 55,021 pass; one test fails on all legs (the new check comes before the one of the loaded opal, and the test hides the library): C3 worker reorders and reproduces CI's library layout. #360 not opened yet; Gemini's five reports and the Imports choice open.
* 2027-01-01 (UTC): 441: 0d78cec3 pushed (order of the two checks; a test that kept the libraries emptied), reproduced with CI's library layout (whole suite 55,174 passed there). Imports commit f99c3326 waits, local at the C3 worker.
* 2027-01-01 (UTC): user opened #360/#435 as opal pull 442 (349fe0c7); its merge closes #360 and #435; then #433 and #308 can start.
* 2027-01-01 (UTC): **DECISION (user): callr and future stay optional for now (option B, as 441 is at 0d78cec3)**; parallel running across opal's functions becomes an issue for after stage 1b (first noted 2026-12-24); draft 06, key parallel in post-issue.sh.
* 2027-01-01 (UTC): user posted the issue on parallel runs: N-DucharmeBarth-NOAA/opal#443 (after stage 1b, no milestone).
* 2027-01-01 (UTC): Gemini on #411 in: one finding that matters (MCMC with the setting off), the rest small; triage with the worker. Four reports to come.
* 2027-01-01 (UTC): Gemini's five reports in and triaged (names 93e6e44e, import 67ff9d03, #361 f7174240, #302 9c4168d6, #411 e86f91af). Most important: centred and uncentred q are different models in Laplace fits (B0 1% apart on a small model): measured on real models, then a question to the user.
* 2027-01-01 (UTC): #302: numbers on q with random effects in; reviewer checks them on their own; then the question to the user (a, b, c in decisions.md).
* 2027-01-01 (UTC): #302: numbers on q checked and confirmed; question to the user in the morning.
* 2027-01-01 (UTC): **DECISION (user): with random effects opal averages over uncentred catchability by default, with a setting**; both forms stay options; issue draft 07, key average-q.
* 2027-01-01 (UTC): user posted N-DucharmeBarth-NOAA/opal#444 (average over uncentred q; milestone stage 1b; no dates on the board yet: after #302, before #306).
* 2027-01-01 (UTC): #411: c04c5c1b after Gemini (55,325 checks, 0 failures; 441's head merged in); reviewer's last check; pull request after 441.
* 2027-01-01 (UTC): names: 3cfe2db9 after Gemini (55,471 checks, 0 failures; 441's head merged in); reviewer's last check.
* 2027-01-01 (UTC): #411 checked: 411-memory-setting at c04c5c1b, key 411; to open when 441 is merged.
* 2027-01-01 (UTC): names: last check of 3cfe2db9: ready, three nits; worker does them and pushes 301-parameter-names; to open after 441.
* 2027-01-01 (UTC): names: 301-parameter-names at 0464cfb6, key 301m; no conflicts with 411, 360; to open after 441.
* 2027-01-01 (UTC): import: 9ee34a05 after Gemini (55,291 checks, one old expectation updated on purpose: order of index rows with creep within a step on 0.2.0's engine; to name to the user in the walk-through); reviewer's last check.
* 2027-01-01 (UTC): #302: b5ec33b9 after Gemini (54,343 checks, 0 failures); reviewer's last check. #444: brief written, started by the same worker.
* 2027-01-01 (UTC): #302: last check: code right; draft, NEWS and help have to name that form() by block or season gives other centred starts (B0 561.9 to 558.4 on a small model); then branch 302-catchability-unit. TELL THE USER in the walk-through.
* 2027-01-01 (UTC): import: last check: ready but for nits; branch 301-import to come; opens after 301k (benchmarks) is merged.
* 2027-01-01 (UTC): 442: memory job failed on 349fe0c7: opaka_setup 13.92 MB, +10.4% of its baseline, limit 10%. Foreseen for the import, overlooked for 442: the baseline row renewed in 301-benchmarks cures it. ORDER NOW: 441, then 301k (benchmarks), then 442 (merge dev into it, checks again), import, 302. 411 and names touch set-up little: their memory job to be looked at.
* 2027-01-01 (UTC): import ready: 301-import at 1d217a07, key 301i; opens after 301k; conflicts with 442 in three files (second one merges).
* 2027-01-01 (UTC): **441 green on 0d78cec3: 55,025 checks on each of three R versions, 0 failures, timing, memory, coverage, reference.** Commands to the user: text, merge (close #410), then open 301k, 411, 301m. 442: tests green (54,737), only the memory row; Copilot's three points with the worker.
* 2027-01-01 (UTC): #361/#373: 3fd2de2e after Gemini (55,333 checks, 0 open failures); reviewer's last check; then the names merged in, pull request after the import.
* 2027-01-01 (UTC): 442: Copilot's points done on tmp-360-min-age 1aeef23e (one true, one partly, one answered); waits for 441 and 301k, then merge of dev, suite, push.
* 2027-01-01 (UTC): #361: last check in, one small fix; then names and import merged in, suite, branch 361-bias-adjustment.
* 2027-01-01 (UTC): user: Copilot's comments have to be resolved (441 not merged yet; 445 benchmarks and 446 memory setting are open). resolve-copilot.sh answers and resolves them, answers in copilot/<number>.tsv: 441 and 442 ready (442 after its push). **From now on: read Copilot's comments on every pull request, prepare answers, and give the command before the merge.**
* 2027-01-01 (UTC): user holds the merge of 441 and wants to go over it in more detail first; command for Copilot's comments given alone.
* 2027-01-01 (UTC): 441: Copilot's four comments answered and resolved by the user.
* 2027-01-01 (UTC): user asked to reconcile opal's MCMC checks with Monnahan's good-practice paper (R-hat < 1.01, ESS > 400 for all parameters and quantities of interest, no divergences; report them; prior and posterior predictive checks; PSIS-LOO). opal: ESS 100, parameters only, tree depth stricter. Asked: a small follow-up (ESS 400, outputs checked too, one-line report).
* 2027-01-01 (UTC): **DECISION (user): follow-up on the MCMC check: ESS 400 by default, R-hat and ESS also for spawning biomass and depletion, and the three diagnostics in summary(); no range of depletion or any other management quantity: "Models should principally be judged on their statistical performance first".** Brief `prs/mcmc-check-standards/brief.md`; C3 worker. 441 on hold while the user goes over it: parts 4 and the check done, profiles next.
* 2027-01-01 (UTC): **DECISION (user): plot_opal_profile() gets lines by component, and by fishery within a component, like r4ss's PinerPlot**; small pull request after 441 and the names; brief `prs/profile-plot-components/brief.md`; worker of the names.
* 2027-01-01 (UTC): user: grids are fine for now; **to note for later: combining structural and estimation uncertainty across models, possibly with unequal weights, from MCMC draws** (OPEN-ITEMS; no issue yet). All parts of 441 gone over; waiting for the word on the merge.
* 2027-01-01 (UTC): **opal pull 441 merged by the user, #410 closed.** dev mirrored to the fork. Next: 445 (benchmarks), then 442 (merge dev, suite), import 301i; 446, 447 in any order.
* 2027-01-01 (UTC): user: profile plots: option to connect the points with a line (with the worker).
* 2027-01-01 (UTC): #302 ready: 302-catchability-unit at 1c0b6fcf (55,511 checks, 0 failures), key 302; opens after 445; conflicts with 442.
* 2027-01-01 (UTC): MCMC check: built, tmp-mcmc-check-standards 0a705ffd (55,274 checks, 0 failures); review started.
* 2027-01-01 (UTC): #361/#373 ready: 361-bias-adjustment at 6ca2df7c (55,875 checks, 0 failures; names and import merged in), key 361; opens after 447 and the import; conflicts with 302 and 442.
* 2027-01-01 (UTC): MCMC check: reviewed, nothing blocking; two rulings; then Gemini.
* 2027-01-01 (UTC): profile plots built: tmp-profile-plot-components 2da0cf2e (55,642 checks; pictures looked at); review started.
* 2027-01-01 (UTC): profile plots reviewed: nothing blocking; fixes, then Gemini.
* 2027-01-01 (UTC): MCMC check frozen for Gemini at a9cd67b6 (55,309 checks, 0 open failures); prompt written.
* 2027-01-01 (UTC): #444 built: tmp-444-average-catchability 8a8f9d67 (55,698 checks, 0 failures); review started.
* 2027-01-01 (UTC): CI: dev 864ed2ce green. **447 (names) green on 0464cfb6, 55,431 checks, no Copilot comment: ready to merge.** 446 (memory setting) green on c04c5c1b, 55,179 checks, nine Copilot comments: 4, 5, 9 with its worker (new head to come), 1, 2, 3, 6, 7 concern code of 440/441 already in dev: follow-up `tmp-301-followups` (C3 worker), 8 answered by the merge of 441. 445 (benchmarks) failed only because its head was made before the fix of 441 (package future): dev merged in, new head 803263a8, checks run again; two Copilot comments to answer.
* 2027-01-01 (UTC): profile plots frozen for Gemini at 98267f20 (55,685 checks, 0 failures), prompt written. #444 reviewed: averaging right; joint MCMC keeps the bounds of q (ruling); fixes, then Gemini.
* 2027-01-01 (UTC): 446: d3b08846 (Copilot 4, 5, 9 fixed; 55,349 checks, 0 failures), checks run again; nine answers ready.
* 2027-01-01 (UTC): follow-ups after 441: tmp-301-followups c1c0c861 (five points of Copilot; 55,212 checks, 0 failures); review started.
* 2027-01-01 (UTC): follow-ups reviewed, nothing to change: 301-followups at c1c0c861, key 301u; small, no Gemini.
* 2027-01-01 (UTC): #444 frozen for Gemini at 10afa7fa (55,726 checks, 0 failures), prompt written. Gemini queue: MCMC check, profile plots, #444.
* 2027-01-01 (UTC): 301-followups at 91d7a850 (names merged in; 55,618 checks, 0 failures); opens after 447.
* 2027-01-01 (UTC): **445 green on 803263a8 (55,093 checks), 447 green on 0464cfb6**; 446 (d3b08846) has only test-coverage left.
* 2027-01-01 (UTC): **446 green on d3b08846 (55,203 checks).** Morning message: merge 447, 445, 446 (close #411); open 301i, 302, 301u; Gemini: MCMC check, profile plots, #444. Then: 442 (merge dev, suite), 361.
* 2027-01-01: **opal pulls 447, 445, 446 merged by the user, #411 closed** (dev 09672bb7). Opened: **448** (import, 1d217a07), **449** (#302, 1c0b6fcf), **450** (follow-ups, 91d7a850). 442: its worker merges dev now. Gemini on #444 in and triaged; the MCMC check and the profile plots are with the user.
* 2027-01-01: Gemini on the profile plots in and triaged; with the worker.
* 2027-01-01: user asks whether the pre-release 0.2.9003 brings a new vignette or refreshed ones, so that the dev site stays useful. Nothing was planned before #306 (articles move to the new engine there). Proposed: one article "A first assessment on the new engine" (Opakapaka: configuration, setup, fit, diagnostics, profile by component, grid, MCMC check, what does not work yet), a short note with a link at the top of the existing ones, NEWS filled in at the pre-release; the rest with #306. Waiting for the answer.
* 2027-01-01: **DECISION (user): yes, one new article on the new engine for 0.2.9003, with a note and link in the existing ones**; brief `prs/new-engine-article/brief.md`. Add to the list before the pre-release: 448, 449, 450, 442, #361, MCMC check, profile plots, article.
* 2027-01-01: user: a Fable reviewer for the article: (a) usability of the new functionality with fixes of the code, (b) flow and readability. Started with (a), before they see the article; (b) when it is ready. Brief `prs/new-engine-article/review-brief.md`.
* 2027-01-01: article: outline good; worker finds B0 8% apart between the engines under the default preset (4,559 and 4,218 t) for Opakapaka from plain tables, and a default fit at a bound (theta of the commercial lengths): asked for what the 8% is made of.
* 2027-01-01: usability review (Fable) in: all steps work, 15 findings; small fixes before 0.2.9003 (`prs/usability-fixes/brief.md`). #6 comes with #361, `init_from()` keeping fixed values too. Checked by me: Opakapaka without Newton steps ends at gradient 0.0014 (new engine) and 0.0058 (0.2.0), limit 0.001, B0 4,499.06 against 4,499.07; one step cures both. IO yellowfin (310 parameters): 6 to 8 s a step, 140 MB. **Question to the user:** Newton steps by default on the new engine, without random effects, only when the gradient is above the limit (recommended).
* 2027-01-01: the 8% in B0 in the article's model (4,559 against 4,218 t) is the rule for selectivity at length within an age (#417): switching only that gives 4,217; with all rules switched both engines agree to 4e-6 (worker; nine starts each).
* 2027-01-01: **DECISION (user): on the new engine `opal_fit()` takes the last Newton steps by itself when the gradient is above the limit, and records that it did;** details in `prs/usability-fixes/brief.md`, its pull request brings it into spec and help.
* 2027-01-01: user asks what #311 and #312 wait on. Answer: #301 is done as far as they need it; #311 needs the first age of #360 (442) and the catchability of #302 (449), both nearly in; #312 takes its tables and plots from #311, but `opal_osa()` itself can start (calculations are in since #300). Planned for 20 and 29 January for room, not for need. Proposed: start #311 now, plots of the fit first (plot_cpue, plot_composition), `opal_osa()` beside it. Waiting for the answer.
* 2027-01-01: **DECISION (user): start #311 and the residuals of #312 now** (planned for 20 and 29 January). Briefs `prs/311-tables-plots/brief.md` (first the fit to the data, then `get_*()` and plots, then #398) and `prs/312-osa/brief.md` (`opal_osa()` only). The pre-release 0.2.9003 does not wait for them.
* 2027-01-01: user thinks the comment on #312 is posted (about 17:40 UTC); monitor asked to look. Check of the records at the user's question: every decision since 2026-12-29 is in STATUS and has a devlog entry; the branch is 400+ commits ahead of `main`, whose copy of this folder is of 2026-12-30. Offered: a records pull request now, and archiving five finished sessions (301 B3 worker, 301 C1 reviewer B, 303 worker and reviewer, 301 C3 reviewer B; their files are all on this branch).
* 2027-01-01: article ready in a first version (fork `tmp-new-engine-article` 3e70977a, 82 s); read by me; part (b) of the Fable review started. Small fixes from it added to `prs/usability-fixes/brief.md`. Not run yet: suite, package check, whole site.
* 2027-01-01: user: archive and open the records pull request. Five sessions archived (301 B3 worker, 301 C1 and C3 reviewers B, 303 worker and reviewer). HANDOVER rewritten to today's state.
* 2027-01-01: Gemini on the MCMC check in and triaged; with the worker. All Gemini reports are in.
* 2027-01-01: #311 design in (`prs/311-tables-plots/design.md`). Asking the user one at a time: default view of plot_composition() (proposed: summed over years by fleet, each sample as an option), then names of the two tables, then scale of plot_cpue().
* 2027-01-01: article: the new rule of #417 is not closer to SS3's spawning biomass in level (OPEN-ITEMS); the article makes no such claim. User told.
* 2027-01-01: #312 residuals, design in: without random effects seconds; with them exact residuals take about 1 to 1.5 h for Opakapaka and an ESTIMATED one to three weeks for IO yellowfin and WCPO bigeye. Asked the worker for alternatives (residuals at one draw of the random effects; faster or parallel evaluation; a part), then the default goes to the user. My ruling (proposed): the first value of a q with opal's wide default prior has no residual.
* 2027-01-01: user asks how SS3 and MFCL choose the likelihood by fleet. Checked: opal's engine has it per sample, only opal_setup() refuses (left over from #300); small pull request after the usability fixes.
* 2027-01-01: readability review of the article in; rulings `prs/new-engine-article/triage.md`: shorter, and the part on moving from today's engine becomes a second short article.
* 2027-01-01: **DECISION (user): `plot_composition()` starts with the samples summed by fleet, single samples as an option.** **DECISION (user): a plot of mean length or weight over time, observed against expected, with quantile bars** (`prs/311-tables-plots/decisions.md`; moves from the rest of #312 into #311's first part). Next question: names of the two tables.
* 2027-01-01: **DECISION (user): the tables of observed and expected values are `get_composition_fit()` and `get_index_fit()`.** User agrees that the composition likelihood can differ by fleet, asks about problems. Next question: scale of `plot_cpue()` with several indices.
* 2027-01-01: **DECISION (user): `plot_cpue()` gives each index its own y-axis, seasons of one index share one.** All three questions of #311's design are answered. Article revised (opal `tmp-new-engine-article` 2db85da5, two pages), reviewer checks it.
* 2027-01-01 18:48 UTC: user: 448 has failed checks; away for a few hours: collect decisions, commands and Gemini reviews for their return (`FOR-YOU.md`). #361 at d59695dd (dev and 450 merged in, 56,164 checks, 0 failures). Comment on #312 is posted (monitor).
* 2027-01-01: #311: first pictures of the mean size over time sent to the user. They show samples of IO yellowfin compared with a flat composition (steps without catch?): worker settles what it is.
* 2027-01-01: articles checked by the reviewer, nothing in the way of the pre-release; last small points with the worker.
* 2027-01-01: articles ready at f395363d (wait for usability fixes and merges). **Fault found:** `opal_mcmc(adapt_delta = )` has no effect, without a message (both engines, also in an article); fixed in the MCMC check's pull request.
* 2027-01-01: the steps in the mean size of IO yellowfin: samples in quarters without catch under the legacy preset; opal warns; nothing to change (OPEN-ITEMS for the case study).
* 2027-01-01: **448's failure explained:** the memory check takes the head of the branch, not the merge, and that head stood on dev before 445, so it was judged by the old baseline (+14.0%). Merged with dev: +3.4% of the new baseline (448, 449 and 450 together +3.3%; measured by me). Merge commit d74459b3 is being tested, then pushed to `301-import`; CI runs again. Traps: a branch needs the dev that has its baseline, not only the merge.
* 2027-01-01: 448 updated to d74459b3 (dev merged in; the files concerned, 17,281 checks, 0 failures; memory +3.4%).
* 2027-01-01: #444 fixed after Gemini: b6490c87, 55,793 checks, 0 failures; reviewer checks; worker merges #361, #302 and #444 on a throwaway branch.
* 2027-01-01: profile plots fixed after Gemini: 7dc80c91, 56,302 checks, 0 failures; reviewer checks; key `plots`, opens after 450.
* 2027-01-01: #444: check of the fixes good, one message to word; then it waits for #361 in dev. No further Gemini review.
* 2027-01-01: profile plots: check good, two one-line fixes with the worker.
* 2027-01-01: profile plots ready: d8937e57 (last diff read by me), key `plots`, opens after 450.
* 2027-01-01: MCMC check after Gemini: ebfb6da6, 56,079 checks, 0 failures, with the cure for adapt_delta; reviewer checks; key `mcmc`, after 450.
* 2027-01-01: 442 at fa4c2822 (dev merged, 56,708 checks, 0 failures, memory 1.004 of the new baseline); CI runs.
* 2027-01-01: MCMC check ebfb6da6: reviewer's check good (1,408 made-up sets of draws judged as before), small fixes with the worker.
* 2027-01-01: usability fixes built: c109e983, 56,184 checks; in review by two (code; the same user again). Likelihood per fleet started on top.
* 2027-01-01: usability fixes, second pass of the same user: all findings gone or better, four small ones with the worker.
* 2027-01-01: #311 part 1 built: `tmp-311-data-fit` 1f7fc37d (56,954 checks); review started; Gemini after its fixes. Part 2 begins.
* 2027-01-01 19:36 UTC: no failures: 448 (memory running), 449 (two checks left), 450 (two left), 442 (memory passed), dev all green; no comments of Copilot. Order planned: 450, 448, 449, then 442 with a merge prepared now, then 361, plots, mcmc.
* 2027-01-01: articles on top of the usability fixes, import, profile plots and MCMC check: 2c109aa7 (render in 59 and 25 s). Conflicts for later: 448 with the usability fixes (print of an object), CONFIG-SPEC rows. tmp-360-302 44e78fd6 (16,043 checks, 0 failures); all three are to be added.
* 2027-01-01: MCMC check at 146b3512 (last fixes, draws kept with stop_on_failure).
* 2027-01-01: #311 part 1: review in, tables right, six points on the plots; rulings in triage.md. The bars of `plot_cpue()` become 95% (1 SD today): tell the user.
* 2027-01-01: usability fixes reviewed: nothing blocking (186 random fits, no step ever gave a higher objective); two points and a ruling on fits that hit the iteration limit, with the worker.
* 2027-01-01: #312: alternatives to weeks of exact residuals measured (`prs/312-osa/alternatives.md`); default with random effects is the first decision for the user (FOR-YOU.md). Exact part built: `tmp-312-osa`, 55,526 checks.
* 2027-01-01: example for the user: Opakapaka (penalised fit) with catchability growing 3% a year from 1990: index SDNR 0.93 as without the drift, B0 5,885 for 4,565 t, recruitment deviations up by about 0.4 in the last 20 years (`prs/312-osa/example-drift.*`).
* 2027-01-01: **DECISION (user): with random effects the fast residuals are the default, with a note on what they hide and the exact ones as a recommended last step** (`prs/312-osa/decisions.md`). **DECISION (user): `plot_cpue()` with 95% intervals that tell the given SD from the extra SD.** Asked for: a plot of the trend in recruitment deviations (Merino et al. 2022); proposal with picture sent. The plots of #311 go into the new articles.
* 2027-01-01: #312 exact residuals ready for review: \`tmp-312-osa\` 74c712fc. Exact index residuals alone: about 62 evaluations a value, so some 20 h (IO yellowfin) and 3 days (WCPO bigeye) on one core, twice my estimate to the user. **Found:** \`opal_from_legacy()\` drops weight compositions that are only in prepared form (\`wf_*\`) without a word.
* 2027-01-01: recruitment trend plot: user wants the upper panel, doubts the lower; proposed in its place: unfished biomass with the deviations relative to B0. Waiting for the answer.
* 2027-01-01 21:00 UTC: 442's next head is prepared: `tmp-360-302` 8044a5ff, tree 9a1b4a6d02cf, with 448, 449, 450 (57,206 checks, 0 failures, memory 1.041). When the three are in dev: tell #360's worker, compare the tree, push to 360-min-age.
* 2027-01-01: **DECISION (user): plot of the recruitment trend with both panels, the lower one with the unfished stock relative to B0;** brief `prs/recruitment-trend/brief.md`, with #311's session.
* 2027-01-01 21:05 UTC: **449 and 450 green; 448 all but test-coverage (running).** 442 (fa4c2822): only timing-ab fails: peak memory of today's engine for IO yellowfin, objective and gradient, +10.3% and +10.5% (limit 10%); measured here now with the same harness.
* 2027-01-01: 442's memory failure measured here with the CI's harness: no difference (195 to 207 MB on both sides). In the CI both cases rise by the same 22 MB, so perhaps a step of R's heap and not chance: #360's worker looks for the cause, and measures the next head on a hosted machine before it is pushed. No rerun to get green.
* 2027-01-01: **records pull request, sandbox 42, merged by the user** (main 3e9796f6). The user reruns 442's timing check. IO yellowfin, samples without catch, checked by me: fleet 10 all quarters of 1981 to 1987 (24 samples), fleet 12 mostly July to September (20 of 29), fleet 13 16 samples; the user is asked whether catch is missing there.
* 2027-01-01 21:15 UTC: merge commands for 450 and 449 (closes #302) given; 448 when its last check ends. After them: key mcmc opens without conflict; profile plots (one file), #361 (four files), usability fixes (three), #444 (three) merge dev first.
* 2027-01-01 21:16 UTC: 448, 449 and 450 all green, but **Copilot has four comments, which I had told the user it had not** (the monitor saw none until then). Checked: 450's is wrong (run); 449's is right (shared q and a change of unit: two starts for one parameter; starts only), fixed with #444; 448: no new scientific version, as for 442; the wording of one rare error goes into the usability fixes. Answers prepared.
* 2027-01-01: **DECISION (user): `plot_mean_size()` and `get_mean_size_fit()`, plot and names, as they are.**
* 2027-01-01: #312 exact part reviewed: residuals right, nothing blocking; rulings in triage.md, with the worker.
* 2027-01-01: #312: measured times of exact index residuals (2 and 18 days), the last 20 years are enough for a slow drift, and the trend test settled by simulation (`prs/312-osa/decisions.md`).
* 2027-01-01 about 21:25 UTC: **450, 449, 448 merged by the user, #302 closed.** All of #301's code is in but the usability fixes, profile plots and MCMC check. dev mirrored. Workers bring their branches up; key mcmc opens now.
* 2027-01-01: MCMC check opened by the user as opal pull 451 (146b3512).
* 2027-01-01: 451: GitHub finds a conflict with dev (two common ancestors) where git finds none; dev merged into it (02b8ec9a), tests running, then pushed. The user asks for the two articles again.
* 2027-01-01 21:40 UTC: 451 at 02b8ec9a (dev merged in, 1,364 checks of the files concerned, 0 failures).
* 2027-01-01: **DECISION (user): two articles, the second is fine; both are finalised only when #311 and #312 are done.** Two changes to the first (`prs/new-engine-article/triage.md`). Question: does the pre-release 0.2.9003 wait for them? 442's timing check passed in the user's rerun; cause of the first failure still looked for.
* 2027-01-01: #311 part 1 frozen for Gemini at fd8fcae3 (57,573 checks, 0 failures), prompt written, reviewer checks the fixes; part 2 and the recruitment trend are built.
* 2027-01-01: #444 at a4efceec (init_from() with a shared q fixed); trial merge with #361 ebaf8259; waits for #361 in dev.
* 2027-01-01: #311 part 1: check of the fixes good, two small points go on top with Gemini's.
* 2027-01-01: usability fixes at 984f5dd0 with dev (56,819 checks); last check by the reviewer, then key `use` opens; import of compositions that are only in prepared form is in it.
* 2027-01-01: profile plots at 4cf2b606 with dev (56,778 checks, 0 failures): command to open given (key `plots`).
* 2027-01-01: usability fixes: last check good, one rounding (half a fish) with the worker, then key `use` opens.
* 2027-01-01 22:30 UTC: 442 at a32a3eb2, pushed by me (tree 9a1b4a6d02cf, tested with 448 to 450); CI runs. Its worker measures the memory on hosted machines.
* 2027-01-01: usability fixes ready: e12fc932, last diff read by me; command to open given (key `use`).
* 2027-01-01: #312 residuals built, exact and fast: `tmp-312-draw` 494a7946 (55,586 checks, 0 failures), frozen for Gemini (prompt written) and the reviewer. Limit of 24 hours stays. `test-mcmc-processes-v7.R` failed once in 14 runs, text not kept: with the MCMC worker.
* 2027-01-01: #312, plan for the rest in: #390, then plot_prior_posterior(), then opal_msy() on #311 part 2. Three questions on MSY for the user (FOR-YOU.md).
* 2027-01-01 22:45 UTC: the CI monitor waits since 22:28 for the user's approval of a message to this session; the user is told. Read in its transcript: 451 no failures, one comment of Copilot (stop_on_failure leaves the earlier draws out of mcmc_history; with the MCMC worker); 442 a32a3eb2 running.
* 2027-01-01: #311 part 2 (f75f24de) and the recruitment trend (2eb7eb88) built, with their reviewer; then Gemini. Worker goes on with #398.
* 2027-01-01: #361 ready: 127db977 with dev (56,510 checks, 0 failures); key `361`. Order planned: 451, 442, then 361, use, plots, each with dev merged in.
* 2027-01-01: likelihood per fleet built: b9128926 on the usability fixes (56,941 checks, 0 failures); in review.
* 2027-01-01: #311 part 2 reviewed: right. Recruitment trend: the lower panel's "would stay at 1" is false (bias adjustment: 0.88 for Opakapaka with all deviations 0; checked); second reference line proposed, asked the user.
* 2027-01-01: 451: Copilot's comment is right; fixed on a small branch that follows, with the flaky test (cause found); answer prepared.
* 2027-01-01: **442's memory failure explained** by its worker: a step of R's heap while the model is built (live memory the same, 223.2 against 223.1 MB; the step is in dev too). On hosted machines fa4c2822 is 10% over dev and 8044a5ff 13% under dev with the three pulls. Equivalent code fails the gate in 1 to 4% of comparisons. Cure: another small amount of held memory in each round, limit unchanged; own pull request `benchmark-heap-step`.
* 2027-01-01: **DECISION (user): the recruitment trend plot gets the second line, the model with all deviations 0.**
* 2027-01-01: likelihood per fleet reviewed: nothing blocking; a shared theta between two kinds of distribution will be refused; with the worker.
* 2027-01-01 23:11 UTC: opened by the user: 452 (#361, 127db977), 453 (usability fixes, e12fc932), 454 (profile plots, 4cf2b606).
* 2027-01-01: **DECISION (user): the pre-release 0.2.9003 waits** for the plots of the fit, the residuals, the recruitment trend and the two articles (README, Waves). 454 is open too.
* 2027-01-01: **DECISION (user): MSY is based on an average of years given by the user, default the last year** (`prs/312-osa/decisions.md`).
* 2027-01-01: **DECISION (user): MSY over time periods given by the user, not only years, for the mix of fleets, selectivity and biology; the biology's period can be given apart; opal says when something changes within it.**
* 2027-01-01: **DECISION (user): MSY covers two sexes and seasons right away.** All questions on MSY answered.
* 2027-01-01 23:16 UTC: **451 all green** (02b8ec9a), merge command given; 442: timing and memory passed, four checks left; dev green but coverage running. Gemini on #311 part 1 and #312 started by the user. The monitor's send_message needs an approval each time (since 22:28): it writes its reports as final text now.
* 2027-01-01 23:20 UTC: #312 worker: checkpoints (`tmp-312-checkpoints`), #390, `plot_prior_posterior()` and the calculation of MSY built; whole suites running, no final heads. MSY for two sexes reaches users only with stage 11a (`opal_setup()` refuses partitions; corrected to the user). New small one: the gradient that decides in `opal_compare()`/`opal_multistart()`, `opal_data_weights()` with random effects.
* 2027-01-01 23:22 UTC: **451 merged by the user**: dev 250cbafb, fork's dev the same. Asked: `tmp-361-next` (452 with dev and 442), then `tmp-usability-next` (453 on it), so that the branches are ready when 442 is merged; MCMC's small branch takes dev in. The user takes a break.
* 2027-01-01 23:28 UTC: small branch after 451 `tmp-processes-test` f9904161 (flaky test: StanEstimators loses what a process wrote when all end at once; impossible `adapt_delta`/`max_treedepth` refused before sampling; the error of `stop_on_failure` has the earlier draws). Diff read by me: right. 51 runs under load and the whole suite running.
* 2027-01-01 23:50 UTC: **likelihood per fleet finished**: `likelihood-per-fleet` f964bfdf (57,005 checks, R CMD check clean; last diff read by me). Opens when 453 is in dev, with dev merged in (key `fleet` in open-pr.sh).
* 2027-01-01 23:50 UTC: #312: all five parts built. Checkpoints final (`tmp-312-checkpoints` 127902e2, 55,631 checks, one failure fixed and that test rerun; whole suite again with Gemini's fixes); #390 3301e9dc, prior and posterior 23cc4399, gradient/weights 85c5624f, MSY: suites running. Reviewer briefed on all.
* 2027-01-01 23:55 UTC: `benchmark-heap-step` 94126171 read by me: right; waits for the user's yes, because it changes a gate. Measured anew: equivalent code failed 11% before, 1.3% after; 25 MiB caught 60 -> 67%, 15 MiB 35 -> 24%. My numbers to the user (1-4%, 85-90%) were too good: corrected.
* #312 fast residuals, reviewer's second part: the draw is right; should fix: a random effect without a prior must be refused before the draw; `years` with gaps. With the worker.
* 2027-01-02 00:00 UTC: **442 all green** (a32a3eb2); merge command given. **452: timing-ab failed** on `io_yft_gr` peak RSS +10.3% (limit 10); the #360 worker checks whether it is the same step. 453, 454: no failures so far; Copilot: two comments on 453, one on 454, with the workers. #312 checkpoints reviewed: numbers identical, two should-fix, with the worker.
* 2027-01-02 00:02 UTC: `tmp-361-next` 41211c3b (452 with dev 250cbafb and 442): 57,649 checks, 0 failures; becomes 452's head once 442 is merged.
* 2027-01-02 00:04 UTC: Copilot's two comments on 453 true, fixed in 7c2d63b5 (`tmp-usability-next`), answers prepared.
* 2027-01-02 00:05 UTC: #390 final: `tmp-390-selectivity-messages` 3301e9dc (56,318 checks, 0 failures; one file errors only because opal was loaded from source there); in review. Fast residuals' fixes on `tmp-312-fixes` 3ee36a8b.
* 2027-01-02 00:05 UTC: Copilot's comment on 454 true, fixed in 06603d18 (`tmp-plots-next`), answer prepared.
* 2027-01-02 00:08 UTC: #390 reviewed: nothing blocking; it must move only starts on the edge of the grid; with the worker.
* 2027-01-02 00:13 UTC: #312 checkpoints: review's points taken, `tmp-312-checkpoints` 30bdc717; whole suite after Gemini's points.
* 2027-01-02 00:24 UTC: **452's memory failure is the same step** (live heap 249.9 MB in both; medians over 32 amounts 214.6 against 213.3 MiB). `benchmark-heap-step` 94126171 fails that pair too (+10.4%): the question to the user is taken back; second step being built (ten more amounts when over the limit, judged once by all fifteen).
* 2027-01-02 00:26 UTC: #390 9e79ee35: review's points taken, last diff read by me: right. Conflicts with #451 in the summary: dev is merged in by the worker, then it can be opened (branch `390-selectivity-messages`).
* 2027-01-02 00:28 UTC: #311 part 2 `tmp-311-stock-tables` 48c05187 and the recruitment trend `tmp-311-recruitment-trend` 9c628ef0 frozen for Gemini (57,783 checks on bdc78d91; the two commits after it in the trend's own file and test); one prompt for both. Francis multipliers by fleet in `tmp-311-data-fit-fixes` eb6e8643. #398 built (`tmp-311-fit-report` 5f045423), suite running; two questions to the user.
* 2027-01-02 00:30 UTC: #390 with dev: 20e31f0e (`390-selectivity-messages` the same), whole suite queued; the draft closes #390: its text has nothing beyond what is done.
* 2027-01-02 00:34 UTC: #398 reviewed: rows right, nothing blocking, five should-fix; rulings in `prs/398-fit-report/triage.md` (fit by data source on the page, selectivity only when asked). Trend, part 2 and Francis multipliers confirmed by the reviewer.
* 2027-01-02 00:36 UTC: `tmp-usability-next` 455f21a5 (453 on dev + 442 + 452; 58,178 checks, one test of #373 repaired: it asks for newton_steps = 5 on both engines, tolerances unchanged). Next in the chain: `tmp-plots-next` (454), then the likelihood per fleet.
* 2027-01-02 00:38 UTC: `plot_prior_posterior()` final: `tmp-312-prior-posterior` 23cc4399 (57,737 checks, 0 failures), in review.
* 2027-01-02 00:41 UTC: small follow-up to 451 ready to open: `301-processes-test` f9904161 (56,604 checks, 0 failures; the repaired file 51 times under load, none failed), key `small`.
* 2027-01-02 00:48 UTC: `plot_prior_posterior()` reviewed: right; shared values under each name, weighted Student priors; with the worker.
* 2027-01-02 00:57 UTC: `plot_prior_posterior()`: review taken, `tmp-312-prior-posterior` 86d871cf, last diff read by me; picture of Opakapaka (1,000 draws, 45 divergences in that short run) shown to the user.
* 2027-01-02 01:13 UTC: #390 ready to open: `390-selectivity-messages` 20e31f0e (56,569 checks, 0 failures), key `390`.
* 2027-01-02 01:31 UTC: `tmp-plots-next` 57dae767 (454 on dev + 442 + 452 + 453; 58,651 checks, 0 failures). The whole chain 442, 452, 453, 454 is prepared and tested together.
* 2027-01-02 01:40 UTC: `benchmark-heap-step` bb31cce5 with the second step, read by me: right (the step's time limit 30 -> 60 minutes agreed). To the user: false alarms 11% -> <0.1%, +35 MiB 78 -> 93%, +25 59 -> 57%, +15 36 -> 7%.
* 2027-01-02 01:50 UTC: gradient that decides and data weights with random effects: final `tmp-312-gradient-weights` 25e26dbf (56,565 checks, 0 failures), in review. MSY's suite running.
* 2027-01-02 01:56 UTC: gradient and data weights reviewed: right, nothing to fix; diff read by me; ready to open (`312-gradient-weights` 25e26dbf, key `weights`).
* 2027-01-02 02:01 UTC: `tmp-likelihood-per-fleet` 4ab1481d (on 57dae767, so on the whole chain; 58,905 checks, 0 failures). Becomes `likelihood-per-fleet` and opens when 454 is merged; then set the sha of key `fleet`.
* 2027-01-02 02:23 UTC: `opal_msy()` final: `tmp-312-msy` 131116ed (57,848 checks, 0 failures), thorough review running; Gemini after it.
* 2027-01-02 02:28 UTC: #398 ready: `tmp-311-fit-report` 30ad1c9d (58,121 checks, 0 failures; size of the stock in its own commit a48045ae); reviewer's look at the fixes asked.
* 2027-01-02 02:30 UTC: #312's inventory of reads of 0.2.0's data done; the rest goes to #309 (OPEN-ITEMS). On dev the message on an estimated sigma_r never comes for new objects; 452 repairs it.
* 2027-01-02 02:34 UTC: MSY reviewed: numbers right; two messages to add (incomplete last year, weights by hand); with the worker; Gemini after that.
* 2027-01-02 02:38 UTC: #398: fixes confirmed by the reviewer; two more (estimate on its bound in an unchecked fit; say when a bound takes away all standard errors), with the worker. Chunks of opakapaka.qmd and bet.qmd run.
* 2027-01-02 02:41 UTC: MSY: review taken, `tmp-312-msy` 9df11db6 frozen for Gemini; prompt written.
* 2027-01-02 02:43 UTC: MSY second look: right; the message on incomplete catch only from 2% of a year's harvest rate, on `tmp-312-msy-fixes` with Gemini's points. #312's reviewer is through.
* 2027-01-02 02:46 UTC: MSY head a077c4fd (warning from 2%); Gemini reviews its ancestor 9df11db6.
* 2027-01-02 02:54 UTC: residuals with checkpoints `tmp-312-checkpoints` 30bdc717: whole suite 55,666 checks, 0 failures. #312's worker waits for Gemini (residuals, MSY).
* 2027-01-02 03:24 UTC: #398 final: `tmp-311-fit-report` b129c427 (58,137 checks, 0 failures). Waits for the user's answer on the size of the stock, and for #311 parts 1, 2 and the trend.
* 2027-01-02: **DECISIONS (user):** (1) the one-page report of a fit does not show the size of the stock; (2) the peak-memory check in two steps is adopted (`benchmark-heap-step`); (3) MSY: selectivity within a period is averaged with harvest rates as weights, not catches.
* 2027-01-02 03:48 UTC: #398 without the size of the stock: `tmp-311-fit-report` fd226b73; whole suite with the next merge of dev.
* 2027-01-02 04:00 UTC: **442 merged** (dev a6ab1d57, fork's dev the same; #360, #435 closed). 452 (545ddb75), 453 (27a317dc), 454 (52015e51) pushed on top of each other with dev, trees as tested; CI runs at once for all. Opened: 455 (small), 456 (#390), 457 (gradient, weights), 458 (memory check).
* Gemini on #311 part 1: 3 blocking, 7 should-fix, 4 nits, 3 questions; triage in `prs/311-tables-plots/triage-gemini.md`; one not followed (lambda by record).
* 2027-01-02 04:05 UTC: Gemini on #312 residuals: 3 blocking (two known and fixed), 8 should-fix, 4 nits, 3 questions; triage in `prs/312-osa/triage-gemini.md`; with the worker.
* 2027-01-02: the user asks to note the update of all case studies, on a pre-release or 0.3.0 (OPEN-ITEMS, last entry; plan proposed).
* 2027-01-02 04:08 UTC: plan of #433 read (`prs/433-opakapaka-example/plan.md`): growth right moves B0 4,499 -> 4,490; bias ramp one year off too; index error from a script proposed; three questions to the user; steps 1 and 2 may start.
* 2027-01-02: **DECISION (user): case studies in three steps**, South Atlantic albacore (ICCAT) as the trial on 0.2.9003, the other seven on 0.2.9005, a rerun on 0.3.0 (OPEN-ITEMS).
* 2027-01-02 04:20 UTC: the user wants the ICCAT case studies in `main`: opal-sandbox pull 43 opened (26f8d2d1; one conflict in .gitignore, both sides kept; 208 checks of the four test files, 0 failures).
* 2027-01-02: **DECISIONS (user):** the Opakapaka example keeps today's data, with index error drawn by a script (#433); the orchestrator merges opal-sandbox pull 43 itself once green.
* 2027-01-02: **DECISION (user): index error of the Opakapaka example SD 0.2 (long index) and 0.15 (survey)** (#433).
* 2027-01-02 04:16 UTC: user: the SS3 runs in opal exclude platoons; checked in the history (3aeb0e19): right. So the 15% between opal's new rule and SS3's estimation model for Opakapaka is not explained by platoons; study asked of #433's worker.
* 2027-01-02 04:17 UTC: pull 43: tests passed (1,000), the coverage step failed because it sources the new benchmark scripts; left out there like shared/setup (75e9f52a); merge when green.
* 2027-01-02 04:35 UTC: user's idea for the 15%: timing of catch and biology, or the F method (not in opal yet: stages 6 and 10). Tried: catch mid-year moves Opakapaka's B0 by +7% after a refit and widens the gap to SS3; biology and indices mid-year not tried. `prs/433-opakapaka-example/timing/`; to #433's worker.
* 2027-01-02 04:28 UTC: opal-sandbox pull 43 merged by me, as asked: the ICCAT case studies are in `main`.
* 2027-01-02 04:45 UTC: the user gave the SS3 runs of the Opakapaka example (26 May 2026): equal to `opaka_truth` (difference 0), no platoons, continuous F, commercial index in month 7, index SE 0.0001 in the estimation model. Files and facts: `prs/433-opakapaka-example/ss3/`; with #433's worker.
* 2027-01-02 04:55 UTC: Gemini on #311 part 2 and the trend: A 2 blocking, 4 should-fix; B 3 blocking, 1 should-fix; nits, 3 questions; all followed but one half (axis from 0). Triage in `prs/recruitment-trend/triage-gemini.md`; with the worker. Gemini on MSY still to come.
* 2027-01-02: **DECISION (user): fleets without any catch stay out of `get_f()`**, documented in the help.
* 2027-01-02 04:54 UTC: #311 part 1 with Gemini's points: `tmp-311-data-fit-fixes` 0ade7a89 on dev a6ab1d57 (57,899 checks, one failure fixed; reviewer's short look running). Part 2 e3fb7d55 and trend 483d6125 have theirs too; suite running.
* 2027-01-02 05:10 UTC: Gemini on MSY: 3 blocking, 6 should-fix, 3 nits, 2 questions; all followed; triage in `prs/312-msy/triage-gemini.md`; with the worker. All four Gemini reviews of #311 and #312 are in.
* 2027-01-02 05:15 UTC: MSY with Gemini's points: `tmp-312-msy` 63fe41ad (numbers of Opakapaka and IO yellowfin unchanged), reviewer's look. Residuals with Gemini's points: `tmp-312-checkpoints` 4efa31cc, suite running; the sparse metric is not faster (the matrix is nearly full), the precision now goes in as a dense one.
* 2027-01-02 05:20 UTC: residuals on the chain: `tmp-312-checkpoints` 4e4ec2a5 (454's head merged in, SF2 with #361's rule); whole suite and reviewer's look running.
* 2027-01-02 05:25 UTC: #433 steps 1 and 2 done: `433-opakapaka-example` 4e45c470 (57,460 checks, 0 failures; no existing number or tolerance changed). Steps 3, 4 and the study of the gap to SS3 go on.
* 2027-01-02 05:40 UTC: residuals 4e4ec2a5 and MSY 63fe41ad: reviewer has nothing to fix. Residuals wait for their whole suite.
* 2027-01-02 05:46 UTC: CI: no failure on 452 to 458; 452 to 454 wait for runners. Copilot on 455: the handshake in the repaired test may never happen (muffled message); asked the MCMC worker. 456 to 458: no comments.
* 2027-01-02 05:53 UTC: **#311 part 1 ready**: `311-data-fit` 4524c3ea (on 454's head; 59,172 checks; last diff read by me), key `fit`; opens when 454 is merged, closes #389. Part 2 d94bfaf0, trend 94828ae4, #398 55858506: suites running.
* 2027-01-02 05:54 UTC: Copilot on 455 was right (the test waited two minutes); fixed in 7948b35f, pushed to 455 (19 s instead of 139 s), answer prepared; CI of 455 starts again.
* 2027-01-02 06:00 UTC: **residuals ready**: `tmp-312-checkpoints` 4e4ec2a5 (58,908 checks, 0 failures, on 454's head); takes #311 part 1 in, then opens behind it.
* 2027-01-02 06:02 UTC: residuals with #311 part 1: `tmp-312-checkpoints` 981e3201, whole suite running; becomes `312-osa`.
* 2027-01-02 06:30 UTC: **#433 ready for review**: `433-opakapaka-example` 508fadec (57,463 checks, 0 failures; B0 4,548, 2023/B0 0.714, residual SD 0.22 and 0.11). **The gap to SS3 is explained** (study/gap): calculation right, the rest estimation; #417's rule fits better by 86 to 110 units and lands at 1.01 of the truth.
* 2027-01-02 06:38 UTC: #433 reviewed: nothing blocking, two sentences in articles and nits; study sound (the better fit of #417 is on data that SS3 made with that rule).
* 2027-01-02 06:42 UTC: **residuals final**: `312-osa` f07dfe6e (chain + #311 part 1; whole suite, one test's example changed), key `osa`; opens with `fit` when 454 is merged.
* 2027-01-02 06:50 UTC: #433 after the review: 59134179; takes dev in after 454.
* 2027-01-02 07:02 UTC: **453 fails on oldrel** (test-newton-last-steps-v7.R:42: 1 step where the test expects 0; gradient 3.9e-07 before); a test that hopes for a state, with the usability worker. 454, #311 part 1 and the residuals stand on it and get the fix merged in.
* 2027-01-02 07:12 UTC: #311 part 2 `tmp-311-stock-tables` 4940bccb, trend `tmp-311-recruitment-trend` 094bc2ba, #398 `tmp-311-fit-report` 14fd1406 built and tested (59,834 checks on the last); reviewer's look at Gemini's fixes running. They take the residuals and the new heads of the chain in before they open.
* 2027-01-02 07:17 UTC: 453's test fixed (2e7a778b: the state is made, not hoped for; read by me) and merged up: 454 553fce1a, `311-data-fit` ff6ea38e, `312-osa` 32078bb4 (one test file differs from the tested heads). CI of 453 and 454 starts anew.
* 2027-01-02 07:20 UTC: reviewer: #311 part 2, trend and #398 right, nothing to fix. They wait for the residuals' head to be merged in and one whole suite.
* 2027-01-02 07:23 UTC: #433 on the chain: `tmp-433-on-chain` 622a6870 (59,518 checks; one line of a test of #311 repaired); opens when the residuals are in dev.
* 2027-01-02: the user asks about documenting the gap to SS3: no published article has it; a short one proposed, asked.
* 2027-01-02: **DECISION (user): a short website article "opal benchmarked against SS3: v0.2.9003"**, naming the planned work for the rest of the gap, then a Fable review. Brief written; #433's worker writes it.
* 2027-01-02 07:33 UTC: **456, 457, 458 all green**, Copilot no open issues; 452 green but coverage running; 453 to 455 running. Trial of all open ones together asked (`tmp-all-open`). Merge order planned: 452, 453, 454, 455, 457, 458, then 456 with dev in.
* 2027-01-02 07:40 UTC: user goes to bed at 22:00 and is up at 05:30 Hawaii (15:30 UTC). Offered: open fit (ff6ea38e) and osa (32078bb4) tonight, so that their CI runs overnight.
* 2027-01-02 07:40 UTC: opened by the user: 459 (#311 part 1, ff6ea38e), 460 (residuals, 32078bb4). Merge only after 452 to 454. User back at 15:30 UTC.
* 2027-01-02 08:00 UTC: **452 merged by the user** (dev 866a08ae, fork's dev the same; #361, #373 closed). #444 can go on. User asleep until 15:30 UTC.
* 2027-01-02 08:10 UTC: SS3 article `tmp-ss3-benchmark-article` 8fc0dd78 written and read by me; Fable's review asked. New question for the user: opal multiplies mean maturity by mean weight at age, SS3 averages the product over lengths (numbers asked of the worker).
* 2027-01-02 08:20 UTC: Fable's review of the SS3 article: all numbers recompute; split of the 14% depends on the order, bias adjustment of the fit, code that runs alone; all taken, with the worker.
* 2027-01-02: **DECISION (user): an opal model on SS3's full 100 years** for the article, to test the years of data as the reason for the last 4 points.
* 2027-01-02: **DECISION (user): the article's runs also with SS3's index SE of 0.0001**, not only 0.005.
* 2027-01-02 08:35 UTC: numbers on mature weight at length: refitted B0 +0.6% (Opakapaka), +7.8% (bigeye), depletion unchanged; question for the user in the morning, recommended yes under the default preset.
* 2027-01-02 08:45 UTC: **all open ones together: 59,655 checks, 0 failures** (`tmp-all-open` 624fa32a; no repairs). 456 has 454's head merged in now (cfd69cef, resolution from the trial), so all can be merged in one row: 453, 454, 455, 457, 458, 456.
* 2027-01-02 09:00 UTC: **the gap to SS3 is closed**: with SS3's timing and index SE opal is at 1.009 of SS3 (1.006 on its 100 years); article e491d66c, read by me; no version stop, a note instead; Fable's second look running.
* 2027-01-02 09:10 UTC: Fable's second look: the 31% (today's timing with SE 0.0001) is not a steady number (1.12 to 1.13 down to SE 0.002; 0.92 on 100 years; default start fails the check). To correct to the user in the morning. All points with the worker.
* 2027-01-02 09:25 UTC: SS3 article final for the user: `tmp-ss3-benchmark-article` 6bad581c; HTML in `prs/ss3-benchmark-article/`, to show in the morning.
* 2027-01-02 09:40 UTC: likelihood per fleet on top of all open ones: `tmp-likelihood-per-fleet` 251fac72, 59,841 checks, 0 failures, R CMD check clean. To open when 459 and 460 are in dev too; then move `likelihood-per-fleet` there and set the sha of key `fleet`.
* 2027-01-02 10:00 UTC: Copilot on 459 (3) and 460 (2): answers in `prs/copilot-answers/`. One real, rare bug, from 452: `simulate()` fails where `sigma_r` itself is a random effect (reproduced); fix and a more careful text for theta at its bound go with likelihood per fleet.
* 2027-01-02 09:50 UTC: likelihood per fleet 3fbe208f, with the fix of `simulate()` and the careful text on theta; diff read by me; 59,851 checks, one failure of a test of #312 that measures real time (test-osa-v7.R:547, passes alone): asked of the #312 worker for its next branch. If it fails in CI of 460: rerun, known.
* 2027-01-02 10:00 UTC: #311 part 2, trend and #398: the reviewer had finished at 07:15 UTC (nothing left to fix), but the worker was still waiting for that; started again by me: push, suite, check; then the #312 worker goes on with prior/posterior and MSY.
* 2027-01-02 10:40 UTC: **#444 ready on the chain**: `tmp-444-on-chain` baf9b88e on 312-osa; 59,837 checks, 0 failures; extended 5,390; conflict-free with all open ones and with #398 (818bf5d9). Last change after the review (a4efceec, one start for a shared q) read by me: starts only. #311 part 2 is 33efb72b, #398 818bf5d9; prior/posterior 4c05130b, MSY 50275c4b, suites running.
* 2027-01-02 10:50 UTC: **#311 part 2, trend and #398 final**: 60,084 checks on 818bf5d9, no failure (one file needs an installed opal and passes against one); branches `311-stock-tables`, `311-recruitment-trend`, `398-fit-report` pushed, drafts in place, keys `stock`, `trend`, `report`. To open once 459 and 460 are merged. Conflicts to solve later: MSY with #398 (test of the gate), #444 with likelihood per fleet (objective, ENGINE-SPEC).
* 2027-01-02 11:40 UTC: **453 to 460 and dev 866a08ae all green**, all mergeable (monitor's reading, full heads). Merged in the order 453, 454, 455, 457, 458, 456, 459, 460 the tree is exactly that of the tested trial 624fa32a. Ready for the morning command.
* 2027-01-02 11:50 UTC: prior/posterior 8226eb37 and MSY 9be779aa on #398's head (one line of pull requests now), suite running. Article worker asked to finalise the two articles on 9be779aa + 622a6870 (`tmp-new-engine-article-final`); then Fable's review.
* 2027-01-02 12:15 UTC: both articles final on all parts (`tmp-new-engine-article-final` cc5ae37b), Fable's review asked. **Silent fault found**: `opal_attach_mcmc()` with a list of draws takes the bias adjustment of the penalised fit, not MCMC's full one; with the MCMC worker (`tmp-mcmc-attach-adjustment`). The SS3 article must merge before or with them (links).
* 2027-01-02 12:25 UTC: Fable's review of the final articles in (every number recomputes; statistics of four "Look for"s to sharpen): all taken but the cut of the profile by fleet, which stays. MSY with a sentence on steepness.
* 2027-01-02 12:30 UTC: articles 832be56e with Fable's points (own yardsticks calculated on the page); HTML in `prs/new-engine-article/`; to show to the user.
* 2027-01-02 12:50 UTC: **prior/posterior and MSY final** (60,391 checks on 9be779aa); branches `312-prior-posterior`, `312-msy`, `likelihood-per-fleet` (3fbe208f) pushed; keys `prior`, `msy`, `fleet`. To open after 453 to 460, in this order: stock, trend, report, prior, msy, fleet; no conflicts among them.
