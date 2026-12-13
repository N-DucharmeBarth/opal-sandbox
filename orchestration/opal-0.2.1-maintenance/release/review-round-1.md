# opal 0.2.1 release review, round 1

Reviewer: independent release reviewer (round 1 of 2), 2026-12-13.
Subject: fork `N-DucharmeBarth/opal` branch `release-0.2.1` @ `aa35cc0`,
base `upstream/main` 34e7515, reviewed as one change
(`git diff upstream/main...release-0.2.1`, 28 files). R 4.6.2 from
`shared/setup/install-r-opal.sh` (first run, no openssl failure).

## Verdict

**0 blocking, 1 should-fix, 4 nits.** The code is correct as a whole and
ready to release. The one should-fix concerns the after-release tag command,
not the code. README question: **update README in the release branch**
(both vignettes stay as they are), see D below.

## Blocking

None.

## Should-fix

### S1. The tag command tags `main`'s tip as it is when the command runs, not the PR's merge commit (verified that bots can push to main; that one will this time is plausible)

`release/after-release.md:39` (`--target "$(gh api .../commits/main --jq .sha)"`),
with the check at `:32`.

The merge push to `main` starts two workflows that may push a commit to
`main` themselves: `document.yaml` (on any push touching `R/**`; commits
"Update documentation" when roxygen output differs) and
`render-rmarkdown.yaml` (the push touches `vignettes/*.qmd`, so the merge
renders `opakapaka-fit-review` and `phased-estimation`, and the job ends with
`git add . && git commit && git push`). Today neither should commit:
roxygen 8.1.1 on `release-0.2.1` reproduces `man/` exactly (checked), and
vignette HTML is ignored. But if one does, or if the README is updated in
this branch (see D) and the CI render of `README.md` differs from the
committed file, `main`'s tip becomes a bot commit within minutes of the
merge. Then the check at `:32` prints a "Re-build changed documents" or
"Update documentation" line, and the user has no command for that case.
`--target` also queries `main` again, separately from the check, so the
two can see different tips.

Fix: take the target from the PR, so the tag is always on the merge commit
and the command needs no PR number:

```bash
sha=$(gh api "repos/N-DucharmeBarth-NOAA/opal/pulls?state=closed&base=main&head=N-DucharmeBarth:release-0.2.1" --jq '.[0].merge_commit_sha') && gh api "repos/N-DucharmeBarth-NOAA/opal/commits/$sha" --jq '.sha + "  " + (.commit.message | split("\n")[0])'
```

followed by `gh release create v0.2.1 ... --target "$sha"` in the same
command chain. Also say in (b) that a later "Update documentation" or
"Re-build changed documents" commit on `main` is harmless: the tag still
goes on the merge commit.

## Nits

### N1. NEWS on #265 does not say that saved *unfitted* objects are checked too (plausible, negligible)

