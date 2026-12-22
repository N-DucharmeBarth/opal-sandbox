# Review: second fix for PR 286 (#279), `tmp-279-copilot-fixes` 86fafbb

Reviewer session, 2026-12-15. One commit, 86fafbb, on 3f1fc4a, which sits on
574dcf8 (the PR head). It answers `review-copilot-fix.md` (S1, N1, N2;
sandbox branch `claude/opal-0.2.2-maintenance-279-review3`). Files:
`R/opal-io.R` (`opal_read()`'s remedy) and
`tests/testthat/test-makeadfun-args-reserved.R`. Setup: R 4.6.2, RTMB 2.0,
TMB 1.9.25, with opal installed from 86fafbb and from 3f1fc4a in separate
libraries. Scripts, not committed: `cases.R` (combination matrix, runs the
message's example verbatim, then `opal_build()`) and `runt.R`
(`testthat::test_file()` on the installed package, helpers sourced).

**Counts: blocking 0, should-fix 0, nit 3, design questions 0.**

S1, N1 and N2 are fully answered. None of the further combinations below
breaks the example. The nits concern message wording and readability only.

## Nits

### N1. An empty name is now listed as an entry to drop, with a no-op line (verified, cosmetic)

`R/opal-io.R:147-148`. `startsWith(x, "")` is always `TRUE`, so an empty
name (`""`) counts as a prefix of every dropped formal and joins `drop`. For
`list(intern = TRUE, 5)` the message now says "drop the entries" and the
example contains `args[[""]] <- NULL;`. That line changes nothing, and
`opal_obj()` then fails with "`makeadfun_args` must have non-empty, unique
names". 3f1fc4a fails at the same point, and such an object never passed
`validate_opal_obj()`, so this is not a regression. Fix if wanted: add
`nzchar(resolved) &` to the condition (NA names already drop out, because
`which()` ignores `NA`).

### N2. The message does not say why the extra entries are dropped (wording)

For `list(intern = TRUE, inter = TRUE)` the message says "cannot set intern"
and then "drop the entries", and the example drops both `intern` and
`inter`. A reader can see from the example which entries go, but not that
`inter` had no effect in the saved object. A short clause such as
"(and entries that had no effect but would match it once it is gone)" would
explain it. Optional.

### N3. A local `quote` shadows `base::quote`, and the formals lookup repeats the resolver's (readability)

`R/opal-io.R:145-149`. The local function `quote` is harmless here but
reads as `base::quote()`, so a name such as `q` or `dq` would be clearer.
The two lines that take `MakeADFun`'s formals before `...` repeat
`.opal_makeadfun_resolve_names()` (`R/opal-fit.R:1479-1480`). A small
shared helper would keep the two in step. Optional.

## Part A: S1, N1 and N2 answered (verified)

Each saved list below was written as `opal_save()` would have written it
(identity resealed). The example from the message was run verbatim and the
result built with `opal_build()`.

| saved `makeadfun_args` | 86fafbb | 3f1fc4a |
| --- | --- | --- |
| `intern = TRUE, inter = TRUE` (S1) | recovers `list()` | fails: cannot set inter (intern) |
| `intern = TRUE, inter = FALSE` (S1) | recovers `list()` | recovers, keeps `inter = FALSE` |
| `integrate = 1, integ = 2` (S1) | recovers `list()` | fails |
| `ADreport = TRUE, AD = TRUE` (S1) | recovers `list()` | fails |
| `intern = TRUE, integrate = NULL, int = 5` (prefix of a dropped formal and of a kept exact one) | recovers `list(integrate = NULL)` | fails: cannot set int (intern) |
| `intern = TRUE, integrate = NULL, i = 5` | recovers `list(integrate = NULL)` | fails |
| `intern = TRUE, integrate = 1, inte = 5` (prefix of two dropped formals) | recovers `list()` | fails: ambiguous `inte` |
| `intern = TRUE, integrate = NULL, inte = FALSE` | recovers `list(integrate = NULL)` (inert `inte` dropped) | recovers, keeps `inte` |
| `intern = TRUE, inter = TRUE, int = NULL` (inert name plus rename) | recovers `list(integrate = NULL)` | fails |
| `profile = 1, p = 2` (`p` also a prefix of the core `parameters`) | recovers `list()` | fails |
| `profile = 1, pr = 2, ADreport = TRUE, AD = 1` (several partial names, two formals) | recovers `list()` | fails |
| `intern = TRUE, in = NULL` (`in` resolves to integrate, a kept formal) | recovers `list(integrate = NULL)` | same |
| `integrate = 1, i = FALSE` (`i` resolves to intern) | recovers `list(intern = FALSE)` | same |
| `intern = TRUE, int = NULL, "a\"b" = FALSE` (N1) | recovers `integrate = NULL, "a\"b" = FALSE` | fails to parse |
| `intern = TRUE, "a\\b" = FALSE` (N1, backslash) | recovers | recovers |
| `intern = TRUE, int = NULL, "é" = 1` (non-ASCII) | recovers | recovers |
| `ADr = TRUE` (N2) | recovers, no rename line (`args[["ADr"]] <- NULL`) | recovers, rename line |
| `ADr = TRUE, A = 1` (two abbreviations of one formal) | recovers `list()` | recovers |
| `intern = TRUE` | recovers, no rename line | same |
| `intern = TRUE, 5` / `intern = TRUE, int = NULL, 5` (empty name) | fails: non-empty names (N1 above) | same failure |
| `inte = TRUE` / `pro = 1, ADr = TRUE, int = NULL, i.x = 1` (ambiguous in the saved list) | ambiguous-name error, no example | same |
| `intern = TRUE, ridge.correct = TRUE, ri = 1` | example runs; build fails | same |

The last row's build failure comes from the test fixture, not the remedy:
`list(ridge.correct = TRUE)` alone fails `opal_build()` on
`small_opal_object()` with the same error. A name that is a prefix of a kept
formal supplied exactly (`ri` beside `ridge.correct`) is not dropped, which
is correct: it goes to `...` before and after the drop.

**Why the extra drop is sound.** After the drop, the formals that become
free are exactly the dropped ones. The kept abbreviations are renamed to
full names, so they cannot change resolution. A name that went to `...` can
therefore change meaning only by matching a dropped formal, which is the
rule's condition. If such a name were a prefix of two newly free formals, it
would be ambiguous, so dropping it is needed in that case too. In the saved
object these names were passed through RTMB's `TMBArgs` to
`TMB::MakeADFun()`, after explicit `intern = FALSE` and `integrate = NULL`
(RTMB 2.0's `MakeADFun` body). There they were either inert or, like `i`
(a prefix of TMB's `inner.method` and `inner.control`), already broken.
Dropping them never removes a working setting.

* **Each new test fails on 3f1fc4a.** With the test file from 86fafbb, the
  #279 `opal_read()` test passes on the 86fafbb library (35 expectations)
  and errors on the 3f1fc4a library at the first new case (16 expectations
  before it). The matrix shows that each later new assertion would also fail
  on 3f1fc4a: `inter = FALSE` keeps an entry, `integ` and `AD` fail, the
  double-quote name does not parse, and `ADr` alone emits the rename line.
  The other 9 tests in the file pass on both libraries.
* **Model configuration and metadata kept.** The unbuilt `baseline` object
  with `metadata = list(run = "A")`, saved with
  `list(intern = TRUE, inter = TRUE, AD = 1)`, recovers by the verbatim
  example as model `baseline`, run `A`, no `makeadfun_args`, and builds. The
  `opal_obj()` part of the example is unchanged. The existing verbatim test
  still passes.

## Part B: general review (five areas)

1. **Bugs.** None beyond N1. `drop` holds indices: `union()` of the
   unsupported positions and a `which()` over a named logical vector, and
   names on the indices do no harm. `[[<-` matches exactly, so
   `args[["inter"]] <- NULL` cannot remove `intern`. When no rename is
   emitted, dropping by supplied name is correct: either nothing was
   abbreviated, or everything is dropped. When a rename is emitted, the drop
   uses the full names, matching the rename. NA names drop out of
   `which()`. A list with no names gives zero-length vectors and never
   reaches the remedy.
2. **Consistency.** The remedy contract (`R/opal-fit.R:1494-1497`) is
   unchanged and has one caller (`R/opal-io.R:136`; grep of `R/`, `dev/`,
   vignettes). Number agreement now follows `drop`, the entries the example
   removes, which matches the example. The error's first sentence still
   names only the unsupported entries (see N2).
3. **Downstream.** Read path only, and only when the error is raised.
   Saved-object format, checksums and identity are untouched. No roxygen,
   Rd, NEWS or pkgdown change is needed: the pr-draft's NEWS line ("names
   how to recover") still holds. Other test files that use `opal_read()` or
   `makeadfun_args` give the same results with both libraries.
   `test-hessian-pd.R` errors on both because `local_mocked_bindings()`
   needs pkgload, which this runner does not use, and a few tests skip. Both
   are runner artefacts, not caused by the commit.
4. **Test integrity.** The new block reuses the test's `file`, which already
   has `on.exit(unlink())`. It evaluates in fresh environments, sets no
   options, environment variables or RNG state, and writes nothing into the
   package tree. No expectation was removed or loosened, and none is
   skipped. It fails on 3f1fc4a (Part A).
5. **Forward compatibility and design (DESIGN.md §2, 6-8).** This changes an
   error message only. It adds no model structure, partition or option, and
   raises no design questions.

## Suggested action

Accept 86fafbb as the answer to the comment and to the previous review. N1
to N3 are optional; N1 is a one-token change (`nzchar(resolved) &`) if the
branch is touched again.
