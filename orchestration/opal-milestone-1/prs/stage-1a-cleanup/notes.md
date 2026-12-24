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

What the smaller set-ups keep and lose:

* 52 samples: all 14 fleet-type pairs; the large-n message with `var_adjust = 1`
  is identical, text and medians, to the whole tables'. Lost: many samples per
  fleet (nothing in the two tests depends on it).
* io_yft to 1988: same 16 fleets and catch, same error (step 137, model year
  1986, rate 1.4, same fleets named). Lost: 4 of 16 fleet-type pairs have no
  composition sample before 1989, and fewer CPUE and composition cells.
* truncate: the same 4 length and 7 weight fisheries are named as with the
  whole tables (the shares differ; the test compares stored with prepared).
  A first version (the first five samples) named one length fishery and would
  have made the unfitted-fleet check empty; corrected before the end.

Table refresh (part 2): the orchestrator's `test-times-dev.csv` unchanged.
The two header lines on locally measured files (#337, #307) are kept as told,
but the #337 one is now out of date.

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

## The four other slow files (profiled only)

| File | Seconds here | Slowest tests |
| --- | --- | --- |
| `test-opal-legacy.R` | 179 | seasonal catchability versions 41, mirror as version_map rows 34, baseline inputs reproduced 18, initial_bias_adjustment rows 17 |
| `test-opal-setup.R` | 160 | opal_baseline inputs and objective 39, io_yft's 33, weight min/max size 15, initial_f = 0 15 |
| `test-opal-baseline.R` | 155 | defaults follow the model 48, equivalent map bounds 35, SC22 objective 30, edited copy's indices 27 |
| `test-opal-setup-fuzz.R` | 97 | the fuzz test 66, the fixed cases 31 |

Most are about the full baseline or io_yft model itself (inputs, objective).

## Checks

* Full suite (`NOT_CRAN=true`, not extended), two parallel parts: 126 files,
  17,000 expectations, 0 failed, 0 errors, 28 skipped, 44 warnings.
* R CMD check (`--ignore-vignettes --no-manual`, suggests not forced): tests
  OK, 0 errors, 0 warnings, 2 NOTEs, neither from this branch (`.renvignore` is
  a hidden file; `head` and `tail` are not imported).
