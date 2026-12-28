# Test reconciliation: #297, form registry

Branch `297-form-registry` at ff5fcd28. Spec tests: `test-spec-297-forms.R` and
`helper-spec-297.R` (242264f6), cherry-picked unchanged onto it (fork branch
`tmp-297-reconcile`). No call needed adapting: the spec tests never used
`.opal_sel_slot_kinds()`. No expectation was changed. Linux, R 4.6.2,
`devtools::test(filter = "spec-297|form-registry")`.

**Result.** Worker's 13 tests pass. Spec tests: 59 pass, 1 fails, 0 skip. The
failure is a mistake in the spec test, not in the code. No finding in the code
from any test; no disagreement between the two sets.

## The failing test

S21, "[design 3, issue acceptance] no list of forms outside the registry", reports
`.opal_legacy_growth_codes`.

* **Mistake in the test.** Its list of exceptions names the adapter's growth map
  as it was called at 3c0a5322 (`.opal_legacy_growth_forms`). The branch builds it
  from the registry under a new name: `R/opal-legacy.R:40`,
  `.opal_legacy_growth_codes <- .opal_form_codes("growth")`. Design section 3 asks
  for exactly this ("built from `code`"), and W10 allows the new name.
* It is nothing else: the failure lists only that object, so every other list
  the test looks for is gone.
* Left as it is; not proposed for the PR (W10 covers it).

## Outside the tests

* **Nit, a behaviour change `compare/` does not capture** (found while checking
  the renamed map). `opal_from_legacy()` with a numeric `data$growth_model = 1`
  returned a von Bertalanffy configuration at 3c0a5322 (the old map was indexed by
  position) and now stops with "subscript out of bounds"
  (`R/opal-legacy.R:440`). An unknown name gives that same error at both commits.
  0.2.0's `growth_model` is a name, so this may well be acceptable.
* **Specification gap, not a disagreement.** A new growth form's own parameter is
  not written from the entry's `init`: `form()` asks for it ("needs 'toy_rate'; add
  it as rows of `parameters`"). Design section 1 gives `init` as "start of each
  element when there is no `slots`" and section 2 says when rows are written only
  for counted forms. A toy with `count = 3` does get three rows at `init`. S58
  accepts both. A growth form with a start rule of its own still needs code in
  `.opal_form_defaults()`; worth a line in the PR text or in #299's notes.

## Spec tests (S)

