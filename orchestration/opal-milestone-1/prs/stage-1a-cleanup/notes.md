# Stage 1a clean-up: worker notes

Fork branch `stage-1a-cleanup`, head `0fe438aa`, base `upstream/dev` 59bd47ab.
Commits: `179cba7c` (part 1), `5e3a448f` (part 3), `47fcd6fd` (part 1, set-ups
corrected), `44ff26e1` (CONTRIBUTING), `0fe438aa` (part 2).

## Where the time went

* **selectivity units:** three tests each attached the stored io_yft
  age-selectivity fit and taped that model three times (about 25 s a tape):
  200 of 240 s.
* **setup start messages:** the io_yft Dirichlet-multinomial start tapes the
  model twice (the fit, then the multinomial fallback of the diagnosis), 47 s;
  `setup_composition_n` sets up the whole `opal_baseline` compositions four
  times (9 s each), 51 s.
* **truncate tails:** one test imports and sets up the whole `opal_baseline`
  compositions several times, 73 of 75 s.

## Times and expectations

Same machine, each file alone, installed package (`before` is 59bd47ab).

| File | Seconds before / after | Expectations before / after | CI seconds on `dev` |
| --- | --- | --- | --- |
| `test-selectivity-units.R` | 221 / 65 | 142 / 142 | 177 |
| `test-setup-start-messages.R` | 134 / 75 | 406 / 407 | 141 |
| `test-truncate-tails.R` | 68 / 14 | 67 / 68 | 77 |

**Not certain to be under 60 s in CI:** the first two. CI over local has been
0.8 to 1.1 here, so about 50 to 70 and 60 to 80 s. What is left is mostly two
tapes of a quarterly model in each (age selectivity; io_yft start), which the
public path needs. Going lower needs a hack (skipping `opal_build()` in the
fixture) or a rebuilt legacy io_yft on fewer years; neither was done.

No expectation or tolerance was removed or changed, no skip added. No exact
duplicate was noticed (not searched for systematically). Added: every row of
the shortened io_yft run has a value in the whole run; the fleet that the
truncate test leaves out is named before it is left out.

## Changed tests and deliberate breaks

Each break was made in the package's namespace (never committed) and run on the
old test file (59bd47ab) and on the new one. **Both fail in every row.**

| Test | Guards | Set-up change | Deliberate break | Failed expectations old / new |
| --- | --- | --- | --- | --- |
| age-selectivity record path | ages from the record are in years | one attached fit shared by three tests; objective from the built runtime | `.opal_sel_fit_context()`: age grid without `* s$dt` | 5 / 5 |
| `opal_estimates(fit, cfg)` checks dt (B1) | a `cfg` with another dt is refused | same shared fit | `.opal_estimates_check()`: dt comparison removed | 2 / 2 |
| fallback row, no version (S2) | without dt no version or slot is named | same shared fit | both dt guards defaulted to 0.25 (`.opal_sel_fit_context()`, `.opal_names_context()`); one alone changes nothing, the other covers it | 4 / 4 |
| `setup_composition_n` | effective n after `var_adjust` and `n_cap` | 52 of 1762 baseline samples, around each median | `n / adjust` removed; `pmin(n, cap)` removed; limit 1000 to 1e5 | 2, 1, 1 / 2, 1, 1 |
| no option left after setup (G1) | the report options are restored | same 52 samples | `.opal_prepare_quietly()`: no `on.exit()` | 2 / 2 |
| io_yft DM start diagnosed | the start is named under the DM | run ends 1988 with the whole period's starts | `.opal_start_report()`: no multinomial fallback for lengths | 2 / 2 |
| import checked, truncate | stored and prepared warnings agree | five samples a fishery | `.opal_truncate_warning_stored()`: proportions not scaled by n | 2 / 2 |

### After the review (`review.md`, 57933e24)

The first version lost a check: with three or four samples a fleet, the large-n
rule using the **sum** instead of the median passed (break `m6`), though these
notes had said nothing in the two tests depended on many samples. Restored, and
each shortened set-up gone through again:

