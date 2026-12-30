# Gemini review of ENGINE-SPEC: what was done

Worker, 2026-12-22. Branch `tmp-296-gemini-fixes` 641946e3 (7f5e1dd5 before the third review), on `upstream/dev` 2156b980. Scripts and output: `gemini-fixes/`.

| Finding | Result | Where |
|---|---|---|
| B1 | taken; `simulate-order.R` reproduces the error and the fix | 4.2, #300 row |
| B2 | taken: reciprocal form. No clause for `hmax` below 0.5 in R53 any more | section 5, R26, R28, R29, R53, #351 row |
| B3 | taken as option A, marked open then, decided since (see Third review); counts repeated, equal to the review's | R7, R49 (row and paragraph), R56, #309, #312, 13.2 |
| B4 | taken: option A of the review, with a limit it did not give (n theta p of 0.01) and a proposed column `constant_added` | R54, #363 row |
| B5 | taken differently: #301 comes before #311 and #312, not after, because those need an object that stores its configuration; `opal_check()` and `opal_diagnose()` move from #312 to #301 | section 12 |
| S1 | taken; `flat-obs.R`. Whole counts and Dirichlet cells can share one vector | R7, 3, 3.4 |
| S2 | taken; "lean constants" removed from R9: they depend on the data, not on the map | R9, R30, section 6 |
| S3 | taken: `init_from()` copies estimates only (read in `R/opal-legacy.R`), `opal_profile()` uses `opal_update()`; `opal_profile()` keeps the prior today, but not a deviation's density under R33 | R6, R33, R34, R35, #361 row, #373 |
| S4 | taken; `n_proj` in steps, catch array as today | R46 |
| S5 | taken. Several samples per step: successive months of the step, because `opal_data()` has no other key. Catch: annual rows with `timing` shares, not `seasons` | section 1, R23, R42 |
| S6 | taken. The age rule as in the review. An incomplete last year of recruitment is left out | after R9, R44, #281 row |
| S7 | taken; `opal_update(x, outputs = )`; signature of `opal_simulate()` from the draft of #363 | R6, R45, R48, #363 row |
| N1 | taken; no centre is formed for a version without rows, rather than a centre of 0 | R13, 3.4, R37 |
| N2 | taken with one correction: the review's citation for the saturating form (Fisch et al. 2021, CJFAS 78, 1765-1782) is wrong, see below | section 14 |
| 3.1 | taken; tests added to the rows of the issues | section 12 |
| q prior | written as decided | R38, 13.1, 13.2; precedence table; DESIGN 9 and 11 |
| Precedence table | two rows dropped ("10, item 9", `sdreport`); there was no row on MCMC bounds. Added: 5.9 (q prior), 6.1 (`init_from()`). The list in section 10 of `config-spec-wave-3` agrees with section 11 here | section 1 |

## Numbers

* Cap, largest rate after the cap, new less old form: at eps 0.001 at most 9.6e-7 (at an `hmax` of 0.999); at eps 0.02 at most 3.8e-4 (at 0.986). `cap.log` has the table.
* Unchanged by the form: 0.96 (first difference from 1 at 0.970), 1e-10 at 0.6 (0.609) at sharpness 50. Changed: the cut at 0.9 and 0.95 is 0.03% and 0.3%. The 1e13 of R26 is no longer needed.
* Tape, against no cap (old form in brackets): Opakapaka 13.95% (14.10), `io_yft` 4.88% (4.95), `opal_baseline` 1.53% (1.55). With selectivity by step: 10.16, 3.77, 1.40%.
* Walk against `opal_model()`: catch at age 5.7e-16, 1.5e-15, 6.0e-15 (before: `io_yft` 1.3e-13).

## Sources (N2)