| # | Test | Result | Class and note | Add |
|---|---|---|---|---|
| S1 | [design 2] .opal_form() returns the entry or NULL | pass | duplicate: W2; keep W2 |  |
| S2 | [design 2, CONFIG 7.2] .opal_form_quantities() lists them in registry order | pass | duplicate: W1; keep W1 |  |
| S3 | [design 2, CONFIG 7.2] .opal_form_names() lists every form, or the offered ones | pass | duplicate: W1 and W13; keep them |  |
| S4 | [design 1-2, CONFIG 5.6] .opal_form_target() names what a version_map target is | pass | duplicate: W1; keep W1 |  |
| S5 | [design 2, CONFIG 5.12a] .opal_form_slots() returns the slot table or NULL | pass | duplicate: W3 and W13; keep them (this adds column order and kinds) |  |
| S6 | [CONFIG 5.12a] slot display names of age selectivity | pass | passes, new: age display names; `summary()` A50 text is already covered |  |
| S7 | [CONFIG 5.12, 5.12a] starts, estimated slots and engine bounds of the slots | pass | passes, new: pins starts, default estimates and bounds; W3 checks only that init lies inside | yes |
| S8 | [design 2] .opal_form_count() for named slots, numbers and grids | pass | passes, new: count for named slots, a number and both grids, and a missing setting | yes |
| S9 | [design 2, CONFIG 5.9] .opal_form_count() of a spline counts its knot rows | pass | passes, new: count of a spline from its knot rows | yes |
| S10 | [design 2, CONFIG 9.4] .opal_form_required() is parameters less optional ones | pass | passes, new: required parameters of every built-in form; W7 has one toy only | yes |
| S11 | [design 2-3, CONFIG 5.9, 5.12] .opal_form_parameter() for registry-only names | pass | passes, new: all fields of every registry-only parameter; W2 has `recruitment_share` only | yes |
| S12 | [design 2, CONFIG 7.1] .opal_form_codes() gives the 0.2.0 codes | pass | duplicate: W3; keep W3 |  |
| S13 | [design 1-2] .opal_form_function() gives the named function or NULL | pass | duplicate: W3 and W9; keep them (this names all six engines) |  |
| S14 | [design 2, CONFIG 5.9] start(g) gives 0.2.0's engine slot starts | pass | passes, new: `start(g)` directly; its values are also pinned through `form()` |  |
| S15 | [CONFIG 9.5, 5.12a] stages, titles and ids of the forms this engine does not run | pass | passes, new: stage, title and id of every form | yes |
| S16 | [CONFIG 7.2] the reserved flag marks content form() does not offer | pass | passes, new: `reserved` against what `form()` offers, every form | yes |
| S17 | [CONFIG 5.9] spline forms: option rows, and the knots set the count | pass | passes, new: spline option names and count; W13 checks spline names only |  |
| S18 | [design 1, CONFIG 5.12] parameters, own parameters and default estimates | pass | passes, new: `own` and default estimates of the built-in forms | yes |
| S19 | [design 1, DESIGN invariant 3] the registry is plain data: functions by name | pass | passes, new: registry holds no function (invariant 3) | yes |
| S20 | [design 1, 5] every parameter is known and every named function exists | pass | duplicate: W3; keep W3 (stronger) |  |
| S21 | [design 3, issue acceptance] no list of forms outside the registry | fail | FAILS: mistake in the test (below); W10 is the stronger test, keep W10 |  |
| S22 | [CONFIG 5.12a] form() tables of the parametric forms, started from the data | pass | passes, new: passes; no counterpart in W; behaviour at 3c0a5322 |  |
| S23 | [CONFIG 5.12a] form() defaults without compositions: grid mean and SD | pass | passes, new: passes; no counterpart in W; behaviour at 3c0a5322 |  |
| S24 | [CONFIG 5.12a] form() of age selectivity, and the length component it switches off | pass | passes, new: passes; no counterpart in W; behaviour at 3c0a5322 |  |
| S25 | [CONFIG 7.2] form() tables of fixed and none | pass | passes, new: passes; no counterpart in W; behaviour at 3c0a5322 |  |
| S26 | [CONFIG 9.2, 9.3] form() messages when a setting is missing | pass | passes, new: passes; no counterpart in W; behaviour at 3c0a5322 |  |
| S27 | [CONFIG 9.3] form() errors for unknown, reserved and coded forms | pass | passes, new: passes; no counterpart in W; behaviour at 3c0a5322 |  |
| S28 | [CONFIG 5.12a, 9.3] slot names a form does not have | pass | passes, new: passes; no counterpart in W; behaviour at 3c0a5322 |  |
| S29 | [CONFIG 7.2] form() of growth, growth variability and catchability | pass | passes, new: passes; no counterpart in W; behaviour at 3c0a5322 |  |
| S30 | [design 4, CONFIG 6.1] defaults of a version without rows | pass | passes, new: passes; no counterpart in W; behaviour at 3c0a5322 |  |
| S31 | [CONFIG 9.4] setup: missing and extra selectivity rows | pass | passes, new: passes; no counterpart in W; behaviour at 3c0a5322 |  |
| S32 | [CONFIG 9.4] setup: required parameters and single values | pass | passes, new: passes; no counterpart in W; behaviour at 3c0a5322 |  |
| S33 | [design 3, CONFIG 9.4] setup: equal reference ages, von Bertalanffy and Richards only | pass | passes, new: passes; no counterpart in W; behaviour at 3c0a5322 |  |
| S34 | [CONFIG 9.5] setup: forms this engine does not run | pass | passes, new: passes; no counterpart in W; behaviour at 3c0a5322 |  |
| S35 | [CONFIG 9.4] setup: an integer code lists the registry's forms | pass | passes, new: passes; no counterpart in W; behaviour at 3c0a5322 |  |
| S36 | [CONFIG 5.12a] setup messages on implausible widths, in order | pass | passes, new: passes; no counterpart in W; behaviour at 3c0a5322. Add: the order of the width findings is what moved into `width_checks` | yes |
| S37 | [CONFIG 5.12a] summary() of the parametric forms | pass | passes, new: passes; no counterpart in W; behaviour at 3c0a5322 |  |
| S38 | [design 4] a two-slot form registers for form(), slots and summary() | pass | duplicate: W4; keep W4 (this also checks bounds and priors) |  |
| S39 | [design 4] slot names of a toy form work in the verbs | pass | duplicate: W4; keep W4 (this adds `priors(slot =)` and the unknown-slot text) |  |
| S40 | [design 4] a two-slot form: defaults of a version without rows | pass | passes, new: defaults of a toy version without rows (issue acceptance: defaults) | yes |
| S41 | [design 4, 9.1] setup runs every check on a two-slot form, then the adapter | pass | duplicate: W4; keep W4 (this adds extra row, no rows, negative width) |  |
| S42 | [design 4] a two-slot form at a later stage stops with the stage message | pass | duplicate: W6; keep W6 (this compares the whole text) |  |
| S43 | [design 1] a reserved toy form is content form() does not offer | pass | passes, new: a reserved toy is not offered | yes |
| S44 | [design 4, issue scope] a one-slot form | pass | passes, new: one slot | yes |
| S45 | [issue scope, ENGINE 3.3] an eight-slot form: no limit of six | pass | passes, new: eight slots: nothing limited to six | yes |
| S46 | [design 2, CONFIG 5.9] a toy start(g) and derived() | pass | duplicate: W5; keep W5 (stronger) |  |
| S47 | [design 4] an age-based toy form | pass | passes, new: age-based toy | yes |
| S48 | [design 2, 4] option rows set the number of elements | pass | duplicate: W7; keep W7 |  |
| S49 | [design 2] option rows are counted like value rows; none at all is reported | pass | passes, new: gap in knot indices; knot rows absent | yes |
| S50 | [design 2, 4] option rows out of order | pass | passes, new: option rows out of order | yes |
| S51 | [design 2, 4] two versions with different numbers of knots in one model | pass | passes, new: two versions with different knot counts | yes |
| S52 | [design 2, CONFIG 7.2] resetting and leaving a toy form with option rows | pass | passes, new: reset and leave a toy with option rows | yes |
| S53 | [design 2] options without defaults: no rows, and the message names the option | pass | duplicate: W8; keep W8 |  |
| S54 | [design 1] init and transform of a registry-only parameter | pass | passes, new: `init` and `transform` of a registry-only parameter | yes |
| S55 | [design 2] .opal_form_count() for a number and for a grid name | pass | passes, new: `count` as a number and `"age"` | yes |
| S56 | [design 9.2] both toy engines through .opal_form_function() | pass | duplicate: W9; keep W9 |  |
| S57 | [design 4] two fleets sharing (mirroring) a toy version | pass | passes, new: two fleets sharing a toy version | yes |
| S58 | [design 1-3, 4] a toy growth form: own parameters and required ones | pass | passes, new: toy growth form: own and required parameters, reference-age rule, switching back | yes |
| S59 | [design 4] a toy form of a vector quantity keeps the rows | pass | passes, new: vector toy; weak, little to lose |  |
| S60 | [design 4] the registry is restored after a test | pass | passes, new: checks the helper, not the package |  |