| Test (shortened set-up) | Rules that depend on the amount of data | Out of reach on the small set-up | Now |
| --- | --- | --- | --- |
| `setup_composition_n` (52 samples) | the median over a fleet's samples; `n_cap` 50 and a sum needing over 20 samples | median vs sum | the four cases also run on the whole tables by the rule alone; `m6` fails (2 expectations) |
| no option left (G1, 52 samples) | none: the options are restored whatever the data | none | unchanged |
| io_yft start (to 1988) | first step over the biomass (later steps also exceed it: the "last step" break fails); fleet list cut at four (same list); "x of y values" counts (not asserted, before or now); multinomial fallback (still runs) | 4 of 16 fleet-type pairs have no sample before 1989; no rule of the diagnosis reads them | unchanged |
| import checked, truncate (five samples a fishery) | the share is a sum over all a fishery's samples | a stored-field sum that drops samples after the fifth (`t10`, passed here) | preparation and stored-field shares also compared on the whole tables; `t10` fails, old and new |
| selectivity (three tests) | no data reduced | none | unchanged |

The reviewer's four breaks that neither version caught now fail a new test:
smallest or largest n in place of the median and a limit of 5000 (`m1`, `m2`,
`m7`: "median sample, against 1000"), and a term named only when all its values
are not finite (`i4`: "only some of its values"). Each new test runs in under 2 s.
None of the four is left to list. `s8` (attach no longer builds) is caught by
`test-projection-workflows.R`, not by these three files.

Also: only the `last_year = 1988` configuration muffles warnings, its comment no
longer says "same model", and both "measured locally" header lines are gone.

