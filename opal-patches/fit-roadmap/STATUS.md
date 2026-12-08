# Fit roadmap status

Plan: `README.md` in this folder. Kept by the orchestrator session
(`session_01DnfY2FyQLnuBz1eTSPadfB`, sandbox branch
`claude/lucid-ramanujan-59i15u`); pushed after every change.

Last updated: 2026-12-05.

Upstream CI is read by the CI-reader session (`session_01DnfY2H42fdUJTqAxD3MryW`).

## Branch sync

| Ref | Commit | Checked |
| --- | --- | --- |
| upstream `dev` | `46c6456` (merge of PR #216, #199) | 2026-12-08 |
| fork `dev` | `46c6456` (synced, fast-forward) | 2026-12-08 |

## Issues

States: not started, in progress, branch ready, PR open, merged into `dev`
(flagged until closed), closed.

Issue states could not be read at kickoff: this session's `gh api` is
refused on upstream (not an attached repository) and the public API and web
pages answer 403 through the session proxy. Upstream git refs show no pull
request after #189 and no branch for any of these issues, so none has a PR.
Issue text is read from the drafts in `opal-patches/<topic>/issue-draft-*.md`.

| Issue | Track | Title | Depends on | State | Fork branch @ head | Base | Upstream PR | CI / smoke A/B | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| #195 | A | `opal_fit(verbose = )` | — | closed (merged in PR #196, `b0941d5`) | `195-fit-verbose` @ `a4c4ebf` | `f5698b4` | #196 | local: full tests 4061 pass, check 2 NOTEs (as dev), Opakapaka opt/counts identical at verbose 0/1/2; upstream CI: all pass after re-run (release attempt 1 failed in test-newton-polish.R on an Intel Xeon 6973P-C runner, see log; attempt 2 passed); timing-ab PASS (artifact 15907225355) | first in merge order; ready to merge |
| #193 | A | `opal_fit(start = )`, `opal_jitter()` | — (merge order: after #195) | closed (merged in PR #202, `f47eb4b`) | `193-fit-start-jitter` @ `86f3caf` | `ef54f72` | #202 | CI on final head `86f3caf`: all pass (release FAIL 0, PASS 4260); timing-ab PASS vs `ef54f72`
| #194 | A | `opal_multistart()` | #193, #195 | closed (merged in PR #203, `3ce4743`); parent #190 closed | `194-multistart` @ `9a27849` | `cb21045` | #203 | CI on `9a27849`: all pass (release FAIL 0, PASS 4388); timing-ab PASS vs `cb21045`
| #181 | D | `opal_attach_fit(diagnostics = )` | — | closed (merged in PR #197, `7e6b5cf`) | `181-attach-diagnostics` @ `323b565` | `f47eb4b` | #197 | CI on `323b565`: all pass (release FAIL 0, PASS 4278); timing-ab PASS vs `f47eb4b` | can merge any time |
| #183 | D | gradient vector, KKT-masked gradient | #181 | closed (merged in PR #204, `ca00631`) | `183-gradient-kkt` @ `c28038c` | `7e6b5cf` | #204 | CI on `c28038c`: all pass (release FAIL 0, PASS 4308); timing-ab PASS vs `7e6b5cf`
| #182 | D | elapsed time | #181, #195 | closed (merged in PR #205, `cb21045`); parent #180 closed | `182-elapsed-time` @ `8ec4686` | `ca00631` | #205 | CI on `8ec4686`: all pass (release FAIL 0, PASS 4321); timing-ab PASS vs `ca00631`
| #185 | P | store and validate `phases` | — | closed (merged in PR #198, `ef54f72`) | `185-phases-store` @ `8dc6f07` | `b0941d5` | #198 | CI on `8dc6f07`: all pass (release FAIL 0, PASS 4116); timing-ab PASS vs `b0941d5` | can merge any time; design defaults accepted |
| #186 | P | fixed-effect phasing | #182, #183, #185 | closed (merged in PR #206, `a01ff39`) | `186-phases-fixed` @ `2647a77` | `3ce4743` | #206 | CI on `2647a77`: all pass (release FAIL 0, PASS 4661); timing-ab PASS vs `3ce4743`
| #187 | P | random effects in the last phase | #186 | merged into `dev` (`daa1723`) | `187-phases-random` @ `f206f36` | `a01ff39` | #208 | CI on `f206f36`: all pass (release FAIL 0, PASS 4717); timing-ab PASS vs `a01ff39`
| #188 | P | `opal_phases()`, vignette | #186 (#187) | closed (merged in PR #211, `2a41847`); parent #184 closed | `188-phases-helper` @ `9ec7552` | `c10b81e` | #211 | CI on `9ec7552`: all pass (release FAIL 0, PASS 4775); timing-ab PASS vs `c10b81e` | example model Opakapaka (user); closes parent #184 |
| #191 | Y | IO YFT multi-start generator | #194 | merged into `dev` (`c10b81e`) | `191-io-yft-multistart` @ `bf48be9` | `daa1723` | #210 | CI on `bf48be9`: all pass (release FAIL 0, PASS 4754); timing-ab PASS vs `daa1723`
| #192 | Y | IO YFT minima article | #191 | closed (merged in PR #212, `92f7ce1`); parent #171 closed | `192-io-yft-minima-article` @ `e652704` | `2a41847` | #212 | CI on `e652704`: all pass (release FAIL 0, PASS 4811); timing-ab PASS vs `2a41847` | closes parent #171; 3 open questions (conservative choices) in notes |
| #213 | P | `opal_compare()`, `opal_phase_records()` (outside the roadmap; user's request) | — | closed (merged in PR #214, `b395f4c`) | `213-opal-compare` @ `054bb64` | `92f7ce1` | #214 | CI on `054bb64`: all pass (release FAIL 0, PASS 4917); timing-ab PASS vs `92f7ce1` | | replaces the #188 article's local helper and tables |
| #200 | D | `chol()` → `eigen()` fallback (OpenBLAS 0.3.20) | — | closed (merged in PR #201, `e32a180`) | `200-chol-eigen-fallback` @ `4958d52` | `b0941d5` | #201 | CI on `4958d52`: all pass (release FAIL 0, PASS 4079); timing-ab PASS vs `b0941d5`

Parents (no PR of their own): #190 (with #194), #180 (with #182),
#184 (with #188), #171 (with #192).

## Tracks

| Track | Session | Sandbox branch | Started | Current |
| --- | --- | --- | --- | --- |
| A | `session_01DnfY2GwCfJfEvxbGPotqZV` | `claude/fit-track-a` | 2026-12-04 | done (#195, #193, #194); session archived 2026-12-07 |
| D | `session_01DnfY2KaQqDeR9EsZZgFC6D` | `claude/fit-track-d` | 2026-12-04 | done (#181, #183, #182, #200); session archived 2026-12-07 |
| P | `session_01DnfY2Fg3Z2qPj3xqMaxDfn` | `claude/fit-track-p` | 2026-12-04 | done (#185-#188, #213); session archived 2026-12-08 |
| Y | `session_01DnfY2FD3Ln4EcvysxqHucF` | `claude/fit-track-y` | 2026-12-05 | #191; done (#191, #192); session archived 2026-12-08 |
| CI reader | `session_01DnfY2H42fdUJTqAxD3MryW` | — (read only, upstream as source) | 2026-12-05 | reads upstream PR checks, runs, logs and issue states for the orchestrator |

## After the roadmap

To do once #188, #191 and #192 have merged (user's request, 2026-12-05):

- [ ] **Evaluate merging `dev` into `main`.** `main` is opal's default branch and still at
      `DESCRIPTION` version 0.1.1; `dev` is at 0.1.5, with NEWS sections for 0.1.2-0.1.5 that
      `main` has never had. Merging also activates scheduled workflows that only run from
      `main` (e.g. #207's weekly report) and closes nothing by itself: roadmap issues are
      already closed by hand.
- [ ] **Decide on a version bump.** The roadmap adds exported functions and arguments
      (`opal_fit(verbose =, start =)`, `opal_jitter()`, `opal_multistart()`,
      `opal_attach_fit(diagnostics =)`, `opal_obj(phases =)`, `opal_phases()`) and changes
      stored IO yellowfin files: check which NEWS heading they sit under on `dev` and whether
      that version (or a new one) should be what `main` gets.
- [ ] Delete the merged PR branches on the fork (as N-DucharmeBarth); merge the orchestrator's
      sandbox branch into the sandbox's `main`.
- [ ] Decide #199 (Opakapaka's lower minimum) and close #209 (weekly report request, done in #207).

## Log

* 2026-12-04: kickoff. Fork `dev` = upstream `dev` = `f5698b4`. Tracks A,
  D, P started.
* 2026-12-05 00:33: track D reports #181 (`bfa162d`) and #183 (`2d8194f`, on #181) ready; worked from the issue drafts (upstream `gh api` refused there too). Heads and ancestry checked. #181 handed to the user to open.
* 2026-12-05 00:37: track A reports #195 ready (`a4c4ebf`, on `f5698b4`); checked. Finding: the Opakapaka quickstart has a second, lower minimum (1831.669 vs the stored fit's 1832.412; harness jitter starts 1 and 2), both passing `opal_check()`. Question to the user: an issue of its own?
* 2026-12-05 00:42: track P reports #185 ready (`0b16adc`, on `f5698b4`); checked. #186 design sketched in its notes; waits for #182, #183, #185.
* 2026-12-05 00:46: track A reports #193 ready (`fd60cdd`, on `f5698b4`) and a backup of #194 (`59502d4`, on #195 + #193); checked.
* 2026-12-05: user opened #196 (#195, `a4c4ebf`), #197 (#181, `bfa162d`), #198 (#185, `0b16adc`). User accepted the tracks' defaults: #183 keeps raw `max_gradient`, `kkt_masked` expanded names vs `gradient` named like `opt$par`, absolute 1e-8 bound tolerance; #185 explicit form omitted = estimated, no warning from `opal_fit()` before #186. Opakapaka second minimum: track A drafts an issue for the user to post. #188 example model: deferred.
* 2026-12-05: upstream cannot be attached to the orchestrator (same repository name `opal` as the fork). Started a read-only CI-reader session with upstream as its source.
* 2026-12-05: track A pushed the second-minimum issue draft (`opal-patches/opakapaka-second-minimum/issue-draft-opakapaka-second-minimum.md`, `90f8590`); given to the user to post.
* 2026-12-05 01:24: first CI read. #197 all green; #198 green (memory job running); #196 fails R-CMD-check release only, 8 failures in test-newton-polish.R (not in its diff; #197/#198 pass the same job on the same base). Track A investigating; CI reader fetching versions and logs. Issues #171, #180-#188, #190-#195 open.
* 2026-12-05 01:26: #196 release failure looks environmental: same head passes the renv job; R, TMB, RTMB, Matrix, RcppEigen identical and from the same renv cache in all jobs; same runner image. Only the Azure region differs (failing job alone in centralus; others eastus2/westus/westus2). Track A: the failing tests :67 and :129 do not reach #196's diff; the bundled-fit Hessian is well conditioned locally. Waiting for the user's re-run of run 47459333156.
* 2026-12-05 01:27: track A: at the bundled fit locally the Hessian's smallest eigenvalue is 3.2 (cond 1.1e4), nothing near a threshold; so the failing runner computes materially different fn/gr/he, i.e. a CPU-dependent result (suspects: #172 atomic matmul, Eigen/OpenBLAS SIMD kernels). Track A runs a diagnostic matrix on fork branch `tmp-cpu-diag` (temporary workflow, ~10 ubuntu-22.04 jobs: CPU flags, BLAS, fn/gr/he at the bundled fit).
* 2026-12-05 01:28: `tmp-cpu-diag` @ `e5910e6` pushed to the fork (temporary workflow); run 47461496232: a cache-warming job, then 10 diag jobs. Local reference: fn 1832.4121283811, max gr 1.2e-11, min eigenvalue 3.199 (Intel Xeon, AVX-512, OpenBLAS 0.3.34). User re-run of upstream run 47459333156 refused (Codespace token); user to log in to `gh` or use the web UI.
* 2026-12-05 01:37: diag run 1 (47461496232, 10 jobs): fn/gr/he at the bundled fit identical on every CPU (min eigenvalue 3.199). The nlminb path from `obj$par` depends on the CPU: AMD EPYC 7763/9V74 end at max gr 0.0017, Xeon 8573C 0.0051, Xeon 8370C 0.0105 (= the CI failure). On the 8370C, in a fresh process, the polish still reaches target and the checks pass, so the CI failure needs more (suspect: state left by earlier tests in the same R process, e.g. test-atomic-matmul.R). Run 2 (47462420581, `tmp-cpu-diag` @ `aa46acd`) runs test-newton-polish.R alone and the full suite per job.
* 2026-12-05 01:38: #196 release re-run (attempt 2, northcentralus) passed: FAIL 0, PASS 4041. #196, #197, #198 all green and clean; ready to merge. The runner-dependent newton-polish failure is pre-existing on `dev` and is being diagnosed separately (`tmp-cpu-diag` run 2).
* 2026-12-05 01:47: cause found (diag run 2, 47462420581): on an Intel Xeon 6973P-C (Granite Rapids) runner, Ubuntu 22.04's system OpenBLAS 0.3.20 falls back to Cooperlake kernels and `chol()` reports not positive definite for a Hessian whose eigenvalues are all positive (min 3.199). This reproduces all 8 failures in test-newton-polish.R, alone or in the suite. Other CPUs pass. Pre-existing on `dev`; any job landing on that CPU fails. Track A drafts an issue (`opal-patches/openblas-cooperlake-chol/`) with options: CI BLAS/`OPENBLAS_CORETYPE`, an `eigen()` fallback in the PD checks, or leave it.
* 2026-12-05 02:02: diag run 3 (47463611826, 30 jobs): `chol()` fails whenever OpenBLAS 0.3.20 runs its Cooperlake kernels (forced on AMD EPYC 9V74/9V45), succeeds with any other kernel; Haswell and SkylakeX correct everywhere. Issue draft `opal-patches/openblas-cooperlake-chol/issue-draft-openblas-cooperlake-chol.md` (`bec22e9`) given to the user. `tmp-cpu-diag` (@ `f1860c1`, inert) could not be deleted from the session (proxy refuses ref deletion); user to delete it.
* 2026-12-05: user decision on the OpenBLAS issue: `eigen()` fallback when `chol()` fails, in `opal_check()` and `.opal_newton_polish()` (step from the eigendecomposition); own PR by track D now, from upstream `dev`, branch named after the new issue's number; #183 rebases over it. CI `OPENBLAS_CORETYPE` optional. Issue draft updated with the decision.
* 2026-12-05: user merged PR #196 (#195) into `dev` (`b0941d5`); fork `dev` synced. #197 and #198 conflict with `dev`: tracks D and P rebasing. Track A rebasing #193. User posted the OpenBLAS issue (#200) and the second-minimum issue (#199); both confirmed open. User's delete of `tmp-cpu-diag` returned 404 (branch still on the fork at `f1860c1`).
* 2026-12-05 03:25: CI reader: #199 and #200 open; #195 still open (awaiting the user's close); #197, #198 `dirty` (conflicts). `dev` push runs on `b0941d5` in progress. Track D: #200 fallback done locally (`.opal_hessian_pd()`), pushing after the #181 rebase.
* 2026-12-05: #195 closed by the user.
* 2026-12-05 03:30: track D rebased #181 onto `b0941d5` (`f253066`): record passed through `opal_attach_fit(diagnostics =)` in `.opal_optimise_attach()`; full tests pass, Opakapaka record identical to `b0941d5`.
* 2026-12-05 03:34: track P rebased #185 onto `b0941d5` (`8dc6f07`; NEWS conflict only); full tests 4136 pass, Opakapaka identical. `dev` `b0941d5` push CI: R-CMD-check all pass (release in eastus).
* 2026-12-05 03:34: track D: #200 fallback ready (`200-chol-eigen-fallback` @ `4958d52`, on `b0941d5`); given to the user to open.
* 2026-12-05: user opened PR #201 (#200) with `--no-maintainer-edit` (the user's `gh` login, N-DucharmeBarth-NOAA, cannot grant maintainer edits on the fork). README and CLAUDE.md corrected.
* 2026-12-05 03:37: track D rebased #183 onto #181 `f253066` (`443995e`); full tests pass, Opakapaka identical. Waits for #197.
* 2026-12-05 03:39: track A rebased #193 onto `b0941d5` (`1351b12`; start via `.opal_optimise_start()`, verbose prints the start label); full tests 4161 pass, default path identical. Given to the user to open. #194 rebased locally on it.
* 2026-12-05 03:43: PR #197 (#181, `f253066`) green and clean.
* 2026-12-05 03:45: PR #198 (#185, `8dc6f07`) green and clean.
* 2026-12-05 03:50: PR #201 (#200, `4958d52`) green and clean. #197, #198, #201 all ready to merge.
* 2026-12-05: user merged PR #201 (#200) into `dev` (`e32a180`) and closed #200; fork `dev` synced. User opened PR #202 (#193, `1351b12`). Test merges onto `e32a180`: #198 and #202 clean; #197 conflicts in NEWS.md; #183 in NEWS.md and R; #202 and #197 conflict with each other in R/opal-lifecycle.R. Plan: merge #198, then #202 (once green), then track D rebases #181 and #183 once.
* 2026-12-05: user merged PR #198 (#185) into `dev` (`ef54f72`) and closed #185; fork `dev` synced. #202 now conflicts in NEWS.md: track A rebasing.
* 2026-12-05 04:19: track A rebased #193 onto `ef54f72` (`2c4147f`, NEWS only); full tests 4274 pass, default path identical.
* 2026-12-05 05:01: Copilot review on #202 (Box-Muller cached normal not restored by `.Random.seed`); user chose document + warn. Track A pushed `86f3caf` on `2c4147f` (warning, @details, tests of subsequent draws); full tests 4280 pass, default path identical. Reply drafted for the user (`prs/193-fit-start-jitter/reply-copilot-box-muller.md`).
* 2026-12-05: user merged PR #202 (#193, head `86f3caf` incl. the review fix) into `dev` (`f47eb4b`) before its last CI finished; fork `dev` synced. Track D rebases #181 then #183; track A prepares #194.
* 2026-12-05 05:14: #202's CI on `86f3caf` finished after the merge: all pass, timing-ab PASS. User's reply to Copilot posted.
* 2026-12-05: #193 closed by the user.
* 2026-12-05 05:15: track D rebased #181 onto `f47eb4b` (`323b565`): #193's start record goes through `opal_attach_fit(diagnostics =)`; full tests pass; Opakapaka identical incl. a supplied start.
* 2026-12-05 05:20: track D rebased #183 onto #181 `323b565` (`6bc16ed`), keeping #200's `.opal_hessian_pd()` in the polish; full tests pass, Opakapaka identical. Waits for #197.
* 2026-12-05 05:24: track A: #194 ready (`c520116`, on `f47eb4b`); given to the user to open.
* 2026-12-05 05:26: PR #197 (#181, `323b565`) green and clean.
* 2026-12-05: user opened PR #203 (#194, `c520116`), merged PR #197 (#181) into `dev` (`7e6b5cf`) and closed #181; fork `dev` synced. Track D rebases #183 and starts #182; track A rebases #203 (NEWS only).
* 2026-12-05 05:28: track D: #183 rebased onto `7e6b5cf` (`c28038c`, tree identical to the verified `6bc16ed`); given to the user to open.
* 2026-12-05 05:33: track D: #182 pushed (`4402574`, on `7e6b5cf`); to be opened after #183 merges. Question to the user: what `elapsed$total` covers.
* 2026-12-05: user decision on #182: keep `elapsed$total` as written and add `elapsed$build`.
* 2026-12-05: user opened PR #204 (#183, `c28038c`).
* 2026-12-05 05:40: track A rebased #203 onto `7e6b5cf` (`6792746`, NEWS only; full tests 4354 pass, Opakapaka multistart unchanged). Track D added `elapsed$build` to #182 (`dbf54a2`).
* 2026-12-05 05:42: PR #204 (#183, `c28038c`) green and clean.
* 2026-12-05 05:52: PR #203 (#194, `6792746`) green and clean; `dev` `7e6b5cf` checks pass.
* 2026-12-05: user merged PR #204 (#183) into `dev` (`ca00631`) and closed #183; fork `dev` synced. User requested a Copilot review on #203. Track A rebases #203 (NEWS); track D rebases #182.
* 2026-12-05 06:02: track D: #182 rebased onto `ca00631` (`8ec4686`, two commits); full tests pass; given to the user to open.
* 2026-12-05 06:04: track A rebased #203 onto `ca00631` (`14c9025`, NEWS only); full tests 4384 pass (R CMD check not re-run; CI covers it).
* 2026-12-05 06:05: Copilot review on #203 (on `6792746`): summarise() names can overwrite bookkeeping columns (high); empty minima drops summary columns (medium). User: fix both. Track A adding a commit; replies drafted in `prs/194-multistart/`.
* 2026-12-05: user opened PR #205 (#182, `8ec4686`). User: start track Y once track D is done (#205 merged), and after #194 merges.
* 2026-12-05 06:18: PR #205 (#182, `8ec4686`) green and clean.
* 2026-12-05 06:18: track A pushed #203 review fixes (`a17dfbc` on `14c9025`): reserved summarise() names error early; empty minima keeps summary columns. Full tests 4395 pass, check clean.
* 2026-12-05: user posted the Copilot replies on #203, merged PR #205 (#182) into `dev` (`cb21045`) and closed #182 and #180; fork `dev` synced. Track D done. Track P starts #186. Track A rebases #203 (NEWS).
* 2026-12-05 06:26: track P: #186 phase loop working locally (two-phase Opakapaka reaches the one-phase optimum and passes the check). Design choices 1-7 sent early (n_passes/control per phase; per-phase fixed-effect tapes, last phase on the object's tape with one Newton polish at the end; held priors kept as constants; start = phase 1 start; `optimisation$phases` per phase, top-level record = last phase; verbose phase lines; random effects + >1 phase errors until #187). Put to the user.
* 2026-12-05 06:28: track A rebased #203 onto `cb21045` (`45ee5bc` + review fix `9a27849`, NEWS only); full tests 4408 pass.
* 2026-12-05: user decision on #186 records: every `optimisation$phases` entry gets `par` (full vector at the end of the phase's passes, named like `opt$par`) and `active` (logical, free elements); design choices 1-7 otherwise stand.
* 2026-12-05 06:41: track P: #186 ready (`8d21d72`, on `cb21045`); given to the user to open.
* 2026-12-05 06:43: PR #203 (#194, `9a27849`) green and clean, Copilot points addressed.
* 2026-12-05: user opened PR #206 (#186, `8d21d72`) and merged PR #203 (#194) into `dev` (`3ce4743`); fork `dev` synced. Track A done. Track Y started (`session_01DnfY2FD3Ln4EcvysxqHucF`) on #191. Track P rebases #206 (NEWS).
* 2026-12-05: #194 and #190 closed. Track A done; its "For track Y" notes are in `prs/194-multistart/notes.md`.
* 2026-12-05 06:54: track P rebased #206 onto `3ce4743` (`b5b00a9`, NEWS only); full tests 4504 pass, check clean; `opal_multistart()` with phases works unchanged.
* 2026-12-05 06:55: track Y: #191 design (every model incl. LEN through `opal_multistart()`; starts ss3/age/stored + 8 jitters, seed 191; n_passes 2, newton_steps 5; `io_yft_fit_polished()` replaced by `opal_fit(newton_steps =)`; new `inst/extdata/io_yft_multistart.rds`; checkpoint env vars). Hosted run 47491069844 started (3 stages, each job < 6 h). `data/io_yft_*.rda` untouched. Design put to the user.
* 2026-12-05: user asked #191 to compare (a) the full chain multi-started with (b) only AGE-SF multi-started (LEN, AGE fitted once from SS3 as today; AGE-SF-NP fitted once). (b) runs as a follow-up run on `tmp-191-io-yft-run` after run 47491069844; stored as `models$arm_b` in `io_yft_multistart.rds`, no second set of stored fits.
* 2026-12-05 07:09: PR #206 (#186, `b5b00a9`) green and clean; no reviews. Track Y: LEN single minimum (14406.584798, 9 starts), ~33 s per fit.
* 2026-12-05 07:21: Copilot review on #206 (`b5b00a9`): phase map reorders factor levels (high: wrong elements with reordered maps); per-phase KKT names renumbered (medium). User: fix both. Track P adding a commit; replies drafted in `prs/186-phases-fixed/`.
* 2026-12-05 08:27: track P pushed #206 review fixes (`2647a77` on `b5b00a9`): phase map keeps level order (Opakapaka's own `par_sel` map triggered the swap) plus a per-phase layout check; per-phase KKT names from the full layout. Full tests 4681 pass, check clean, default path identical.
* 2026-12-05 08:39: PR #206 (#186, `2647a77`) green and clean; Copilot replies posted.
* 2026-12-05 08:46: user merged PR #206 (#186) into `dev` (`a01ff39`); #186 closed; fork `dev` synced. Track P starts #187. User's own PR #207 (weekly dev report workflow, `.github/` only, base `dev`) reviewed by the orchestrator: `rev-list --before` picks PR-branch commits as diff base (needs `--first-parent`); artifact lost if posting fails; manual runs post by default; schedule needs `main`.
* 2026-12-05 08:52: track P: #187 working locally (Opakapaka with random `rdev_y`: phased fit reaches the one-phase optimum, 1878.66766611 vs ...612). Design: earlier phases hold random effects at current values on a fixed-effect tape (joint objective, not Laplace); last phase Laplace via the existing steps; records cover fixed effects; last-phase gradient fields from attach's final gradient. Question to the user: warn when a random effect's hyperparameter is free before the last phase, or document only.
* 2026-12-05 09:05: track P: #187 ready (`a0a1d37`, on `a01ff39`); given to the user to open.
* 2026-12-05 09:20: track Y: both #191 arms done (fork runs 47491069844, 47500842141). Generator from scratch on R 4.6.2 reproduces committed AGE-SF (15601.9871525636, diff -5.5e-12). LEN 1 minimum; AGE 2 minima (14625.29 selected; 14650.05 from jitter_7 only, B0 +12%); AGE-SF 1 minimum from all 11 starts; AGE-SF-NP 14912.41 (9 of 10 starts nlminb code 1). Arm b = arm a results at half the fit time (0.32 h vs 0.66 h). AGE-SF-NP final fit without Newton steps (near-singular Hessian). Questions to the user: Q1 add starts from every AGE minimum (to reach #170's second AGE-SF optimum); Q2 how to report AGE-SF-NP's code-1 fits.
* 2026-12-05: user decisions: #191 Q1 add AGE-SF/AGE-SF-NP starts from every AGE minimum (rerun stages 2-3); Q2 keep `opal_multistart()`'s code-0 rule and explain in #192; #188 uses Opakapaka and starts now.
* 2026-12-05: #188 design approved by the user: `opal_phases(x, ...)` returns the validated cumulative list for `opal_update()`; new article `vignettes/phased-estimation.qmd` (Opakapaka live, cumulative and explicit forms, random effects, #199's minima). Branch `188-phases-helper` cut from #187.
* 2026-12-05 09:31: track P: on Opakapaka, phasing does not rescue poor starts, it changes which of #199's minima is reached. User: find another model where phasing helps. Track P explores IO yellowfin (read only while #191 is open; any cache via a new data-raw script after #191 merges). Open check: #199 names `par_sel[1]`, track P finds `par_sel[2]`.
* 2026-12-05 09:35: user opened PR #208 (#187); track P pushed a doc-only correction (`14745d7`): an early-phase random-effect hyperparameter is informed by the bias correction and fixed-effect deviations, not pushed to its bound (Opakapaka: final fit identical either way).
* 2026-12-05 09:48: PR #208 green. Copilot review (3 medium): attach re-solves random effects; Laplace runtime checked before phase 1; tied random-effect starts not averaged. User: assess each with a reproducing test, fix the real ones.
* 2026-12-05 10:05: track P IO yellowfin search (4 starts): AGE better minimum 3/4 one-phase, 4/4 with selectivity in phase 2, 3/4 three-phase; AGE-SF-NP never converges cleanly (unidentified). User: both — Opakapaka mechanics live in the article now, plus a 12-jitter AGE experiment; an IO yellowfin section from a new cache (after #191) only if the result holds.
* 2026-12-05: PR #207 fix commit `12249cd` verified locally offline (no posting): acceptance checks 1-3 pass, 4-5 pass by YAML, its 5 unit tests pass; record in `opal-patches/weekly-dev-report/review-pr-207-verification.md`.
* 2026-12-05 21:06: track P on #208's Copilot points: (1) attach re-solve is shared one-phase behaviour (modes match to 1.7e-11; regression test added); (2) Laplace pre-check is opal_build()'s shared design; (3) tied random-effect starts real, fixed (`f206f36`). Replies drafted. PR #207: Copilot point (open PRs dropped in a quiet week) fixed by the orchestrator in `41aa97a` on fork branch `tmp-207-copilot-fix`; 6 unit tests pass, local checks pass; user to push it to `weekly-dev-report`.
* 2026-12-05 21:11: user pushed `41aa97a` to #207 (`weekly-dev-report`) and posted the Copilot replies on #207 and #208 (and the #199 correction, per the user's "everything"). Waiting: CI on #207 `41aa97a` and #208 `f206f36`; track Y #191 rerun; track P #188.
* 2026-12-05 21:17: track Y: #191 ready (`bd4eecd`, on `a01ff39`). AGE-SF from AGE's second minimum reaches #170's 15625.359148; AGE-SF-NP refit now from its lowest free fit regardless of nlminb code (rerun 47506004473); one article sentence updated. Given to the user to open.
* 2026-12-05 21:17: PR #208 (#187, `f206f36`) green and clean; replies to Copilot posted.
* 2026-12-05 21:23: track P: #188 pushed (`813ee6f`, on #187 `f206f36`): `opal_phases()` + Phased estimation article (Opakapaka live: one phase reaches the lower minimum from 2 of 8 benchmark starts, phased from 0 of 8). AGE experiment (13 starts): better minimum 11/13 one-phase vs 12/13 phased (+ a third minimum once), ~20% slower: no clear benefit. User: one sentence in the article.
* 2026-12-05 21:23: PR #207 (`41aa97a`) green and clean; reply to Copilot posted. #207 and #208 both ready to merge.
* 2026-12-05: user merged PR #207 (weekly report, `be6f975`) and PR #208 (#187, `daa1723`), opened PR #210 (#191); fork `dev` synced. Track P rebases #188; track Y rebases #210 (NEWS only).
* 2026-12-05 21:49: track Y rebased #210 onto `daa1723` (`bf48be9`, NEWS only, no regeneration); full tests 4774 pass, article renders.
* 2026-12-05 21:54: track P: #188 rebased onto `daa1723` (`3b3332c`, three commits); full tests 4758 pass, check clean, article re-rendered; given to the user to open.
* 2026-12-05 22:02: PR #210 (#191, `bf48be9`) green and clean; no reviews.
* 2026-12-05: user opened PR #211 (#188) and merged PR #210 (#191) into `dev` (`c10b81e`); fork `dev` synced. Track Y starts #192; track P rebases #211 (NEWS).
* 2026-12-06 02:38: track P rebased #211 onto `c10b81e` (`3f21bfa`, NEWS only); full tests 4795 pass, check clean, article re-rendered.
* 2026-12-06 02:44: track Y: #192 ready (`7d1b0c6`, on `c10b81e`): "Multiple minima" section in `io-yft-ss3-comparison.qmd` from #191's stored optima (no refits). Conflicts with #211 in NEWS.md only. Waiting for the user to open it.
* 2026-12-06 02:50: PR #211 (#188, `3f21bfa`) green and clean; Copilot review requested by the user, pending.
* 2026-12-06 02:58: Copilot on #211 (non-zero `rdev_y` start vs text) real; track P fixed it in `9ec7552` (vignette only). Reply drafted.
* 2026-12-06 03:13: PR #211 green on `9ec7552`.
* 2026-12-07: user proposes a proper `opal_compare()` (fits and/or diagnostics) to replace the #188 article's local helper. Issue drafted: `opal-patches/fit-compare/issue-draft-opal-compare.md`.
* 2026-12-07: user posted the #211 reply, merged PR #211 (#188) into `dev` (`2a41847`), closed #188, #184 and #209, opened PR #212 (#192) and issue #213 (`opal_compare()`); fork `dev` synced. Track Y rebases #212 (NEWS); track P starts #213.
* 2026-12-07: #213 design decisions (user): `what = "phases"` on its own; `fit` max_gradient falls back to the optimisation record without a check (multistart output unchanged via a flag); `largest_diff` in opt$par order plus a new exported utility converting opt$par-order names to array notation and back (added to #213's scope); evaluation sums, unphased phase records, print format and delta as track P proposed.
* 2026-12-07 04:15: `dev` `2a41847` all green (pkgdown builds the Phased estimation article). Track Y rebased #212 onto `2a41847` (`31b0be5`, NEWS only); full tests 4821 pass, article renders.
* 2026-12-07 04:35: track Y: better/worse wording on #212 (`7c31f3d`, text and labels only).
* 2026-12-07: tracks A and D archived (user). Token-efficient workflow written: `opal-patches/ORCHESTRATION.md` (linked from CLAUDE.md). Copilot on #212: `lp_init_rec_w` missing from new recruitment reports; with track Y.
* 2026-12-07 04:39: track P: #213 ready (`760e588`, 4 commits on `2a41847`): `opal_compare()`, `opal_phase_records()`, `opal_par_index()`, article updated incl. better/worse wording; full tests 4887 pass, multistart tables identical.
* 2026-12-07 04:44: Copilot on #212 (`lp_init_rec_w` missing from new reports) real; fixed in `e652704` (new reports only; differences between minima unchanged). Reply drafted.
* 2026-12-08: #212 green on `e652704`, ready to merge. #214 (#213) green on `760e588`; Copilot: layout check by names only, `max()` of an empty diff, print() duplicate arguments; with track P.
* 2026-12-08: user merged PR #212 (#192) into `dev` (`92f7ce1`), closed #192 and #171: **the fit roadmap (#181-#195) is complete**. Fork `dev` synced. Track Y archived. Open: #213 (PR #214, review fixes with track P), then the release decision.
* 2026-12-08: user decision on #199: keep the higher minimum (1832.412) as the bundled fit and golden reference; document the lower one in `opakapaka-fit-review.qmd` as an `opal_multistart()` example. Worker session `session_01DnfY2FUPpgM2gpG7DCzjdR` (Sonnet) on `199-opakapaka-second-minimum`.
* 2026-12-08 18:16: track P: #214's three Copilot points real, fixed in `054bb64` with the rebase onto `92f7ce1`; full tests 4937 pass. Replies drafted.
* 2026-12-08 18:29: PR #214 green on `054bb64`; user posted the three replies.
* 2026-12-08: user merged PR #214 (#213) into `dev` (`b395f4c`), closed #213; fork `dev` synced; track P archived (final cost ~$66). Open: #199 (worker session_01DnfY2FUPpgM2gpG7DCzjdR), then the release.
* 2026-12-08 18:56: #199 worker: branch `199-opakapaka-second-minimum` @ `0467afb` on `b395f4c` (article only; `opal_compare()` + `opal_par_index()` name `par_sel[1, 2]`). Given to the user to open.
* 2026-12-08: user opened PR #216 (#199), Copilot review clean, merged into `dev` (`46c6456`), closed #199; fork `dev` synced. #199 worker (Sonnet, ~$1.15) and the CI reader archived. **Fit roadmap and follow-ups complete.** Next: opal 0.2.0 release, `opal-patches/release-0.2.0/` (new orchestrator).
