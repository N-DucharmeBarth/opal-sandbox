# #336 verb gaps: fix check of Gemini round 3

Reviewer session, 2026-12-18. Fork branch `tmp-336-round3-fixes` at 0eb2f06
(one commit on 9ed13a7). Notes at sandbox cd67d31. Triage list:
`gemini-review-round3.md` on the orchestrator branch.

**Verdict: go.**

## 1. Fixes and mutations

The mutations were run on copies of 0eb2f06 with `pkgload::load_all()`.
Unmutated, `test-verb-gaps.R` has 26 tests and 0 failures.

| Item | Mutation | Failing tests |
| --- | --- | --- |
| B2: recorded map only when no dispersion is unused | guard to `TRUE` | 3: round 3 B2, B1 and F1 |
| B3: fished fleets placed on model steps | back to calendar years in `[min, max]` | 1 (round 3 B3) |
| S1: first row takes the preset default | drop the `dirichlet_multinomial` line | 1 (round 3 S1) |
| S1: dispersion reconciled for every new row | `dist_t` only with a sibling | 1 (round 3 S1) |
| S2: constant clause only with an active prior | `prior_on <- TRUE` | 2 (round 3 S2 and round 2 nits) |
| DQ1a: group named | `grouped <- FALSE` | 1 |
| N3: empty or duplicated names | check off | 1 |
| N3: old `opal_fit` | check off | 1 |
| N3: dims on 1-D elements | check off | 1 |

Gemini's reproductions are the new tests: B2 is opakapaka with
`removal_switch_f = c(0, 0, 1)` and `log_lf_tau` unmapped (fleet 3 is `NA`
in the map and the message fires), and the others are in the table above.

## 2. B3, my own case

`year_start_month = 7`, `dt = 0.25`, model years 2001-2003 (step 1 is
July-September 2000). Each fleet has one positive catch row:

| Fleet | Catch row | `.opal_catch_steps()` | Fished |
| --- | --- | --- | --- |
| a | 2000, July (first step) | step 1 | yes |
| b | 2000, June (before) | none | no |
| c | 2003, June (last step) | step 12 | yes |
| d | 2003, July (after) | none | no |
| e | 2002, month NA | steps 7-10 | yes |

With `initial_f = c(x = 0.1)`, setup lists exactly 'a', 'c' and 'e'.
NA-valued catch cannot reach the function: `opal_data()` rejects it.

## 3. S1 row order

The two name orders give different row orders in `likelihood` and
`parameters` (ll, ps against ps, ll), so `identical(a, b)` is FALSE. Nothing
downstream depends on the order:
* `opal_setup()` inputs (parameters, map, data, all of `inputs`) are
  `identical()`;
* `fn` is equal (43.44966, 13 free parameters);
* `print()` and `summary()` are identical.

The adapter keys rows by fleet. The only order-sensitive consumer is the
legacy hash, which for an imported configuration would mark the parameters
as changed and recompute them from the table, giving the same values. The
test's sort-by-target comparison does not hide a difference that matters. If
the orchestrator wants `identical()` configurations, the verb could add new
rows in `targets` order sorted by the fleets table; I don't think that is
needed.

## 4. N3 and DQ1a

* N3: duplicated or empty names, an old `opal_fit` and a 3 x 1 `rdev_y`
  stop with the right class. A vector `par_sel` is accepted. The four
  bundled legacy lists still round-trip with `identical()` tables. A fitted
  `opal_obj` (`opal_fit()` on `gap_config()`; its list has `par_sel` 3 x 6
  and plain vectors otherwise) goes through `init_from()`.
* DQ1a with a partition: `ps` off in groups female and male, and `ll` off in
  `"all"`. The message names "of 'ps' in group 'female'" and "... in group
  'male'", and `ll` without a group. Nit: the shared clause then says "the
  compositions of the fleets in those groups", which also covers `ll` in
  `"all"`. It is accurate enough, and partitions do not run on this engine.

## 5. Tests

`test-verb-gaps.R`: 26 tests, 139 expectations, 0 failures.
`test-opal-setup-catalogue.R`: 4 tests, 12 expectations, 0 failures. Both
files together take 15 s including `load_all()` (with `NOT_CRAN`,
`OPAL_SOURCE_ROOT`).
