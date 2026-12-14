# #244 verbs: review of the review-2 fixes (cf7ae9d)

Fork branch `tmp-244-review2-fixes` at cf7ae9d, one commit on 1027fe3
(`244-verbs` head). It answers `review-copilot-fix.md` (S1-S3, N1-N5,
DQ1-DQ2). Records read: `CLAUDE.md`, `opal-patches/ORCHESTRATION.md` (incl.
§3a and the reviewer prompt), the brief, `review.md`, `review-copilot-fix.md`,
worker notes and pr-draft (sandbox `claude/opal-milestone-1-244-verbs` @
ebd1efc), CONFIG-SPEC §5.3, §6.2, §9.3, §9.5 at cf7ae9d.

Environment: R 4.6.2 from `shared/setup/install-r-opal.sh`, opal loaded
with `pkgload::load_all()` from cf7ae9d and from a 1027fe3 worktree.

**Counts: 0 blocking, 0 should-fix, 4 nits, 0 design questions.**

## A. Findings of review 2

`test-opal-verbs.R` at cf7ae9d: 41 tests, 210 expectations, 0 failures.
The same file against 1027fe3's code: 8 tests fail. Those are the six new
or changed tests (S1, S2, N1, N2/N3, N8 with its new `expect_no_message()`,
and fixed-length selectivity) plus the two changed origin expectations
(form() direct edit, S4 double Richards). The N3 seasonal pairing test
passes on 1027fe3, as the notes say: it covers behaviour 1027fe3 already
had, and it is there to kill mutants.

| # | Fix at cf7ae9d | Verdict |
|---|---|---|
| S1 | `vary(by_mirror())` calls `.opal_stage1a_one_component()` | Fixed. Both orders are tested, with a direct-edit `identical()` for one. Mutant (call removed) killed. Probes: mirroring a `"none"` version leaves the target's other component alone; a shared active other component still gives the target its own `"none"` version |
| S2 | growth reset keeps an existing form row that has no default (origin `"user"`, like the `keep` rows) and names it in the message | Fixed. Mutant (kept branch removed) killed. Probe: the review-2 example keeps `growth_t50` = 4, still says `growth_rmax` is needed, and `opal_config()` re-validation passes |
| S3 | §9.5 `stage_selectivity_form` (fixed length selectivity, stage 5), and a note for #243 in the worker notes | Fixed. The orchestrator must carry the note into #243's brief |
| N1 | `done` set: a version already set in this call is skipped | Fixed. Probe: `target = NULL` over a mirror gives one shared message and one reset message. Each of the two lines survives alone as a mutant, because they overlap (nit N2 below); with both removed, the N1 test fails |
| N2 | reset message only when rows are reset; §9.3 condition and texts aligned | Fixed, with a gap in the text (nit N3). Mutants: selectivity `nrow(old)` guard killed; growth guard survives (nit N2) |
| N3 | tests for the three surviving mutants | All three now killed: same-name branch, global cessation, reset message for every quantity (in both its forms) |
| N4 | pr-draft refreshed | Done. It covers bounds, fixed forms, reset scope, the mirror rule, `partition()` and the counts |
| N5 | comment on `.opal_selectivity_forms` | Done |
| DQ1 | `?form` paragraph on ending a mirror first | Done |
| DQ2 | one helper, `.opal_stage1a_one_component()`, for `form()` and `vary()` | Done. Its comment names stage 5 and the setup check |