Counts now: start messages 414 (in the source tree; one test needs `dev/`, so a
run from a copy of the tests skips it, which is the review's 403 against 406),
truncate 72. One run each: 82 s and 18 s.

What the smaller set-ups keep:

* 52 samples: all 14 fleet-type pairs; the large-n message with `var_adjust = 1`
  is identical, text and medians, to the whole tables'.
* io_yft to 1988: same 16 fleets and catch, same step (137, model year 1986),
  rate 1.4 and fleets named. Fewer CPUE and composition cells, so other counts.
* truncate: the same 4 length and 7 weight fisheries are named as with the
  whole tables. A first version (the first five samples) named one length
  fishery and would have made the unfitted-fleet check empty.

Table refresh (part 2): the orchestrator's `test-times-dev.csv`, values
unchanged; the two header lines on locally measured files are removed.

## Part 3

`fit_attach_failed` (`.opal_abort()`), and `.opal_condition()` for the two
at-bounds warnings. The new tests fail on 59bd47ab. The catalogue test's walker
now reads `.opal_condition()` ids (one line; #379 touches another part of the
file). The error loses the class `simpleError`, as the other classed errors
have none. NEWS entry is in `pr-draft.md`, not in `NEWS.md`.

## Part 4: OSA residuals with empty last bins

**A real defect, in the Dirichlet-multinomial with random effects.** Nothing
was changed.

`study/osa-dm-exact-check.R` (small model, no random effects, so the exact
interval of each residual is known) runs the call `opal_osa()` uses with random
effects (`oneStepGeneric`, `range = c(0, Inf)`):

| Last bins empty | Multinomial outside / bins | Dirichlet-mult outside / bins |
| --- | --- | --- |
| 0 | 1 / 56 | **42 / 56** (4 non-finite) |
| 3 | 4 / 48 (4 non-finite) | **35 / 48** (4 non-finite) |
| 7 | 4 / 32 (4 non-finite) | **22 / 32** (4 non-finite) |

So the Dirichlet-multinomial is wrong **also without empty bins**. The
multinomial's four at 3 and 7 are the last bin with fish, where the forced
counts are so extreme that the exact value is not finite either.

`study/osa-empty-last-bins.R` uses `opal_osa()` itself on the Opakapaka model
with 12 samples whose last three bins are emptied (no CPUE, starting values):

| Distribution | Random effects | Outside the interval: other bins | last bin with fish |
| --- | --- | --- | --- |
| multinomial | no (exact CDF) | 0 / 150 | 0 / 12 |
| Dirichlet-mult | no (exact CDF) | 0 / 151 | 0 / 12 |
| multinomial | `rdev_y` | 58 / 150 (5 non-finite) | 3 / 12 |
| Dirichlet-mult | `rdev_y` | 104 / 151 | **10 / 12** |

With random effects the interval (at the modes) is only a rough reference.
But at the last bin with fish, empty bins after, P(X <= x) = 1 and the residual
cannot be much below the lower end; the Dirichlet-multinomial gives -6.0 and
-2.4 where that end is -0.75, finite, so no warning. Mean residual there -1.9.

Likely cause, not proven: `.opal_ddirmult()`'s sequential density is not a
proper density above the remaining count, and `range = c(0, Inf)` integrates
there; `discreteSupport` to the sample size (as in
`prs/design-wave-3/dm-obs-residuals-test.R`) is the obvious thing to try.

`opal_osa()` with random effects is also slow: 2 to 11 minutes for 12 samples
or for the Opakapaka CPUE series.

## The four other slow files (profiled only, nothing changed)

For the user to decide. The speed-ups below were **not tried**: savings are
guesses from the per-test times, and any of them would need the same
old-and-new break check as part 1. CI seconds are the orchestrator's, on `dev`
b7be73e9. Almost all the time is importing, setting up and taping
`opal_baseline` and io_yft.

### `test-opal-legacy.R` (179 s here, 190 s CI)

| Test | Seconds | Where the time goes | Safe speed-up | Must stay as it is |
| --- | --- | --- | --- | --- |
| index with seasonal catchability versions (U1) | 41 | two io_yft objectives | perhaps the same comparison on io_yft cut to fewer years (all four quarters kept); building the legacy configuration for that is the work | 4 indices; `cpue_data`, `log_cpue_q`, `log_cpue_tau`, `lambdas` identical; same `par` and objective; `opal_stage_versions` error |
| mirror as `version_map` rows (A1) | 34 | adapter and one `opal_baseline` objective | none found: the count of estimated `par_sel` is what RTMB builds | shared rows and map levels, the count, finite objective |
| adapter reproduces `opal_baseline` | 18 | first import of the baseline, shared through the cache | none: the cost would move to the next test | every input field identical |
| `initial_bias_adjustment` rows at 0 (#358) | 17 | one io_yft Dirichlet-multinomial objective | none: the value is pinned to the full model | 35078.4448993 at 1e-10, `lf_*` identical |

### `test-opal-setup.R` (160 s here, 172 s CI)

| Test | Seconds | Where the time goes | Safe speed-up | Must stay as it is |
| --- | --- | --- | --- | --- |
| `opal_baseline` and io_yft 0.2.0 inputs and objective | 39, 33 | two tapes each, plus `fn` and `gr` | little: both sides of the comparison must be built. For the baseline the direct side could be `baseline_runtime()` (about 10 s), but that changes which path builds the reference | identical inputs, `par`, `fn`, `gr` |
| C7 weight min/max size; `setup_composition_n` | 15, 13 | setups of the whole baseline compositions | the 52-sample set-up of part 1 (both fleet types stay) | the three `setup_likelihood` errors and messages; the two `setup_composition_n` checks |
| R13 `initial_f = 0` | 15 | sets up all four bundled models again | cache each model's `setup_quiet()` result and share it with the identity tests (plain values, no state), about 10 s | all four set up; the `initial_f` error |

### `test-opal-baseline.R` (155 s here, 162 s CI)

Every test but the cheap decision checks tapes `opal_baseline` once to three
times (F1 48 s, G3 35 s, SC22 30 s, indices S2 27 s, random bounds 23 s,
G1 20 s). SC22 also pays for the shared runtime. The builds are already few and
each checks that what RTMB builds matches a decision (map, bounds, length of
`par`). One small saving: G1 could use the cached
`setup_legacy_config("opal_baseline")` instead of importing again. Otherwise no
safe speed-up found. All pinned values stay: the SC22 objective and 294/295
parameters, bounds identical to the bundled ones.

### `test-opal-setup-fuzz.R` (97 s here, 110 s CI)

The fuzz test (66 s) is its 240 drawn and 15 pinned cases, and the number of
objectives built on the large models is already capped. The first test (31 s)
draws the cases and sets up three starting configurations, which
`fuzz_base_setup()` later sets up again: caching the setup object for both
would save a few seconds. Fewer cases or builds would be less coverage, so no
real speed-up: every case and the no-finding property stay.

## Checks

* Full suite (`NOT_CRAN=true`, not extended), two parallel parts: 126 files,
  17,000 expectations, 0 failed, 0 errors, 28 skipped, 44 warnings.
* R CMD check (`--ignore-vignettes --no-manual`, suggests not forced): tests
  OK, 0 errors, 0 warnings, 2 NOTEs, neither from this branch (`.renvignore` is
  a hidden file; `head` and `tail` are not imported).
