# #379 worker notes

Fork branch `tmp-379-review-fixes` (on `379-silent-changes` 8c6d7bfc), base `upstream/dev` b2fa93c0.
Rulings: `design-accepted.md`, 1 to 31. Review: `review.md`.

## Where the code is
`R/opal-silent-changes.R` holds the rules and messages; small hooks in `init_from()`,
`parameter_values()`, `initial_state()`, `recruitment()`, `opal_setup()` and `opal_build()`.

## At the rebase on #297 (ruling 30, S7)
`.opal_selectivity_slots` is removed by #297. It is read in `.opal_init_lost()` and in
`.opal_verb_move_priors()` (slot names). Use `.opal_form_slots(quantity, form)`, which needs the
fleet's active selectivity quantity, and add a test with missing selectivity rows. With #348 the
slot names of age selectivity change; the messages take whatever the table gives.

## Smallest readings taken
* Ruling 39 (replaces 26): added recruitment rows are 1; only matched deviations get 0. Where
  only some rows are missing, none are added and the setup message names them.
* `recruitment()` needed no change for 26: it writes the adjustment rows with the deviations.
* Rulings 22 and 32: the list message appears when an adjustment changes, not for every list.
* Ruling 32: "changed in the call" is compared exactly. An estimated deviation that the fit left
  at exactly 0 (the last, uninformed recruitment step) and was 0 in `cfg` keeps `cfg`'s b.
* Ruling 41 (unused slots by slot) is left to the rebase on #297, as S7.
* Ruling 28: a list still names only dispersion values other than 0 (theta 1 is silent).
* Ruling 20: the printed call uses `get_parameters(data, "baseline")`, not `get_parameters(data)`.
  Supplied `bounds` are not in the call; the message says to add them.

## Open
* An import that stores b = 0 for an estimated deviation (opakapaka 1, IO yellowfin 3): fixing
  it at 0 and then giving a value sets b = 1, where `dev` keeps 0 (rulings 17, 25).
