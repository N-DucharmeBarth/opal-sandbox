# Review: Copilot fix for PR 286 (#279), `tmp-279-copilot-fixes` 3f1fc4a

Reviewer session, 2026-12-15. One commit, 3f1fc4a, on 574dcf8 (the PR head,
which sits on upstream `dev` 6e7878b). Files: `R/opal-fit.R` (the remedy's
signature), `R/opal-io.R` (`opal_read()`'s recovery example) and
`tests/testthat/test-makeadfun-args-reserved.R`. The review is based on R
4.6.2 with opal installed from 3f1fc4a and from 574dcf8 in separate
libraries. Scripts: `cases.R` (combination matrix) and `runt.R`/`runt2.R`
(test files against either library). They are not committed. Their logic is
summarised below.

**Counts: blocking 0, should-fix 1, nit 2, design questions 0.**

The Copilot comment is answered for every combination it describes: an
abbreviation that resolves only beside an exact entry is now renamed before
that entry is dropped. One related case is still open (S1). In that case, a
name that matched no formal while the unsupported entry was present matches
the dropped formal once the entry is gone. That case already fails on
574dcf8, so this commit does not cause it. It does belong to the class of
problem the comment raises.

## Should-fix

### S1. Names that went to `...` can match the dropped formal after the drop, so recovery fails (verified; also on 574dcf8)

`R/opal-io.R:136-155` with `.opal_makeadfun_resolve_names()`
(`R/opal-fit.R:1478-1492`).

The resolver removes supplied exact names from the open formals. So beside
`intern = TRUE`, the name `inter` matches nothing, goes to `...` and is not
checked. The same holds for `integ` beside `integrate` and `AD` beside
`ADreport`. RTMB passes `...` on to `TMB::MakeADFun()`, together with
explicit `intern = FALSE` and `integrate = NULL`, so in the saved object
these entries were inert. The example drops the exact entry. In `opal_obj()`
the leftover name then partially matches the formal that is now free, and
the check rejects it again.

| saved `makeadfun_args` | 3f1fc4a | 574dcf8 |
| --- | --- | --- |
| `list(intern = TRUE, inter = TRUE)` | example fails: cannot set inter (intern) | same |
| `list(integrate = 1, integ = 2)` | example fails: cannot set integ (integrate) | same |
| `list(ADreport = TRUE, AD = TRUE)` | example fails: cannot set AD (ADreport) | same |
| `list(intern = TRUE, inter = FALSE)` | recovers, but `inter` is now `intern = FALSE` (inert value) | same |

Such files are rare: they need two spellings of one argument. But the
comment's point is that the example must work once the entry is dropped, and
this is the mirror case of the one fixed. The fix is one more drop in the
same remedy. An entry is also dropped when it meets both conditions below:

* its resolved name is not a `MakeADFun` formal, so it went to `...`;
* it is a prefix of a dropped formal (`startsWith(resolved[unsupported], name)`).

Dropping it keeps what the saved object did: the entry was inert there and is
gone afterwards. Example: `args[["inter"]] <- NULL`. The other option is to
flag such a name in `.opal_check_makeadfun_args()` itself, but that changes
the #265 messages elsewhere, so the remedy-only change is smaller. A test
case such as `list(intern = TRUE, inter = TRUE)` should run the example
verbatim.

If the orchestrator considers this out of scope for the comment, record it
as a known limitation in `notes.md` instead. Either way it is not a
regression.

## Nits

### N1. A name containing `"` or `\` now breaks the example when a rename is emitted (verified)

`R/opal-io.R:142-144`. The rename line pastes every resolved name between
double quotes. Names that matched no formal are pasted as supplied. Before
this commit only formal names were pasted, which is why review-final could
call the quoting safe. Example: `list(intern = TRUE, int = NULL, `a"b` = 1)`
gives `names(args) <- c("intern", "integrate", "a"b");`, which does not parse.
At 574dcf8 the same file failed differently, on the ambiguous name `int`.
Fix: `encodeString(resolved, quote = "\"")` (or `deparse()`) in place of the
hand-made quoting. The dropped names come from
`.opal_makeadfun_unsupported_args`, so they are safe as they are.

### N2. The rename line also appears when it is not needed (cosmetic)

Example: `list(ADr = TRUE)` gives `names(args) <- c("ADreport");` before the
drop, which is harmless. Emitting the rename only when at least one entry is
left after the drop would shorten those messages. No change is needed.

## Part A: combination matrix (verified, `opal_read()` on hand-written old files, example from the message run verbatim)

| saved `makeadfun_args` | 574dcf8 | 3f1fc4a |
| --- | --- | --- |
| `intern = TRUE, int = NULL` (the comment) | fails, `int` ambiguous | recovers `list(integrate = NULL)` |
| `int = NULL, intern = TRUE` (order reversed) | fails | recovers `list(integrate = NULL)` |
| `intern = TRUE, i = NULL` | fails | recovers |
| `intern = TRUE, int = NULL, pro = NULL, ADr = FALSE` (several abbreviations) | fails | recovers `integrate = NULL, profile = NULL, ADreport = FALSE` |
| `intern = TRUE, int = NULL, ridge = TRUE` | fails | recovers `integrate = NULL, ridge.correct = TRUE` |
| `intern = TRUE, int = NULL, foo = 1` (no-match name beside an abbreviation) | fails | recovers |
| `intern = TRUE` | recovers | recovers, no rename line |
| `ADr = TRUE` (forbidden name abbreviated) | recovers | recovers (N2) |
| `intern = TRUE, inte = 1` (two forbidden, one abbreviated) | recovers | recovers |
| `intern = TRUE, foo = 1` | recovers | recovers |
| `intern = TRUE, sil = TRUE` (abbreviation of a core argument goes to `...`) | recovers | recovers |
| `inte = TRUE` (ambiguous already in the saved list) | ambiguous-name error, no example | same: the resolver errors before any remedy |
| `in. = 1` (matches nothing) | reads | reads |
| `intern = TRUE, 5` (unnamed entry) | example fails: names must be non-empty | same. Such an object was already invalid (`validate_opal_obj()` requires unique non-empty names), so no example can fix it |
| `inter`/`integ`/`AD` beside the exact name | fails | fails (S1) |
| a name with `"` plus an abbreviation | fails (ambiguous) | fails to parse (N1) |

Two more saved lists cannot be recovered and are left as they are:

* duplicate names;
* two abbreviations of one formal, which would be duplicates after the
  rename.

Neither could ever have reached `MakeADFun()`: both give "formal argument
matched by multiple actual arguments". The named-list check also rejects
duplicates.

* **Model configuration and metadata kept**: the `opal_obj()` call in the
  example is unchanged (`model = y$configuration$model`,
  `metadata = y$provenance$metadata`, `phases`, `bounds`, `control`). The
  existing verbatim test (unbuilt `baseline` object with `metadata = list(run = "A")`)
  still passes.
* **#265 errors elsewhere unchanged**: the default remedy branch
  (`remedy = NULL`) in `.opal_check_makeadfun_args()` is untouched, and the
  new remedy is used only by `opal_read()`. `opal_obj()`, `validate_opal_obj()`
  and `opal_fit()` still end the message with "Rebuild the object without
  it/them." The test's last expectation checks this, and the matrix's
  failure messages confirm it. The core-argument and ambiguous-name errors
  are untouched.
* **The new test fails on 574dcf8**: `test-makeadfun-args-reserved.R` from
  3f1fc4a against the 574dcf8 library gives 1 failure plus 1 error in the
  #279 `opal_read()` test (12 passes, against 16 on 3f1fc4a). The other 9
  tests pass on both.

## Part B: general review (five areas)

1. **Bugs**: S1 and N1 above. `supplied` and `resolved` are unnamed
   character vectors of equal length (`vapply(..., USE.NAMES = FALSE)`), so
   `identical()` is a sound test for "something was abbreviated". A list with
   no names gives zero-length vectors and nothing unsupported. NA names pass
   through as the string `"NA"` in the rename. That is pathological, and the
   named-list check would not reject them.
2. **Consistency**: the remedy contract comment (`R/opal-fit.R:1494-1497`)
   matches the new call `remedy(supplied, resolved, unsupported)`. It has one
   caller (`R/opal-io.R:136`). The message's wording and number agreement
   (entry/entries) are unchanged, and the drop now uses full names like the
   rest of the example.
3. **Downstream**: `.opal_check_makeadfun_args()` and the remedy are
   internal. There are no other `remedy` callers in `R/`, vignettes, `dev/`
   or `data-raw/`. The saved-object format, checksums and identity are
   untouched (read path only). No roxygen, Rd or NEWS change is needed: the
   pr-draft's NEWS line, which says the error "names how to recover", still
   holds.
4. **Test integrity**: the new block reuses the test's `file` (already
   `on.exit(unlink())`) and evaluates in a fresh `new.env()`. It sets no
   options, environment variables or RNG state and writes no files in the
   tree. No expectations were removed or loosened, and the test fails when
   the fix is reverted (above). The other test files that call `opal_read()`
   or use `makeadfun_args` give the same results on both libraries:
   the same erroring tests on both libraries in `test-assessment-tools.R` (1) and
   `test-hessian-pd.R` (5), and zero in the other seven files. That points to
   this reviewer's ad-hoc runner (`test_file()` on the installed package, not
   `devtools::test()`), not to the commit; the worker's full suite was clean.
   None of those tests reaches `opal_read()`'s remedy.
5. **Forward compatibility and design (DESIGN.md §2, 6-8)**: this changes an
   error message only, with no model structure, partition or option. No
   design questions.

## Suggested action

Fix S1 and N1 in the remedy, with one test case each. Both are small and
confined to `opal_read()`'s remedy. Or accept 3f1fc4a as the answer to the
comment and record S1 in `notes.md` as a pre-existing limitation. N2 is
optional.
