# Review: #279 start check once per fit (fork `279-start-check-once`)

Pre-PR review of f7ad258 only (diff `6bef8fc...f7ad258`, stacked on
`274-start-check-newton` 6bef8fc, itself on upstream `dev` 3efc6f8). R 4.6.2,
base and head installed in separate libraries.

**Counts:** blocking 0, should-fix 1, nit 3, design questions 0.

## Should-fix

### S1. The read-time remedy drops `model` and `metadata`; for an unbuilt object configured by a bundled model it does not work (verified)

`R/opal-io.R:136-146`. The example rebuilds with
`opal_obj(y$data, y$parameters, y$map, random, bounds, control, phases, makeadfun_args = args)`
but `opal_obj()` also takes `model` (stored as `configuration$model`) and
`metadata` (stored as `provenance$metadata`).

* Unbuilt object created as `opal_obj(data, model = "opaka")` (parameters and
  map `NULL`) and saved with `intern = TRUE`: running the remedy verbatim, then
  `opal_build(x)`, fails with "Supply parameters or an explicit bundled `model`
  configuration." (reproduced on f7ad258).
* Object with `metadata = list(run = "A")`: the recovered object has
  `provenance$metadata` = `list()` (reproduced). The message promises to
  "recover its configuration".

Low impact (only pre-0.2.1 files with unsupported values), but the point of the
change is a route that works. Fix: add
`model = y$configuration$model, metadata = y$provenance$metadata` to the
example (both `NULL`/`list()`-safe), and add a model-only case to the test.
(Bounds from a build come back with origin "supplied" rather than "default";
acceptable, no need to mention.)

## Nits

### N1. The read test's file has a stale identity (verified)

`tests/testthat/test-makeadfun-args-reserved.R:86-92` edits
`y$makeadfun_args` on an `unclass()`ed sealed object without resealing.
`makeadfun_args` is part of `.opal_obj_identity()` (`R/opal-object.R:54`), so
the file is not what a pre-0.2.1 `opal_save()` wrote: if the read-time check
let it through, `validate_opal_obj()` would reject it as "Invalid or
unsupported opal_obj schema." (seen with `list(ran = "rdev_y")`, same on base).
The test still checks the message and the route, so it is not wrong, but a
resealed object (`y$identity <- opal:::.opal_obj_identity(y)`) would make it
the file the comment says it is.

### N2. `.opal_jitter_centre()` still tapes the random-effect Hessian to read `$par`

`R/opal-multistart.R:141`. `check = FALSE` evaluates nothing, but
`.opal_obj_make_runtime()` still tapes the Hessian
(`.opal_runtime_tape_hessian_checked()`), which on a large model costs
memory and time, and an allocation failure there would stop a jitter that only
needs the fixed-effect layout. Optional: build `MakeADFun` and read `$par`
without the taping step (e.g. a `tape = FALSE` flag), or leave as is and note
it; correctness is fine.

### N3. Comment wording

`R/opal-lifecycle.R:143-158`: "for an unfitted object, opal_build() has
already checked the start" is true only because both callers call
`opal_build()` first (or found a checked runtime in the cache). Say that the
function's precondition is "called after `opal_build(x)`", so a future caller
does not use it on an unbuilt object and skip the check.

## Checked and clean

**Paths that can now skip the start check** (each reasoned from the code and,
where marked, run):

* `opal_fit()` on an unfitted object, default or user `start`: `.opal_optimise()`
  calls `opal_build(x)` first, which runs the check (unbuilt, or built but not
  cached, e.g. read in a new session) or returns a runtime cached by
  `opal_build()`/`opal_rtmb()` under the same identity, which were checked when
  made. A user `start` was never checked by the start check before either (the
  check evaluates the configured start, `object$par`); `.opal_fit_start()`
  validation is unchanged. Bit-identical on base and head (run).
