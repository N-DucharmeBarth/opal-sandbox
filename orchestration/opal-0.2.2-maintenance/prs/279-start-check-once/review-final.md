# Final review: #279 start check once per fit (fork `279-start-check-once`)

Independent review of 574dcf8 (405e698 the change, 574dcf8 the fixes from the
pre-PR review), diff `upstream/dev...574dcf8`, base `dev` 6e7878b (with #274,
PR 283, and the #244 verbs). R 4.6.2; base (6e7878b), head (574dcf8) and
"nofix" (574dcf8 with `R/opal-io.R` from 405e698) installed in separate
libraries. Scripts in this folder: `review-final-blas.R`,
`review-final-counts.R`, `review-final-legacy.R` (named `blas.R` etc. below).

**Counts:** blocking 0, should-fix 0, nit 3, design questions 0.

## A. Pre-PR review findings (review.md, 815eda3)

| Finding | Answered | Evidence |
| --- | --- | --- |
| S1: read-time remedy drops `model` and `metadata` | yes, fully | `R/opal-io.R:141-146` now passes `model = y$configuration$model` and `metadata = y$provenance$metadata`; together with data, parameters, map, random, bounds, control, makeadfun_args and phases that is every `opal_obj()` argument. The new test case (unbuilt object configured by `model = "baseline"`, `metadata = list(run = "A")`) extracts the example from the message and evaluates it verbatim, then checks model, metadata, empty `makeadfun_args` and that it builds. **Verified to fail without the fix**: with 405e698's `opal-io.R` (nofix library) the test fails (2 failures + 1 error); passes on head. |
| N1: read test's file has a stale identity | yes | `write_old()` reseals with `.opal_obj_identity()` before hashing. Verified: `.opal_obj_identity_matches()` is TRUE on the resealed object. (Not a behaviour fix: the read-time check runs before `validate_opal_obj()`, so the test cannot fail without it; it now builds the file the comment describes.) |
| N2: jitter centre still tapes the RE Hessian | yes (comment) | `R/opal-multistart.R:138-142` says so and why; acceptable. |
| N3: precondition wording | yes | `R/opal-lifecycle.R:144-146` states "called after opal_build(x)" and what happens otherwise. Both callers (`opal_attach_fit()` l.121, `.opal_optimise()` l.185) call `opal_build()` first; there are no other callers. |

**Interaction with #274's BLAS diagnosis (verified, `blas.R`).** The
diagnosis lives in `.opal_runtime_start_check()`'s failure path, so it is
reported wherever a check still runs. With `.opal_blas_faulty()` mocked and
the start failing twice in the inner optimisation (the #274 fixture,
`inner.control = list(mgcmax = 1e-12)`, or `.opal_runtime_start_value()`
mocked for an already built object), the error names the BLAS fault on every
path that runs a check: `opal_build()` (unbuilt), `opal_fit()` (unbuilt),
`opal_jitter()` and `opal_multistart()` on an unbuilt object, and, for a
built object whose runtime is not cached (new session), `opal_fit()`,
`opal_attach_fit()` and `opal_rtmb(fresh = TRUE)`. The paths that no longer
check (`opal_jitter(fit)`, refits) evaluate nothing at the start, as
intended; failures later in a fit are the subject of
`issue-draft-blas-check-wider.md`, unchanged by this PR. The removed checks
(optimiser and attach runtimes) repeated the one `opal_build()` had just
passed, so no BLAS diagnosis that the first check would not already give is
lost.

## B. General review

### Nits

**N1. `opal_jitter()` on a fitted fixed-effect object also stops checking
the start; the PR text and NEWS say "random-effect" only (verified).**
`R/opal-multistart.R:143` uses `check = FALSE` for every fitted object, so a
fitted fixed-effect object's jitter centre no longer evaluates `fn`/`gr` nor
compares with `x$build$objective` (`counts.R`: FE `opal_jitter(fit, 2)` 1
check on base, 0 on head). Harmless and consistent (only `$par` is read), but
the NEWS entry and PR item 2 should say "on a fitted object" (or mention
fixed-effect objects), so the change is not undocumented. Fix: wording only.

**N2. Comment reflow** `R/opal-lifecycle.R:156-158`: "...not once per
runtime (#279). The" then "runtime is a newly constructed one" on its own
line, left over from the 574dcf8 edit. Rewrap.

**N3. NEWS bullet style.** The draft's entries use `*`; `NEWS.md` uses `-`
bullets. For the release-prep PR that collects them.

### Out of scope (pre-existing, no action proposed)

A legacy `opal_fit` file (`save_opal_fit()`) with `intern = TRUE` takes
`opal_read()`'s legacy branch (`R/opal-io.R:126`, before the new check):
`opal_from_fit()` rebuilds the runtime before any `makeadfun_args` check and
fails inside TMB ("TMB unexpected" from `TransformADFunObjectTemplate`, fixed-
effect fixture); with `ADreport = TRUE` it fails on the objective comparison
(verified, `legacy.R`). So such a file gets neither #265's message nor the
new remedy. As the issue says, no fit with these values can exist, so these
files cannot be produced by a working fit; noted only for completeness.

### Checked and clean

1. **Bugs.** Start checks per call (`counts.R`, small RE fixture; base ->
   head): `opal_fit()` unbuilt 3 -> 1 (also with `check = TRUE`), `opal_fit()`
   of a built, cached object 2 -> 0, `opal_attach_fit()` 1 -> 0,
   `opal_jitter(fit, 2)` 1 -> 0, `opal_multistart()` around a fit 1 -> 0,
   `opal_profile()` 2 values 4 -> 2; fixed-effect `opal_fit()` unchanged
   (3). Objective identical (-1.1577418595864042 on both). No path gets an
   unchecked runtime for an unfitted object: the runtime cache is written by
   `opal_build()` and `opal_rtmb()` (checked) and by `opal_attach_fit()` /
   `opal_from_fit()` under fitted identities (`.opal_obj_identity()` hashes
   the fit), and `.opal_refit_runtime()` never caches. A built object read
   in a new session is checked once through `opal_build()` -> `opal_rtmb()`
   (including the build-objective comparison). Zero-length fixed-effect
   vectors (profile's attach branch) go through the same `check = FALSE`
   runtime as refits did before. Random effects listed but the Hessian helper
   no-ops when `env$random` is empty. Read-time check: unnamed or non-list
   `makeadfun_args` fall through (no names -> nothing flagged; non-list to
   `validate_opal_obj()`); duplicated unsupported names produce one
   `args[[...]] <- NULL` each, which removes each copy; names are prefixes of
   `MakeADFun` formals, so quoting in the example is safe; core names and
   ambiguous abbreviations keep their (#265) messages.
2. **Consistency.** The remedy is an optional argument; elsewhere the message
   is unchanged (tested). Both callers of `.opal_refit_runtime()` are treated
   alike; the three runtime-mode comment (`R/opal-object.R:404-414`) matches
   the code. `opal_attach_fit()`'s roxygen (inner start from configured
   random effects) still holds.
3. **Downstream.** `.opal_refit_runtime`, `.opal_jitter_centre`,
   `.opal_check_makeadfun_args` are internal; no callers in vignettes,
   `dev/`, `data-raw/` or the sandbox. No export, signature, Rd, saved-fit
   contract or checksum change; `opal_globals()` unaffected; `timing-ab` sees
   fewer evaluations only (no harness change).
4. **Test integrity.** All four new tests fail on base 6e7878b (read test 3
   failures + error; first fit 2 failures; two-phase 1 failure; jitter
   error) and pass on head; the S1 case fails on the nofix library. Mocks are
   `local_mocked_bindings()` scoped to the helper or test; the temp file is
   unlinked via `on.exit`; no options, env vars, RNG (jitter uses `seed`,
   which restores `.Random.seed`) or working-directory changes; no weakened
   assertions or new skips. Full suite on head: last line.
5. **Design (§2, 6, 7, 8).** Nothing partition-dependent; no new options or
   wrappers. No design questions.

**PR draft.** Table counts match my measurements; "fits unchanged" matches
(identical objective; `last_par_best` identity is asserted by the tests).
Apart from N1 and N3, accurate.

Full suite on 574dcf8 (`test_dir`, `NOT_CRAN=true`, installed package): 0 failures, 0 errors, 3 skips, 9412 passes; package tree clean afterwards.