## Worker's tests (W)

| # | Test | Result | Class and note |
|---|---|---|---|
| W1 | the quantities, targets and offered forms are CONFIG-SPEC 7.2's | pass | counterpart S2, S3, S4 (duplicate) |
| W2 | unknown quantities, forms and parameters give NULL | pass | counterpart S1, S11 (duplicate) |
| W3 | every entry is complete and what it names exists | pass | counterpart S5, S12, S13, S20 (duplicate; W3 also checks completeness and slot table ranges) |
| W4 | a new form with slots needs an entry and nothing else, up to the adapter | pass | counterpart S38, S39, S41 (duplicate) |
| W5 | a form's own functions are used where the 0.2.0 forms' are | pass | counterpart S46 (duplicate); **no spec counterpart** for `check` and `width_checks` of a new form (design 9.3 left the signature open) |
| W6 | a form of a later stage stops with its stage message | pass | counterpart S42 (duplicate) |
| W7 | a new form's option rows set its number of values | pass | counterpart S48 (duplicate) |
| W8 | form() names the option a form has no default for | pass | counterpart S53 (duplicate) |
| W9 | engine functions are called with the options of a form that has them | pass | counterpart S56 (duplicate) |
| W10 | no other function or data object lists the forms of a quantity | pass | counterpart S21 (duplicate; W10 is stronger: all quantities, `names()`, formals) |
| W11 | functions that handle selectivity take the number of slots from the registry | pass | **no spec counterpart** (constant 6; design 9.4) |
| W12 | form()'s help names every offered form and every slot | pass | **no spec counterpart** (help page of `form()`) |
| W13 | CONFIG-SPEC 7.2 and 5.12a name the registry's forms and slots | pass | counterpart S3 in part; **no spec counterpart** for the CONFIG-SPEC tables |

Counts, spec tests: 16 duplicate, 43 pass and new, 1 fail.

## Spec tests worth adding to the PR

23 tests: S7, S8, S9, S10, S11, S15, S16, S18, S19, S36, S40, S43, S44, S45, S47, S49, S50, S51, S52, S54, S55, S57, S58. Together 4.4 s (sum of their times in the run above; the
worker's file takes 9.5 s). They need `helper-spec-297.R`. If they are
merged into `test-form-registry.R`, its `toy_two_slot()` and `toy_knots()` can
stand in for `spec297_two_slot()` and `spec297_knots()` (same forms), and the
toy tests should get `skip_on_cran()` like the worker's. S36 adds expectations
from 3c0a5322, so its comment should keep saying so.

The other behaviour tests (S22-S35, S37) are not proposed: the comparison of
9,930 cases already showed no change, and the existing suite covers much of the
same ground.
