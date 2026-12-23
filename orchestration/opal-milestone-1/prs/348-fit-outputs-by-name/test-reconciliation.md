# #348: reconciliation of the specification tests and the implementation's tests

* Implementation: fork branch `348-fit-outputs-by-name` at `a0eefdb`.
* Specification tests as first written (64 `test_that` blocks, rulings 1-24):
  `tmp-348-spec-tests` history up to the pruning commit.
* Tests to add to the PR (47 blocks): `tmp-348-spec-tests` at `26384c2`
  (`tests/testthat/helper-spec-348.R`, `test-spec-348-*.R`).
* Run against `a0eefdb` installed with `R CMD INSTALL`, R 4.6.2.

## Results on `a0eefdb`

| Set | Blocks | Pass | Fail |
| --- | ---: | ---: | ---: |
| Tests to add (pruned spec tests) | 47 | 46 | 1 (finding 1) |
| `test-outputs-by-name.R` | 20 | 20 | 0 (one "fit check failed" warning) |
| `test-selectivity-units.R`, `test-opal-setup-catalogue.R` | all | all | 0 |

The pruned spec files take 4-13 s each. The rest of opal's test suite was not
run here.

## Counts by class (the 64 spec blocks)

| Class | Blocks |
| --- | ---: |
| new (in the PR set) | 46 |
| finding (in the PR set) | 1 |
| duplicate (dropped) | 15 |
| verification only (dropped) | 2 |
| disagreement | 0 open |
| worker-only (worker's side) | 5 |

## Finding

**1. `B0` keeps the unit `t` when spawning output is not mature biomass
(ruling 23).** Known to the orchestrator; no fix on the fork at the time of
this run.

```r
bio <- biology(natural_mortality = 0.4, growth = c(Linf = 100, k = 0.4, t0 = 0),
               growth_cv = c(0.1, 0.1), length_weight = c(a = 1e-5, b = 3),
               steepness = 0.8, spawning_potential = 1)
# opal_config(..., biology = bio) -> opal_obj(opal_setup()) -> a fit
opal_estimates(fit, sdreport = FALSE)   # row B0: unit "t", expected NA
```

The same with `fecundity = 1000` (and `maturity`). Where `summary()` prints
`B0 <value> t (log_B0)` for a parameter at a bound, the unit should go too.

Test: `test-spec-348-estimates.R`, "B0 has no unit when spawning output is not
mature biomass".

Probes outside both sets found nothing: a checked fit with nothing at a bound
gives `at_bound = FALSE` throughout with `sdreport = FALSE`; with
`year_start_month = 7` the OSA table and composition strips show calendar years
and seasons.

## Disagreements

None open. One spec assertion was wrong and was corrected: it expected
`recruitment_deviation[1, step 1]` for `io_yft`, whose model years start in
1952. The implementation is right.

## New (kept)

| File (`test-spec-348-`) | What they add over the implementation's tests |
| --- | --- |
| `age` (8) | age names asserted present in `summary(cfg)`, estimates, `summary(fit)`, compare, at-bounds; `priors()`; more refusals; unknown-slot message; double Richards; setup messages |
| `arguments` (1) | `sdreport` of another size |
| `bounds` (4) | labels for several held kinds; held against on-a-bound-but-not-held; `at_bound` `NA` with every evaluation mocked; `largest_diff_label` per index and per fleet |
| `estimates` (9 + finding 1) | order and fixed elements; labels for every parameter kind; which columns are filled; all units; estimates and SE of every transform recomputed; values at the start; `sdreport = FALSE` table; cessation growth; a row's year and step given back to `parameter_values()` |
| `legacy` (5) | engine values and SE; legacy fit with `cfg`; configured fit stored before the change; numbered catchability labels end to end; record size and identity |
| `names` (9) | split and seasonal catchability; digit, space and quote names; annual model; `opal_update()`, map, save/read, `opal_from_fit()`, `init_from()` |
| `outputs` (6) | labels that differ from ids in OSA names, strips, `fishery =` and `opal_catchability()`; OSA season column; no partial matching |
| `random` (4) | prediction values, order and engine names; shared selectivity; mirrored selectivity; fixed element |

## Duplicate (dropped)

Covered by `test-outputs-by-name.R` or `test-selectivity-units.R`:
`parameter_values()` age and length names; argument classes of
`opal_estimates()`; `cfg` with other index or fleet names; the at-bounds
warning text; `summary()` `label value unit (engine name)`; columns in order;
keys join on `cfg$parameters`; supplying `cfg` or setup; computed `sdreport`;
legacy `summary()`/compare; legacy at-bounds warning; `io_yft` rows without
evaluation; OSA plot axis; stored OSA table; legacy outputs unchanged.

## Verification only (dropped)

`test-spec-348-unchanged.R`: objective, gradient and identity of the bundled
stored fits and of one configured model, hard-coded from `dev` `b2fa93c`. Both
blocks pass on `a0eefdb`. Hard-coded values would fail on any later intended
change, so they stay out of the PR.

## Worker-only

Rules tested only by the implementation's tests: the quantity suffix for
colliding labels (`.opal_unique_labels()`); the calendar year of a diagnostic
step under a July model year; `identical()` tables from the record and from
`cfg` for a configured fit without a record; the warning class from a real
`opal_fit()` that ends on a bound; the section 9 catalogue entries.
