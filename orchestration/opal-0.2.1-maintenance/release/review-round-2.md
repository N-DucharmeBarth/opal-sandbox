# opal 0.2.1 release review, round 2 (independent)

Reviewed: fork `N-DucharmeBarth/opal` branch `release-0.2.1` at `fd1f3c3`,
base `upstream/main` 34e7515, compared with `upstream/dev` f322e38.
Reviewer session: round 2 of 2; written before reading round 1's report
(comparison at the end). Environment: R 4.6.2 from
`shared/setup/install-r-opal.sh`, opal installed twice (`upstream/main` =
0.2.0 and `release-0.2.1` = 0.2.1) into separate libraries.

**Verdict: releasable.** No blocking findings. Two should-fix items are in
the release text (PR draft, notes, after-release, release notes), not in the
code; fix them before the user opens the PR. Counts: blocking 0,
should-fix 2, nit 7, design questions 3.

## Blocking

None.

## Should-fix

### S1. PR draft, notes and after-release are stale after review round 1; the main-into-dev merge now conflicts (verified)

`release/pr-draft-main.md:7-9`, `:126-127`; `release/notes.md:38-39`;
`release/after-release.md:74-79`.

Round 1's commit `fd1f3c3` changed `README.Rmd`, `README.md` and
`vignettes/opakapaka-fit-review.qmd` on the release branch only, but the
texts still say:

* "one release commit (version 0.2.1 and NEWS)" (PR draft summary): there are
  two, `aa35cc0` and `fd1f3c3`;
* "28 files, only the seven PRs' files plus `DESCRIPTION` and `NEWS.md`"
  (PR draft and notes): `git diff --stat upstream/main...release-0.2.1` gives
  30 files, the extra two being `README.Rmd` and `README.md`;
* "Every ... `vignettes/` file the PRs touch is identical on `release-0.2.1`
  and `upstream/dev`": `vignettes/opakapaka-fit-review.qmd` differs (line 131,
  `n_run - 1L` jitters instead of "seven");
* after-release (c): "the merge changes only `DESCRIPTION` (0.2.1) and
  `NEWS.md`": the main-into-dev merge also brings `README.Rmd`, `README.md`
  and the article line into `dev`.