**The origin change (worker's question).** `.opal_switch_off()` now skips
a version that is already `"none"`, so three expectations keep that
version's origin `"default"`. This is correct, not a weakened assertion:
- §6.2 says "every row a verb writes or changes gets origin `"user"`", and
  §5.3 says origin records who wrote the row.
- 1027fe3 rewrote the untouched `"none"` row (same form, same basis, no
  parameter rows). That changed nothing except origin, so `"user"` there
  claimed a write that did not happen.
- A direct edit that changes the length form would not touch the age row,
  so the new expectation is the faithful direct edit.
- The tests still compare whole configurations with `identical()`: no
  expectation was removed or loosened.
- Mutant "skip removed" fails exactly those three tests.

## Nits

* **N1 (test gap).** In `R/opal-verbs-form.R`,
  `.opal_stage1a_one_component()`, the guard `any(forms != "none")`
  survives as a mutant (replaced by `TRUE`). Without the guard, a form of
  `"none"`, or a mirror of a `"none"` version, would also switch off the
  other component. Example: `form(a, "selectivity_length", "ll", "none")`
  with `ll` age logistic would leave `ll` with no selectivity, and no test
  would catch it. Verified: the correct behaviour holds (probe P1 keeps
  `ll` age logistic). Add `expect_identical()` on that call.
* **N2 (test gaps).**
  - The growth reset guard `reset && length(c(derived, kept))` survives as
    a mutant: no test has a growth reset where every form row is missing.
  - The N1 lines `all(versions %in% done)` and `setdiff(versions, done)`
    each survive alone, because the partial overlap (a target whose
    versions are partly set already) is untested.
  - Both are cosmetic paths; one small test each would pin them.
* **N3 (spec text).** CONFIG-SPEC §9.3 `verb_form_reset` lists two texts.
  The code has a third, for growth with nothing derived and rows kept:
  "...; no row has a default to reset; {parameters}, without a default,
  are kept". It is reachable, for example a growth-variability `"sd"`
  reset with no matching growth version. Add it to §9.3, or word the
  growth text with optional parts.
* **N4 (doc, pre-existing).** `?form` (`R/opal-verbs-form.R:95-96`) lists
  "fixed selectivity" among the forms the engine does not run yet. Fixed
  *age* selectivity maps to `sel_fa_external` (§9.4); since §9.5 now names
  only the length component, say "fixed length selectivity".

## B. General review of cf7ae9d (five areas)

1. **Bugs.** No bugs found. Probes, all correct:
   - `form(..., "none")` with the other component active.
   - A mirror of a `"none"` version.
   - `target = NULL` over a mirror.
   - A growth reset with and without a user `growth_t50`.
   - A mirror chain after `form()`, where the shared active age version
     gives `ps` its own `"none"` version and `ll` is set in place.

   Kept rows are not duplicated: `keep` excludes every form-specific
   parameter, and only the new form's are re-added.
2. **Consistency.**
   - `form()` and `vary(by_mirror())` now share one helper.
   - Reset-message wording matches §9.3, except nit N3.
   - Kept rows take origin `"user"`, as the `keep` rows already did. This
     is consistent within `.opal_form_defaults()`; the "unchanged rows keep
     their origin" choice in `.opal_switch_off()` applies to whole versions
     the verb does not touch.
3. **Downstream.**
   - Nothing outside the verb files calls the changed helpers (grep of
     `R/`, `dev/`).
   - `test-config-parameters.R` (10) and `test-opal-config.R` (28) pass.
   - `roxygenise()` changes nothing, so the Rd files are in sync.
   - No engine, fit, contract, checksum, `opal_globals()` or harness
     change.
   - #243 needs the §9.5 `stage_selectivity_form` row: setup must not
     silently drop `selectivity_at_length` (registry `engine = NA`).
4. **Test integrity.**
   - Every new or changed test fails on 1027fe3 (listed above).
   - The three origin expectations are justified (section A).
   - No `skip_*()`, options, environment variables, RNG or files.
   - `withCallingHandlers()` muffles only the named message classes, and
     each test asserts the class it expects.
   - Mutants: 12 run. 9 were killed. 3 survived, all minor: nits N1 and N2
     (the two N1 lines survive singly; together they are killed).
5. **Forward compatibility and design.** The stage-1a rule now sits in one
   helper, so dropping it at stage 5 is one edit (with setup's
   `stage_versions` check). No hard-coded single sex, area or season in the
   new code. No new design questions.

Not rerun: full `R CMD check`. The worker reports the same two pre-existing
NOTEs. This commit changes only verb code, tests, two Rd files and the
spec.