* Confirmed by search: volume and article number of Trijoulet et al. (2023); Maunder et al. (2018); Candy (2008), CCAMLR Science 15, 115-138; Richards (1959); Schnute (1981).
* Fisch et al. (2021) is Fisheries Research 243, 106069; the CJFAS paper is Fisch et al. (2022), 79, 1745-1764. Neither is cited.
* The saturating form is credited to Candy (2008) from a later paper's sentence in a search result ("saturating (Candy, 2008) or linear (Thorson et al., 2017)"); the papers themselves could not be opened (host blocked). DESIGN section 9 and CONFIG-SPEC still name Thorson et al. alone.
* Not confirmed: Mace and Doonan (1988), its report number; publisher details of Baranov (1918) and Beverton and Holt (1957), left out. Maunder (2025) is an unpublished note, cited as in `R/selectivity.R`.

## Order of work against the schedule

* #352 with #300 (20-29 Jan); scheduled 27 Jan-5 Feb.
* #281 after #301 and #361; scheduled in step 2, from 11 Jan.
* #301 takes `opal_check()` and `opal_diagnose()` from #312.
* The MCMC test of #351 after #301 and #361; #351 is scheduled 15-27 Jan with #299.
* #311 before #310, and #310 before the rest of #312; all three are scheduled in parallel, 1-12 Feb.
* No dates yet: #360 (with #298), #361 with #373 (before #302), #362, #363 (after #312), #364 (with #300).

## Checks

`git diff --check` clean; `test-opal-setup-catalogue.R` 12 and `test-spec-338-rename.R` 99 expectations pass; `git merge-tree` clean against `upstream/dev`, `origin/config-spec-wave-3` and `origin/297-form-registry`. Every cited rule exists. Not run: the full suite, R CMD check, any fit, SD 5. `cap.R` takes over a minute because of its part 6 (the walk on three models). The interfaces of S4 to S7 are proposals from reading the code; nothing was built.

## Third review (`review-3.md`), commit 641946e3

| Finding | Result | Where |
|---|---|---|
| D1 | row with both options, no choice | 13.2 |
| T1 | taken; run below. Initial-age deviations follow the same rule (added) | R36, R49 row, #361 row |
| T2 | taken | R35 list, R36 |
| T3 | taken | R35 table and list |
| T4 | taken | R9 |
| T5 | taken; the limit is named as `gradient_tolerance` of `opal_check()`, no number | R48, #309 row |
| T6 | taken | section 12: step 4, #301, #310, #311, #312 rows |
| T7 | taken | precedence table, R54 |
| T8 | taken | R54, #363 row |
| T9 | taken | section 14, section 6 table |
| N1 | taken | #303, #310, #361 rows |
| N2 | taken | DESIGN section 9 |
| N3 | taken, with T2 to T4 in the list | R35 |
| N4 | taken | R35, R48 |
| N5 | taken | 13.2, first row |
| B3 of the Gemini review | decided 2026-12-22, relayed by the coordinator: new rules under both presets | R7, R49, R56, #309, #312, 13.1; DESIGN 8.1 and 9 |

**T1 run** (`gemini-fixes/legacy-penalty.R`, `.log`). With fixed deviations in
`r0`, tied ones in one column, and 0.2.0's extra terms added after the density
of z:

* `io_yft`, initial ages fixed as in `io_yft_map`, four steps tied and one
  fixed: both penalties equal `opal_model()`'s, difference 0. This compares
  report values at given parameters; the model was not refitted.
* A small model with `sigma_r` estimated: objective and gradient differ by 0
  (penalised) and 3.6e-15 (Laplace), and the fits agree.
* `simulate()` keeps the fixed value and the ties; 0.2.0's form redraws and
  separates them.
* Found on the way: a helper that is given z, evaluates its density and then
  uses the same argument can stop in `simulate()`. Added to the order rule in
  section 4.2.

**Checks:** `git diff --check` clean; the two test files that read
`CONFIG-SPEC.md` pass (12 and 99 expectations); every cited rule exists; merges
cleanly with `upstream/dev`, `config-spec-wave-3` and `297-form-registry`. The
full test suite and `R CMD check` were not run.