* The b of estimated deviations is not taken from a fit (#373).

## Verification
See `pr-draft.md` for what changes. Comparison with `dev` by script (objective, gradient,
parameters; default priors of B0 and catchability removed on both sides): equal for deviations
fixed at other values, freed deviations, initial F, catchability and the four bundled imports with
their own lists; differs only where deviations are fixed at 0. `opal_baseline` with recruitment
deviations fixed at 0 is not finite on `dev` and finite here.

At the head f3997fe8:
* Whole suite, `NOT_CRAN` and `OPAL_EXTENDED_TESTS=true`, in parallel parts: 127 files, 15440
  pass, 0 fail, 13 skips, 44 warnings (one part was killed for memory at four parts; its 7
  remaining files were run alone).
* `R CMD check --no-manual --ignore-vignettes` (`_R_CHECK_FORCE_SUGGESTS_=false`, quarto R
  package absent): 0 errors, 0 warnings, 2 NOTEs (hidden files; `head`/`tail` not imported, not
  touched here). Its tests, without the variables: 14341 pass, 0 fail, 136 skips.
* `io-yft-new-interface.qmd` and `io-yft-matches-0.2.0.qmd` rendered on `dev` and on the head:
  only the corrected sentence differs.
* Every new test file runs in under 60 s on its own (longest about 53 s).
* Memory cases not repeated (the last run was on 8c6d7bfc).

## Fix check 1 (C1-C4)
Done at ece867d6. 16 affected test files (`NOT_CRAN=true`): 514 pass, 0 fail, 0 skips. Full suite and
`R CMD check` not repeated (counts above are at f3997fe8).

## Gemini review, rulings 32 to 42
Head cf6a33d3 (one commit on ece867d6).
* Whole suite (`NOT_CRAN`, `OPAL_EXTENDED_TESTS=true`, three parallel parts): 123 files, 15503
  pass, 0 fail, 13 skips, 44 warnings (one part was killed for memory; its remaining files were
  run alone).
* Filter `^(silent-changes|spec-379|opal-verbs|opal-setup-catalogue)`, `devtools::test()`:
  ece867d6 515 pass in 247 s; cf6a33d3 568 pass in 118 s.
* Comparison with `dev` by script: unchanged from above. 18 round trips with fitted objects (fit b
  and cfg b each ramp, 0, 1; recruitment and initial ages; deviations fixed): objective equal to
  the fit's (difference 0).
* `R CMD check`, article rendering and memory cases not repeated.

## Rebase on upstream/dev 59bd47ab (#380, #348 and #297 merged)
Head `tmp-379-on-dev` 2c475f9f: code (7d4e7c74), specification tests by the separate author
(337df6c7), review fixes (2c475f9f). `tmp-379-review-fixes` (cf6a33d3) is superseded. The two
earlier commits do not run on their own on this base (they read the removed
`.opal_selectivity_slots`); the head does.

* Conflicts: `dev/CONFIG-SPEC.md` (9.x rows: #348's `estimates_*` rows kept, `init_from_no_rows`
  kept) and `test-opal-setup-catalogue.R` (both entries kept).
* #297: slots and kinds from `.opal_form_slots()`, slot by slot, for the fleet's active
  selectivity quantity. New `test-silent-changes-registry.R` (missing selectivity rows; a
  registered two-slot form). Registry guard tests pass without new exceptions.
* #348: `verb_prior_moved` names age selectivity slots through `.opal_slot_display()` (a50, ...),
  in words and in the printed `priors()` call; tested. #379's rows keep origin "user", which
  `opal_estimates()` now shows.

At 2c475f9f:
* Whole suite (`NOT_CRAN`, `OPAL_EXTENDED_TESTS=true`, three parallel parts): 137 files, 17378
  pass, 0 fail, 13 skips, 44 warnings (one part was killed for memory; its remaining files were
  run alone).
* `R CMD check --no-manual --ignore-vignettes` (`_R_CHECK_FORCE_SUGGESTS_=false`): 0 errors,
  0 warnings, 2 NOTEs (hidden files; R code). Its tests: 15892 pass, 0 fail, 210 skips.
* Memory layer, 12 cases that load, build or set up a model (all R-only cases and the
  `makeadfun` cases), head and dev, one run each: allocation within 0.2%, structural and tape
  sizes identical; peak RSS from -20% to +8.3% (`io_yft_setup`, `io_yft_config` -20%), single runs.
* `io-yft-new-interface.qmd` and `io-yft-matches-0.2.0.qmd` rendered on dev and head: only the
  corrected sentence differs.

## Fix check 2 (F1 to F5), head 5d471bdb
* F1: the map test asks for two `log_k_mult` entries and no subset of the bundled map; the
  Richards and SD check asks that the added names are in the map.
* F2: `init_from_bias_kept` (message only). On fits made with dev: initial zeros with b = 1 and
  recruitment zeros with b = 1 are both named (objective 2.78 and 2.19 above the fit's here).
* F4: three tests; the reviewer's breaks (F1, F4a to c) each fail one now.
* F3, F5: PR text.

### Tests removed or replaced since the first version
Compared by `test_that()` body with 8c6d7bfc (first worker), 355d86d5 (specification tests),
ece867d6 and f3997fe8. Upstream's own changes in `test-opal-verbs.R` are not listed.

| Test | What it caught | What catches it now |
| --- | --- | --- |
| `test-silent-changes.R`: a bundled model with another layout says the map is not used | one message; `opal_baseline_map[intersect()]` keeps 21 selectivity values; bundled layout silent | `-baseline.R` (first test), `-baseline-silent.R`. A user-written `intersect()` map is no longer built |
| `-silent.R`: the bundled baseline layout is silent (removed for ruling 37) | the message raised for the bundled layout | restored in this commit |
| `spec-379-baseline-growth.R`: Richards; SD (2 tests) | the message for those growth options in a built model | `-baseline.R`, Richards and SD (message function, not built); `-baseline-args.R` for what `opal_build()` passes on |
| `spec-379-baseline-supplied.R`: one supplied, the other named; both silent | the same in built models | `-baseline.R`: both supplied silent (built), one supplied (message function). A build with only `map` supplied is no longer made |
| `spec-379-findings-map.R`: the printed call does not estimate the added parameters | K multipliers freed; `par_sel` count; `opal_baseline_map[` not used | `-baseline.R` (F1: lengths, all NA, no `[`), from the object, not a build; the second build's "bounds" message is not repeated |
| `spec-379-findings-map-defaults.R`: a printed call runs without `parameters` | a call naming an object the user lacks | `-baseline-args.R` (built object, evaluated with `data` only) |
| `spec-379-bias-verbs.R`: rows that do not exist are not added | rows added on fixing | expectation reversed by a ruling: `-review.R`, "without bias adjustment rows, fixing at 0 adds them" |
| `spec-379-init-from.R`: theta without rows: named, with a call | list and fitted theta | "theta without rows: a fitted object gets a call, a parameter list none" (ruling: no call for a list) |
| Expectations changed inside tests | | `-review.R` "takes a fitted object's vector": "steps 1-5" to "steps 1-4" (Gemini rulings: a kept zero keeps its b); `-silent-changes.R` setup message runs the printed call, not a typed one; prior test expects a prior instead of skipping |

Other added assertions only: `-review.R` (a prior exists), `spec-379-init-from.R` (24 rows).

Full suite at 5d471bdb, in two parts (NOT_CRAN, OPAL_EXTENDED_TESTS): 139 of 139 files,
17407 pass, 0 fail, 0 errors, 13 skips, 44 warnings. Both parts ran out of memory when run
side by side, and each one's remaining files were then run on their own. R CMD check, the
memory cases and the article renders were not repeated at this head.

## Fix check 3 (G1 to G4), head 3463337b
* G1: `init_from_bias_kept` names deviations "that are 0 in the fit and held at 0 in `cfg`" and
  says the starting objective "can differ" (message, `?init_from`, CONFIG-SPEC). Test on an
  ordinary fit (last recruitment deviation at 0): message, objective equal to the fit's. The
  message is not kept quiet there: knowing the objective is the same needs an evaluation.
* G2: a map given alone is used as given; the printed call without a bundled block. Each of the
  three breaks (lone map treated as not supplied; supplied map replaced; no `intersect()`)
  fails a test.
* G3: where `cfg` has no adjustment rows the message also says what adds them
  (`initial_state(cfg, deviations = TRUE)`, or `parameter_values(cfg,
  "recruitment_deviation", estimate = FALSE)`); both are run in tests. Not covered: a `cfg`
  from which all recruitment deviation rows were removed by hand.
* G4: semicolon added in the PR text.
* Silent-changes, spec-379 and catalogue files pass; documentation regenerated. R CMD check at
  this head (`--no-manual --ignore-vignettes`, `_R_CHECK_FORCE_SUGGESTS_=false`): 0 errors,
  0 warnings, 2 NOTEs; its tests 15930 pass, 0 fail, 212 skips, 44 warnings. The two-part full
  suite, memory cases and article renders were not repeated after 5d471bdb.