* after-release (c) and the PR draft: "Dry-run merge of `release-0.2.1` into
  `upstream/dev`: clean, no conflicts". **Not true any more.** I repeated
  the dry run (`git checkout --detach upstream/dev && git merge --no-ff
  release-0.2.1`): it **conflicts** in `vignettes/opakapaka-fit-review.qmd`
  line 131. #275 (on both sides) changed that hunk from the base 34e7515, and
  `fd1f3c3` changed it again on the release side only, so the three-way
  merge sees two different edits of one hunk (dev: "the default and seven
  jitters", release: `n_run - 1L` jitters). `DESCRIPTION`, `NEWS.md`,
  `README.Rmd` and `README.md` merge cleanly. The real step (c) merges
  `upstream/main` after the PR, which has the release's content, so it will
  stop with this conflict.

Failure scenario: the orchestrator runs (c)'s chained command, the `git
merge` fails, the `&& git push` does not run, and the instructions say a
conflict can only come from `DESCRIPTION`/`NEWS.md`. Also, the user posts a
PR whose verification section is checkably false.

Fix: in the PR draft and notes, say two release commits, 30 files (the seven
PRs' files plus `DESCRIPTION`, `NEWS.md`, `README.Rmd`, `README.md`), and that
the PR files are identical to `upstream/dev` except
`vignettes/opakapaka-fit-review.qmd` (the jitter count, release only); drop
"no conflicts". In (c), say the merge changes `DESCRIPTION`, `NEWS.md`,
`README.Rmd`, `README.md` and the article, and that the article conflicts:
resolve with main's version
(`git checkout --theirs vignettes/opakapaka-fit-review.qmd && git add
vignettes/opakapaka-fit-review.qmd && git commit --no-edit`), unless a dev PR
changed the article meanwhile. Alternatively land the one-line jitter fix on
`dev` first (a tiny fork PR), after which the merge is clean again.

### S2. Release notes omit the `makeadfun_args` restriction from "Behaviour changes to know about" (verified)

`release/release-notes.md:25-33`.

NEWS (`NEWS.md`, 0.2.1 "Behaviour changes") and the PR draft list #265 as a
behaviour change; the GitHub release notes list it only as a fix. It is the
one 0.2.1 change that can make an existing file unreadable: I saved an
unfitted object with `makeadfun_args = list(intern = TRUE)` with 0.2.0, and
`opal_read()` on it with 0.2.1 stops with "`makeadfun_args` cannot set
intern: opal does not support it ...". Users who read only the release notes
are not warned.

Fix: add one bullet under "Behaviour changes to know about": `opal_obj()`,
`opal_fit()` and reading, saving or updating an object now reject
`intern = TRUE`, `ADreport = TRUE` and non-`NULL` `integrate`/`profile` in
`makeadfun_args` (also abbreviated), so an unfitted object saved with one of
them no longer reads.

## Nits

### N1. `opal_jitter()` on a fitted random-effect object runs the full start check (verified; pre-existing)

`R/opal-multistart.R:134-140` (`.opal_jitter_centre()`).

For `around = "start"` (the default) on a fitted object it calls
`.opal_obj_make_runtime(.opal_obj_unfitted(x))` with `check = TRUE` only to
read `$par`: a Laplace evaluation and gradient at the configured start plus a
Hessian tape (traced: 1 start check per `opal_jitter()` call). With a
configured start that fails the start check (mocked
`.opal_runtime_start_check` to fail), `opal_jitter(fitted, 2)` errors while
`opal_fit(fitted, start = ...)` on the same object succeeds (#261 made refits
independent of the start check). Same code path on main, so not a
regression; the cost and the inconsistency remain. Fix: build the runtime
with an option that evaluates and tapes nothing (or derive the fixed-effect
start from `x$parameters`/`x$map` directly).

### N2. A first random-effect fit still runs the start check three times (verified; not a regression)

`R/opal-lifecycle.R:154-158` (`.opal_refit_runtime()`, unfitted branch),
`R/opal-lifecycle.R:406`.

Traced on `small_opal_object(TRUE)`: `opal_fit()` builds 3 runtimes and runs
3 start checks (`opal_build()`, the optimiser runtime, the attach runtime in
`opal_attach_fit()`); a 2-phase fit runs 2, `opal_profile()` with 2 values
runs 4. Main runs the same number of start evaluations, so nothing got
worse, but with #267 each check is a Laplace evaluation, a gradient and a
Hessian tape, an intermittent failure (#267's case) can now print the
"succeeded when retried" message up to three times per fit, and a start
check that fails at the attach step discards a finished optimisation. The
start was already checked by `opal_build()`; the optimiser and attach
runtimes of an unfitted object could use the `check = FALSE` mode that
refits use. Follow-up, not for 0.2.1.

### N3. NEWS #267 overstates where the start check runs (verified by reading)

`NEWS.md:30-36` (release branch).

"`opal_build()` (and everything that builds a runtime)" — the stored-fit
branch (`opal_read(rebuild = TRUE)`, `opal_check()`, `opal_rtmb()` on a fitted
object) and refit runtimes (#261, `check = FALSE`) do not run it. "is retried
once from the configured random effects first" reads oddly ("first" =
after a garbage collection?). Suggest: "everything that builds the runtime
of an unfitted object ... A failed start evaluation is retried once, after
a garbage collection, from the configured random effects; a retry that
succeeds is reported in a message."

### N4. #261 repro: the refit of the early-stopped fit does not converge cleanly here (verified)

`orchestration/.../prs/261-refit-inner-start/repro-refit.R`.

On main the refit stops with "`obj` does not reproduce `opt$objective`"
(as the PR says). On release it reaches 1868.41023 (same as the first fit)
but `nlminb` returns convergence 1 ("false convergence (8)"), max gradient
1.5e-3, so the fit check fails and warns. The #261 PR text says the three
Opakapaka cases end "with convergence 0". The first fit from the start on
the same machine converges (0, max gradient 7.4e-5). This is optimiser
behaviour from a different start, not a defect in the change, but the PR
claim is platform-dependent; worth one word in the PR text if it is quoted
again. `repro-attach.R` on release: attach 1868.41, `opal_fit(old, start =
good)` 1868.41 with check TRUE; on main: the first step already fails with
"does not reproduce".

### N5. The read-time `makeadfun_args` error gives no way out (verified)

`R/opal-fit.R:1517-1524`. For an object saved with `intern = TRUE`,
`opal_read()` fails with "Rebuild the object without it", but the object
cannot be read to rebuild it with `opal_update()`. Suggest naming the route
(`readRDS()`, drop the entry, `opal_obj()` again) or listing the values that
are accepted. Low impact (no fit with these values can exist).

### N6. after-release (c): fast-forward of the fork's `dev` uses a possibly stale ref (verified by reading)

`release/after-release.md:83-84`. `git push origin upstream/dev:refs/heads/dev`
is run after the user merges the main-into-dev PR, but the command block has
no `git fetch upstream dev` after that merge, so in the orchestrator's clone
`upstream/dev` is the pre-merge tip. Add the fetch:
`cd /home/user/opal && git fetch upstream dev && git push origin upstream/dev:refs/heads/dev`.

### N7. PR draft does not mirror main's PR template (verified)

`release/pr-draft-main.md`. `upstream/main:.github/PULL_REQUEST_TEMPLATE.md`
has "What this changes", "Numerical impact" and "Checklist"; the draft has
"Summary" instead of the first and no checklist. Rename "Summary" to "What
this changes" and add the checklist (check: R CMD check passes; golden tests
unchanged, as #222 does not touch the bundled presets; backward compatibility
documented in NEWS; roxygen regenerated).

## Design questions (DESIGN.md §2, 6, 7, 8; not blocking)

1. **Default-value changes and the contract (§6 invariants 4-5,
   CONTRIBUTING "Numerical changes").** CONTRIBUTING defines a numerical
   change as anything that alters the objective "for an existing model
   configuration", naming "default values" as an example, and requires a
   contract bump. #222 changes the default `log_SD1`/`log_SD2` (cessation +
   `"sd"`) without a bump; the #222 review decided no bump is needed because
   saved fits carry their parameters and no bundled preset is affected. That
   reasoning is sound, but it contradicts the written rule. Either the rule
   should say that defaults of non-legacy options may change without a bump
   when no saved fit or golden reference is affected (with a NEWS entry), or
   such changes need the protocol.
2. **History independence as an invariant (§6).** #232 and #261 establish
   that a fresh or refit runtime evaluates exactly as a newly constructed
   RTMB object would. This is a useful invariant (reproducibility of
   re-evaluation, MCMC starts, `opal_attach_fit()`), but it is not in §6, and
   phased refits deliberately remain history-dependent (earlier phases hold
   the random effects at the stored fit's values). Worth recording in §6 with
   that exception, so stage 1/2 work (the new runtime layer) keeps it.
3. **Start-check cost at scale (§2 goals, §8 roadmap).** Each runtime of an
   unfitted random-effect object evaluates the Laplace objective and gradient
   and tapes the random-effect Hessian, three times per first fit (N2). For
   the larger multi-region models in §2 the Hessian tape is the dominant
   memory cost (#267's own motivation). The runtime/caching design in the
   roadmap could check once per object identity and reuse the result.

## What I checked and found clean

**Release mechanics (D).**
* `upstream/main..release-0.2.1` is exactly nine commits: the seven merges
  8dd3186 (#260), a856731 (#266), 1201b09 (#269), dff254a (#271), d2b0b30
  (#272), 874e8d9 (#275), f322e38 (#276), in that order, each with its
  `(cherry picked from commit ...)` trailer, then `aa35cc0` and `fd1f3c3`.
  Nothing missing: `git log --first-parent upstream/main..f322e38` has only
  these seven fix merges plus milestone 1 merges (design waves, #241, #238,
  #239, #240, #247, #255, #256, #237, #233, contributing) that are correctly
  excluded; `upstream/dev` is f322e38.
* Files: every file in `git diff upstream/main release-0.2.1` is identical to
  `upstream/dev` except `DESCRIPTION` (0.2.1), `NEWS.md` (0.2.1 section),
  `README.Rmd`/`README.md` (version strings, tag, install line, citation) and
  `vignettes/opakapaka-fit-review.qmd` (jitter count). The other dev-vs-release
  differences are milestone 1 files (config, data, structure, units, CONFIG-SPEC,
  DESIGN, CONTRIBUTING, PR template, `.Rbuildignore`), correctly not released.
* Nothing in the release depends on dev-only code: the release builds,
  installs and passes check on its own; the diff uses no milestone 1 function
  (`opal_data()`, `opal_config()`, units, conditions).
* `DESCRIPTION` Version 0.2.1. README: all 0.2.0 references that mean "the
  current release" now say 0.2.1; "0.2.0 uses contract v6" and "before 0.2.0"
  (SC22) are correctly left. `README.md` re-rendered from `README.Rmd` with
  the release library: no diff from the committed file.
* NEWS checked claim by claim against the code: #232 (reset in
  `.opal_runtime_reset_random()`, attach message in `opal_fit()` raw path),
  #261 (`.opal_refit_runtime()`, phases caveat matches `.opal_phase_parameters`),
  #267 (except N3), #222 (CV-implied SDs from `get_growth()` at `A1`/`A2`,
  consistent with `opal_model()`'s `mu_a[A1]`, `mu_a[A2]`), #224, #221,
  #226, #265 (read/save/update all go through `validate_opal_obj()`), CI and
  articles. Complete: every user-visible change in the diff has an entry.
* after-release (a): the command needs no editing; the sandbox branch
  `claude/opal-0.2.1-maintenance-release` exists. (b): the tag goes on the PR's
  merge commit read from the API, with a check step first; `gh release
  create --target "$sha"` creates the tag there. Safe. (c) main-into-dev is a
  `--no-ff` merge of `upstream/main` into a branch from `upstream/dev`, pushed
  to the fork only: safe, but it now conflicts (S1; see also N6).

**Code read as a whole (A).** `R/opal-object.R`, `R/opal-fit.R`,
`R/opal-lifecycle.R`, `R/opal-multistart.R`, `R/opal-phases.R`,
`R/opal-compare.R`, `R/parameters.R`, `R/growth.R`, `R/opal-residuals.R`,
`R/opal-posterior.R`:
* The three modes of `.opal_obj_make_runtime()` are consistent: the stored-fit
  branch is untouched; the unfitted branch resets after the start check and
  the build-objective comparison; `check = FALSE` tapes the Hessian and
  evaluates nothing, and its caller sets `object$par` to the fitted optimum.
  `opal_build()` no longer evaluates the start twice; the
  `opal_start_objective` attribute is stripped before any runtime is cached
  or returned (`opal_build()`, `opal_rtmb()`).
* No TMB state left behind: the reset restores `last.par.best`, `last.par`,
  `last.par1/2`, `last.par.ok`, `value.best` to construction state (verified:
  `identical(env$last.par.best, env$par)` on release, FALSE on main).
* Fixed-effect objects and all-mapped random blocks skip every new path (the
  reset, the retry, the refit runtime); the generic messages remain.
* `.opal_fit_empty()` / `.opal_obj_unfitted()` replace three duplicated
  literals; no dead code left from the per-PR versions.
* `makeadfun_args`: name resolution matches R's argument matching for
  `RTMB::MakeADFun` (formals before `...`: func, parameters, random,
  profile, integrate, intern, map, ADreport, silent, ridge.correct; defaults
  NULL/NULL/FALSE/FALSE). My cases: `p` resolves to `profile` and is
  rejected (accepted silently on main); `r` → `ridge.correct`, accepted;
  `int` and `i` are ambiguous (integrate, intern), error; `intern = FALSE,
  int = TRUE` → `int` resolves to `integrate` (exact match first), rejected;
  `AD = TRUE` rejected. Unnamed entries cannot reach `MakeADFun()`
  positionally: `.opal_validate_named_list()` requires non-empty unique names.
* Elapsed reader: list, number, `difftime`, `proc_time` and missing fields all
  give a number or `NA`.
* Cessation (#224): `A2 < A1` with the bundled `L1 < L2` is rejected with
  the `A2 > A1` message; the fully swapped case (`A1 > A2` and `L1 > L2`)
  would give a positive `rmax`, but `get_parameters()` loads `L1`/`L2` from
  the bundled sets, where `L1 < L2`, so it cannot arise there.
* Composition edges (#221): `.opal_composition_native_edges()` replaces the
  inline code; pooled end bins extend to the native grid ends; truncate
  caveat documented.

**Runs (C).**
* `R CMD check --no-manual --ignore-vignettes` on the built tarball: 0 errors,
  0 warnings, 2 NOTEs (`.renvignore`; `tail` without a visible binding in
  `.opal_composition_grid_width`/`.opal_composition_input`, both on main
  already). Tests inside check: FAIL 0, WARN 32, SKIP 16, PASS 4950.
* roxygen on the release branch regenerates `man/` with no diff.
* New tests fail on main (release test files run against the main library):
  `test-random-effect-validation.R` 12 of 18 fail (all the new #232, #261,
  #267 tests), `test-makeadfun-args-reserved.R` 9 of 9, `test-growth.R` the 4
  new #222/#224 tests, `test-composition-schemes-reporting.R` 3 (#221),
  `test-opal-compare.R` 1 (#226).
* #232 `repro.R`: main stops after 101 s with "`obj` does not reproduce
  `opt$objective`"; release: objective 1868.41, convergence 0, fit check,
  `opal_check()` and `opal_read(rebuild = TRUE)` pass, `fresh$fn(opt$par)` =
  1868.41 (127 s).
* #261 `repro-attach.R` and `repro-refit.R`: see N4 (fixed; the refit from
  the early-stopped fit converges with code 1 here).
* Bundled fit on release: `opal_read(rebuild = TRUE)` reads it as
  `opal_model_contract_v6`, objective 1832.412, `opal_check()` passes; no
  file under `inst/`, `data/`, `tests/testthat/_reference/` or `R/model.R`
  changes, so the v6 contract and the checksums of stored fits are untouched.
* Renders with the release library: `phased-estimation.qmd` (133 s) and
  `opakapaka-fit-review.qmd` (31 s) render; the generated multistart prose
  reads "The 8 starts (the default and 7 jitters) end in 2 minima ... Both
  pass `opal_check()`. The bundled fit is at the second ...", matching the
  table. README renders unchanged.
* My edge cases (none covered by an existing test), release vs main:
  1. `makeadfun_args` abbreviations (above).
  2. Phased random-effect fit, then a refit from a shifted start on the
     fitted phased object, then `opal_check()`: same objective, check passes;
     the refit runs no start check.
  3. `opal_profile()` on a random-effect fit: completes, 4 start checks for
     2 values (each profile point is an unfitted copy at the fitted random
     effects).
  4. `opal_multistart()` around a fitted random-effect object
     (`around = "fit"`): one minimum, 0 start checks.
  5. `opal_save()` + `opal_read(rebuild = TRUE)` of a random-effect fit:
     reports identical.
  6. Unfitted object with `intern = TRUE` saved by 0.2.0, read by 0.2.1:
     errors (S2, N5).
  7. `opal_jitter()` on a fitted random-effect object with a failing start
     check (N1).
* Main specifics (B): `benchmark.yaml` on a PR into `main` compares HEAD with
  the merge's first parent (main's tip). The harness files
  (`tests/testthat/helper-*.R`, `dev/`) are not changed by the release, so
  BASE (0.2.0) runs the same harness; nothing in it needs dev-only code. Not
  run here (hosted only). `render-rmarkdown.yaml` will run on the merge push
  to `main` (README.Rmd and two vignettes change against a resolvable
  BEFORE_SHA) and may push a "Re-build changed documents" commit; after-release
  (b) already tags the merge commit, not the tip, so that is harmless.

**Not checked.** Upstream issue and milestone state (this session has no
GitHub API access to upstream); hosted CI on the release PR.

## Comparison with round 1

(Written after the findings above.)

Round 1 reviewed `aa35cc0` (before `fd1f3c3`). Its findings and their state
at `fd1f3c3`:

* Its S1 (tag on `main`'s tip instead of the merge commit): fixed; I checked
  the new (b) and found it safe.
* Its README recommendation, N1 (#265 also on read/save/update), N2 (#222
  SD at `A1`), N3 (container path in (c)): all applied in `fd1f3c3`; I found
  them correct.
* Its N4 (the literal "seven jitters" in the article): applied in `fd1f3c3`,
  and **this fix is what makes the main-into-dev merge conflict** (my S1).
  Round 1's clean `git merge-tree` result was true at `aa35cc0`; nobody
  re-ran it after the fix, and the notes, PR draft and after-release kept
  the old "clean" statement.
* Its run of `repro-refit.R` found the same convergence-1 fit check failure
  as my N4, and went further: fitting the unfitted object from the same start
  gives a bit-identical `opt$par` and the same check failure. So N4 is
  confirmed as optimiser behaviour from that start; only the #261 PR text's
  "convergence 0" is platform-specific.
* Its design questions overlap with mine on the CONTRIBUTING default-value
  rule (my 1) and runtime state (my 2); it also raised an allowlist for
  `makeadfun_args` and recording the maintenance-branch procedure in §8,
  which I did not.

Found here and not in round 1: S1 (the conflict and the stale verification
text, both introduced or left by `fd1f3c3`), S2 (release notes omit #265 as a
behaviour change; verified with a 0.2.0-saved object), N1 (`opal_jitter()`
start check on fitted random-effect objects), N2 (three start checks per
first fit), N3 (NEWS #267 wording), N5 (read-time error has no way out), N6
(stale `upstream/dev` in the fast-forward), N7 (PR template headings).