`NEWS.md` (0.2.1, Behaviour changes, "`opal_obj()` and `opal_fit()`
reject ..."); `R/opal-object.R:243` runs `.opal_check_makeadfun_args()` in
`validate_opal_obj()`, so `opal_read()`, `opal_save()` and `opal_update()`
of an object saved with, e.g., `intern = TRUE` now error. The summary's "fits saved with
0.2.0 read unchanged" still holds: I checked that a fit with
`intern = TRUE` cannot be made on 0.2.0 (`opal_fit()` stops with
"Parameters must be numeric arrays without NA values"), so no such
fit exists. Only an unfitted object saved with one of these values is affected.
Optional: add "(also when an object is read or updated)" to the entry.

### N2. NEWS #222 gives only the SD at A2

`NEWS.md` (Bug fixes, `get_parameters()` cessation entry) and
`release-notes.md:28` say that the default SD at `A2` falls by about 40%. At
`growth_age_offset = 0` the default SD at `A1` also rises by 10-24% (#222
notes' impact table). Optional: "the default SD at `A2` falls by about 40%,
and at `A1` it rises by up to about 25% unless the curve starts at age 0".

### N3. `after-release.md:54` (c) is a container path and needs fork write access

`cd /home/user/opal ... && git push origin main-into-dev-0.2.1` works only
in a Claude session's clone. The user's `gh` login (`N-DucharmeBarth-NOAA`)
cannot push to the fork (CLAUDE.md), so the user cannot run "to do it by
hand" as written. The text already says the orchestrator prepares the
branch; label the block "orchestrator only" and keep the `gh pr create`
block for the user.

### N4. `vignettes/opakapaka-fit-review.qmd:131` still fixes the number of jitters in the text

`"The ", n_run, " starts (the default and seven jitters)"`: the count is
computed but "seven" is literal. The jitter count is fixed in the article's
own setup chunk, so the text is true today; `n_run - 1L` would keep it true.

## Design questions (DESIGN.md §2, 6, 7, 8; not blocking)

* §6 (contract) vs CONTRIBUTING "Numerical changes": CONTRIBUTING lists
  "default values" as a numerical change that needs a contract bump, and #222
  changes default starting values without one. The PR reviewers' reasoning
  (the contract identifies stored fits, which store their parameters, so
  nothing stored changes) is sound. CONTRIBUTING should say that defaults
  which only feed `get_parameters()` are not part of the contract, so the
  next case is not argued again.
* §5/§7 (runtime state): the Laplace inner start is now managed in three
  places (`.opal_runtime_reset_random()` after the start check, the
  `check = FALSE` refit runtime, the stored-fit branch), and cached runtimes
  (`opal_rtmb(x)` without `fresh`) still pick up any evaluation a caller
  makes (#270). A target design might make the inner start an explicit input
  of each evaluation path (or reset it on every cache hit for unfitted
  objects) instead of a property of the runtime's history.
* §7 (`makeadfun_args`): an allowlist (`inner.control`, `ridge.correct`,
  ...) instead of the blocklist plus name resolver would follow the RTMB
  formals less closely and would be easier to keep correct across RTMB
  versions (the resolver reads `formals(RTMB::MakeADFun)` at run time, which
  is right today: `func, parameters, random, profile, integrate, intern, map,
  ADreport, silent, ridge.correct, ...`).
* §8 (release model): a maintenance branch from `main` with cherry-picked
  merges, then `main` into `dev`, worked cleanly here because no milestone 1
  PR touched the same files. Worth recording in DESIGN §8 or CONTRIBUTING
  as the 0.x.y procedure, with the condition (fix PRs must not depend on
  milestone code) that made it work.

## D. Release mechanics and the README question

* **README: update it in this release branch.** Change `README.Rmd` and
  `README.md` together (lines 28, 36, 43, 70, 74 of `README.Rmd`: "current
  release 0.2.0", `@v0.2.0`). Reasons: `main`'s README and the release pkgdown
  site (built from `main` on the merge) would otherwise announce 0.2.0 while
  `DESCRIPTION` says 0.2.1, until a separate PR into `main` gets through review
  and CI. The `@v0.2.1` install line is wrong only between the merge and step
  (b), minutes if (b) is run as written. The 0.2.0 precedent (#229 after the
  release) was a larger docs rewrite, not a version bump. Keep the rest
  as it is: "contract v6 ... 0.2.0 uses contract v6", the citation example
  and the rebuild text stay true under 0.2.1. **Leave the two vignettes**
  (`quickstart.qmd:189` "unchanged in 0.2.0", `seasonal-cpue-impact.qmd:19`
  "Opal 0.2.0 uses ... v6"): both state facts about 0.2.0 that remain true, and
  editing them would make the merge re-render two more long articles.
  With the README change, S1's fix matters more (README.Rmd triggers the
  render job, which may commit `README.md`); render `README.md` with the
  same `rmarkdown::render()` call as the workflow, so the CI render
  produces no diff. Drop follow-up step 4 from `pr-draft-main.md:133` and
  update the README sentences at `pr-draft-main.md:122` and `notes.md:36`.
* Checked and correct: exactly the seven merges (8dd3186, a856731,
  1201b09, dff254a, d2b0b30, 874e8d9, f322e38), in `dev`'s order, each with
  its `(cherry picked from commit ...)` trailer. No other 0.2.1 milestone
  merge is on `dev` (`dev` tip f322e38; #250-#273 not picked are milestone 1).
  The union of files the seven merges change equals the 26 non-release files
  of the branch diff, and all 26 are byte-identical to `upstream/dev`.
  `DESCRIPTION` 0.2.1. `git merge-tree` of `upstream/dev` with
  `release-0.2.1` is clean and differs from `dev` only in `DESCRIPTION` and
  `NEWS.md`, as `after-release.md` (c) says.
* NEWS checked claim by claim against the code: #232 (reset, attach error
  text), #261 (refit runtime; "without `phases`, a refit gives the same
  result": verified bit-identical, also on Opakapaka, see C), #267 (stages,
  retry, messages), #222/#224 (formulae, error), #221 (edges, `"auto"`),
  #226 (`.opal_elapsed()` shapes), #265 (resolver, defaults accepted), #220,
  #225, #227. All accurate apart from N1/N2. Nothing missing from it. PR draft
  and release notes match NEWS.
* `after-release.md` (a): correct (`--base main`, `--head
  N-DucharmeBarth:release-0.2.1`, `--no-maintainer-edit`, title
  matches line 1 of the draft, `tail -n +3` gives the body). (b): see S1.
  (c): correct merge direction and expected result; see N3.

## What I checked and found clean

**A. Code, read as a whole on `release-0.2.1`.**
* `.opal_obj_make_runtime()` modes: the stored-fit branch is unchanged
  (stored fits, `opal_check()`, `opal_read()` and legacy `opal_fit` migration
  in `R/opal-io.R` behave as in 0.2.0). Unfitted `check = TRUE`: start check
  then reset; `opal_start_objective` is set only there, read once by
  `opal_build()`, and stripped by `opal_rtmb()` and `opal_build()` before
  caching, so no runtime keeps it. `check = FALSE` is reached only through
  `.opal_refit_runtime()`, for fitted objects with random effects.
* Reset: restores `last.par.best`, `last.par`, `last.par1/2`, `last.par.ok`
  and `value.best` to the state at construction; it skips runtimes whose random
  effects are all mapped (`env$random` empty; tested). The retry path
  resets before retrying, so the retry starts from the configured random effects.
* Refit runtime: data depend on parameters only through
  `.opal_runtime_data()`'s prior lambdas (map/shape only), so building from
  the configured parameters is equivalent; `object$par` is the stored
  optimum, so the default start is unchanged. Phased refits: earlier phases
  read held random effects from `x$fit$parameters` (`.opal_phase_parameters()`),
  as documented; probe: phased refit of a fitted object reaches the same
  objective and passes the check. `opal_attach_fit()` on a fitted
  random-effect object with `check = TRUE` passes. The cached runtime
  stored by attach has the same `last.par.best` as a rebuilt fitted runtime.
* Error messages: the start check, the refit taping and the attach-time
  NaN share wording (`.opal_stop_hessian()`, "random effects (names)");
  fixed-effect paths keep "Initial objective or gradient is not finite."
* `makeadfun_args`: resolver matches R's argument matching (exact first,
  then unique partial among open formals; checked
  `list(intern = FALSE, inte = TRUE)` resolves `inte` to `integrate`, as
  `do.call()` would); unnamed lists are rejected earlier by the named-list
  check.
* No new function is called inside `opal_model()`, so `opal_globals()` (MCMC
  workers) needs nothing new; MCMC on fitted objects uses the unchanged
  stored-fit branch; on unfitted ones the joint start is the configured
  random effects (documented behaviour change).
* `.opal_elapsed()`, `.opal_composition_native_edges()` and the
  `get_parameters()` cessation code: correct, including the issue's
  [0, 4], [4, 8] pooled example; `mu_a[A1]`/`mu_a[A2]` index as
  `opal_model()` does (`R/model.R:124-125`).
* No dead code left by the series; `.opal_fit_empty()`/`.opal_obj_unfitted()`
  replace the four copies.

**B. On `main`.** Nothing relies on dev-only code: the package builds and
checks from the tarball without dev-only functions (no new "no visible
function" NOTE), the test helpers used (`small_opal_object()`) exist on main,
and the `phased-estimation` change uses `fit_one`, defined earlier in the
same article (line 84). Bundled data and fits are untouched (no `data/`,
`inst/extdata/` or `_reference/` change), contract stays v6, no checksum
change. Benchmark on a PR into `main`: BASE is the PR base (`main`), and the
harness (`tests/testthat/helper-*.R`, `dev/`) is not changed by the branch,
so both libraries run main's harness; the same changes passed `timing-ab`
against `dev` without `performance-accepted`.

**C. Runs (R 4.6.2, this container).**
* `R CMD check --no-manual --ignore-vignettes` on the built tarball:
  0 errors, 0 warnings, 2 NOTEs, both on `main` already (hidden `.renvignore` plus
  the `.git` file of my worktree; `head`/`tail` in composition code).
  Tests inside the check: FAIL 0, WARN 32, SKIP 16, PASS 4950.
* roxygen 8.1.1 on the branch: no change to `man/` or `NAMESPACE`.
* New tests against an install of `upstream/main` (0.2.0): every new test
  of a fix fails there (random-effect validation 12 of 14 new tests; the other two,
  the fixed-effect refit and the all-mapped block, are guards that the
  behaviour is unchanged and pass on both, as they should; makeadfun 9/9;
  compare 1/1; growth 4/4; composition 3/3, including the two updated
  expectations).
* #232 `repro.R`: main fails with "`obj` does not reproduce `opt$objective`";
  release-0.2.1 fits to 1868.41, check passes, `opal_check()`, save and
  `opal_read(rebuild = TRUE)` and a fresh runtime all give 1868.41.
* #261 `repro-attach.R`: main fails both (attach: does not reproduce;
  refit from the good start: NA/NaN gradient); release attaches 1868.41
  and the refit reaches 1868.41 with the check passing.
* #261 `repro-refit.R`: main fails (does not reproduce); release attaches
  1868.41, **but its fit check fails here** (nlminb convergence 1, max
  gradient 1.5e-3). Not a defect: fitting the unfitted object from the same
  start with the same controls gives a bit-identical `opt$par` and the same
  check failure, so it is that start's optimisation, as NEWS
  says ("a refit gives the same result as fitting the unfitted object from
  the same start"). The #261 notes report only the objective.
* Articles: see the render section below.

## Article renders

Both changed articles render on `release-0.2.1` with `quarto render
--to html` (R 4.6.2, this container), no errors or warnings:

* `phased-estimation.qmd` (1 min 39 s): the random-effect fit from the
  fixed-effect estimates runs in two phases; objectives 2168.93 (phase 1,
  joint at zero deviations) and 1863.91 (phase 2, Laplace),
  `exp(log_sigma_r)` 0.304. The multistart prose (8 starts, 2 reach the
  better minimum in one phase, 0 with selectivity held) is unchanged.
* `opakapaka-fit-review.qmd` (28 s): the generated prose reads "The 8 starts
  (the default and seven jitters) end in 2 minima. The better one, with
  objective 1831.669, is reached from 2 of them (jitter_1 and jitter_2); the
  other 6, including the default start, end at 1832.412. Both pass
  `opal_check()`. The bundled fit is at the second ... worse by 0.743 ...",
  followed by the `par_sel[1, 2]` comparison. That is the same text as the
  0.2.0 article on this platform; the one-, three- and failed-start branches
  were not exercised here (they cannot be without changing the seeds).