* The skipped checks re-evaluated the same configured start of the same
  object; the only thing they added was the "Rebuilt initial objective
  differs from the saved build" comparison, which `opal_build()` /
  `opal_rtmb()` does on the same identity. Hessian taping errors (with the gc
  retry) are still reported by `.opal_runtime_tape_hessian_checked()` on the
  optimiser and attach runtimes. No early failure becomes a later or worse
  one; a check failure at the attach step can no longer discard a finished
  optimisation.
* Cache contents: only `opal_build()`/`opal_rtmb()` (checked) store unfitted
  runtimes; `opal_attach_fit()` and `opal_from_fit()` store under fitted
  identities. So no unchecked runtime can be served for an unfitted object.
* `opal_update()` (phases, control): new identity, so `opal_build()` checks
  again or finds a checked runtime; two-phase count 1 (test). Phase runtimes
  (`.opal_phase_runtime()`) are fixed-effect tapes and never ran the check.
* `opal_profile()`: each value is `opal_update()` + `opal_build()` (one check)
  + `opal_fit()`; 4 to 2 checks; profile table identical (run).
* `opal_multistart()` / `opal_jitter()`: multistart table identical apart from
  `elapsed`; jitter starts identical (run). Jitter around a fitted object no
  longer needs a passing configured start (test with mocked failing check);
  around an unfitted object it still checks via `opal_rtmb(x)`, consistent
  with `opal_fit()` of that object (which would fail at `opal_build()`).
* `opal_attach_fit()` on unfitted and fitted objects: identical result (run).
  Fixed-effect objects: unchanged path (`opal_rtmb(x, fresh = TRUE)`).
* Stored-fit rebuilds (`opal_read()`, `opal_rtmb()` on fitted objects,
  `opal_from_fit()`): untouched; refits of fitted objects keep the #261
  behaviour (unfitted copy, `object$par` = fitted optimum).
* Objects built before this change: `x$build` set, no cached runtime ->
  `opal_build()` -> `opal_rtmb()` -> full check including the build objective
  comparison. 0.2.1 behaviour from the milestone-1 handoff kept (check only
  when an unfitted object is first built; refits from the configured random
  effects; makeadfun_args restrictions).

**Bit-identity** (base 6bef8fc vs head f7ad258, `identical()` on
`opt` and `last_par_best`): first fit, two-phase fit, fit from a user start,
refit of a fitted object from a start, attach, jitter starts, multistart table
(except elapsed), profile table; opaka quickstart with `rdev_y` random
(objective 1863.9097882682556 on both, 80 s vs 77 s).

**Read-time remedy** (head): `intern`, `ADrep`+`prof` (supplied abbreviated
names are used in the example, `args[["ADrep"]] <- NULL`), `intern` with a
kept `silent.inner`: the example code from the message, evaluated verbatim,
rebuilds and builds. #265 cases still error: `int` (ambiguous name),
`random` (core name, unchanged message without remedy; such files cannot come
from 0.2.0, which rejected core names). Non-list objects fall through to
`validate_opal_obj()`. Elsewhere the message ends "Rebuild the object without
it." as before.

**Tests:** all four new tests fail on 6bef8fc (3 failures + 1 error in
`test-random-effect-validation.R`, 1 error in `test-makeadfun-args-reserved.R`)
and pass on f7ad258. Mocks are `local_mocked_bindings()` scoped to the helper
or test; the temp file is unlinked with `on.exit`; no options, env vars, RNG or
working-directory changes; `git status` clean after the run; no assertions
weakened or skips added. Full suite on head: see below.

**Downstream:** `.opal_refit_runtime`, `.opal_jitter_centre`,
`.opal_check_makeadfun_args` have no callers outside `R/` beyond the new tests;
no change to exports, Rd, saved-fit contract or checksums; `opal_globals()`
unaffected; timing harness only sees fewer evaluations (faster).

**Design (§2, 6, 7, 8):** nothing to raise; no partition-dependent code.

**PR draft / NEWS:** counts and "fits unchanged" match what I measured.

Full suite on f7ad258 (`test_dir`, `NOT_CRAN=true`): 0 failures, 0 errors, 3 skips, 9222 expectations; package tree clean afterwards.
