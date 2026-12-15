# Fix check: `tmp-270-review-final-fixes` 7ef9b03 (#270)

Scope: diff e65534a..7ef9b03 (6 files) against `review-final.md` (SF1, N1, N2),
the callers it touches, the new tests with the fixes reverted, the touched
test file, and the PR text's figures. Not a full review. R 4.6.2 in this
container, opal loaded with `pkgload::load_all()` from the fork's
`tmp-270-review-final-fixes`.

**Counts: 0 blocking, 0 should-fix, 2 nits.**

## Blocking

None.

## Should-fix

None.

## Nits

* **N1. `opal_read(rebuild = TRUE)` builds the runtime twice at a limit of 0.**
  `R/opal-io.R:176-179`. `opal_build(x)` rebuilds and checks an unchecked
  object (runtime 1), the cache drops it at once at limit 0, and the new
  `opal_rtmb(x)` rebuilds and checks it again (runtime 2). Counted with a
  counter on `.opal_obj_make_runtime()`, same read file: limit 0 gives 2 on
  7ef9b03 and 1 on e65534a; the default limit gives 1 and 1 after
  `opal_clear_cache()`, and 0 and 0 when the runtime is cached. Only the
  uncached limit-0 case pays; `rebuild = TRUE` is an explicit request for a
  rebuild. **Verified.** Optional: call `opal_rtmb(x)` only when
  `opal_build()` skipped (e.g. `if (.opal_cache_checked(...)) ...`), or ignore.
* **N2. The new "one slot per fit" comment in `R/opal-cache.R:15-21` still
  says a fit takes one slot, and the cache `order` of a legacy
  `opal_from_fit()` / `update_opal_fit()` still holds two.** That is as
  documented in the same comment, so only a pointer: nothing to fix. (Listed
  so the count of two nits is explicit: the second is N1's remark that the PR
  text's "one rebuild fewer" for multistart is within timing noise, as the
  worker's table says: 211.1/217.3/216.9 s vs 231.4/216.3/208.6 s. The claim
  in the PR draft is about rebuilds, which the test shows for `opal_build()`,
  not about time.)

## What I checked

1. **The diff fixes SF1, N1, N2.**
   * SF1: `opal_attach_fit()` drops the `fit:` entry its legacy-constructor
     call cached (`R/opal-lifecycle.R:130-132`). With limits 1, 2 and 4 the
     eviction outcome is the same as if the dead entry had never been stored
     (put of the dead entry evicts at most the entry that the fitted `obj:`
     put would evict anyway). At limit 0 both caches stay empty (probe).
     A re-attach on a read fit leaves `fit:` empty and one `obj:` entry
     (probe). Verified.
   * N1: a fit is recorded as checked in `opal_attach_fit()` (after the
     point is verified) and in `opal_rtmb()` whenever it ran the checks
     (`recheck`). `opal_build()` of such a fit makes 0 runtimes; `opal_rtmb()`
     of it makes 1 and gives `fit$fit$last_par_best`; `opal_read(rebuild =
     TRUE)` still rebuilds (test, and probe: 1 after a clear, 0 when cached).
     Verified.
   * N2: the sentence in `opal_clear_cache()` and the Rd now match
     `R/opal-object.R:787-792` (fixed-effect object: one more evaluation in
     `opal_rtmb()`; random effects: not checked again; a stored fit's runtime
     is rebuilt and compared). Verified by reading.
2. **Callers.** Grepped `R/` for `opal_attach_fit`, `.opal_cache_drop`,
   `.opal_cache_record_checked`, `.opal_cache_checked`, `opal_build`,
   `opal_rtmb` and the legacy constructor's cache call
   (`.opal_cache_runtime_object`, `R/opal-fit.R:415, 781, 1064, 1170`).
   * Callers of `opal_attach_fit()`: `R/opal-lifecycle.R:419`
     (`.opal_optimise_attach`) and `R/opal-sensitivity.R:69` (candidates);
     both use the returned fit only. Fine.
   * The exported legacy constructor is unchanged and still caches. Probe: a
     direct `opal_fit(data =, obj =, opt =)` leaves one `fit:` entry and two
     order keys (the built `obj:` and the `fit:`). Verified.
   * Not skipping a check it should not (probes, `NOT_CRAN=true`):
     a fit read from disk after `opal_clear_cache()` is verified by its first
     `opal_build()` (1 runtime made, the second `opal_build()` makes 0; the
     read itself makes none); a fit with `last_par_best` or `opt$objective`
     changed, or with changed data, errors with "Model state was modified
     directly" in `validate_opal_obj()` before the checked record is read, so
     the record is keyed by an identity that covers the data and the fit.
     `opal_read(rebuild = TRUE)` rebuilds as before (N1 above for limit 0).
     The checked record is global, never persisted and cleared by
     `opal_clear_cache()`; forked workers get a copy (as before).
   * `.opal_refit_runtime()` precondition ("`opal_build(x)` checked the
     start"): for a fitted object built from the record, the fit was verified
     in this session, and the refit runtime is built from the unfitted copy,
     so nothing in it depends on the skipped warm-up. Reading only.
   * `opal_rtmb()` now records fitted objects as checked also with
     `fresh = TRUE` (report, residuals, validation call it): the runtime was
     built and compared with the stored fit, so the record is true.
3. **New tests fail with the fix reverted** (my own reverts, each on a
   separate worktree of 7ef9b03, file `test-runtime-cache.R`):
   * drop of the `.opal_cache_drop()` line: "a fit takes one cache slot"
     fails (3 expectations), the rest pass;
   * both `.opal_cache_record_checked()` additions removed
     (`opal_attach_fit()` and `opal_rtmb()` back to `unfitted && recheck`):
     "opal_build() of a fit verified in this session does not rebuild it"
     fails (1 expectation);
   * only the `opal_rtmb(x)` line in `opal_read()` removed: the same test
     fails (1 expectation, the `rebuild = TRUE` one).
4. **Test run.** `test-runtime-cache.R` on 7ef9b03: 9 tests, 0 failures,
   0 errors, 0 skips (5 + 4 + 6 + 2 + 13 + 2 + 5 + 4 + 6 = 47 expectations).
   Not run: full suite, R CMD check (as asked). The worker reports 10359
   passes for the full suite.
5. **PR text.** `pr-draft.md` (eb9faab) against the worker's `notes.md`:
   * "peaks at 2.8 GB with four random-effect runtimes kept": notes give
     2816 MB at the profile step (4 slots), and say the peak rose from 2.3 to
     2.8 GB (reviewer's variant F: about 2.9 GB). Matches.
   * "3.6 GB with a limit of 8, measured before that fix": notes 3609 MB
     (refits). Matches, and labelled as pre-fix.
   * The table's limit-4 column (RE fit 1540, profile 2816, multistart 2642,
     refits 2087) equals the notes' re-measurement; the limit-8 column
     (3388 / 2666 / 3609) equals the earlier 8d33945 measurements and is
     pre-fix; the prose says so for the 3.6 GB only. A reader could take the
     limit-8 column as post-fix. Wording only.
   * "default limit of 4": in the NEWS text and in the open question; both
     say 4; the code default is `4L`. Matches. The repository has no NEWS.md
     change in the diff (the NEWS text lives in the draft), as before.
   * "within run-to-run noise (about 10%)": the multistart table of the notes
     has +9.6% (231.4 vs 211.1 s) in run 1 and -0.5% / -3.8% in runs 2 and 3.
     Consistent.
   * "10359 passes": matches the notes for 7ef9b03.
