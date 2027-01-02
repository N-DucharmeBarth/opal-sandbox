# #361 with #373: notes of the build

Base: `301-profiles-grid-mcmc` f45de1b1. Two branches in the fork, the second on top of the first:

* `tmp-361-deviation-map`: map and density (`pr-draft.md`);
* `tmp-361-bias-adjustment`: bias adjustment, the three functions, `init_from()` (`pr-draft.md`).

## How it is built

* `R/engine-deviations.R` has all of the engine's part: which element an event reads, M, the table
  `deviation_terms` (what the density counts, how often), the density and the draws of `simulate()`, the bias
  adjustment for a way of estimating (`.opal_deviation_bias_values()`), and the scale under MCMC.
* `R/bias-adjustment-v7.R` has what differs on the new engine for the three functions; the rest is shared with 0.2.0
  in `R/bias-adjustment.R` and `R/tune-sigma-r.R`. The refit writes the rows of the configuration and makes the tables
  that follow from them again. A test asks that the result is identical to what `opal_setup()` makes of `x$config`.
* **Another choice than ENGINE-SPEC R33:** a fixed deviation keeps an entry of M and its value in the parameter list,
  instead of a zero row and `r0`. With `r0` the value would stand in two places, and a tape built at other fixed values
  would not see them (the tests against 0.2.0 move fixed values too). The density leaves it out by `deviation_terms`.
* The 0.2.0 engine keeps its rules: refusal of shared deviations, b = 0 at a bound, its warnings.

## Checks

* Objective and gradient of the four bundled models, both presets, start and moved point, against f45de1b1: identical to the
  last bit (`checks/bits.R`), but for the constant of the fixed deviations of `io_yft` under the default preset.
* Both engines give the same adjusted Opakapaka fit (B0 4,463.13271056; form "ramp" 4,459.15347481) and the same
  tuned ones ("update" 0.4634978943, "ss3" 0.4610802293 with standard error 0.1234351422): `checks/both-engines.R`.
* A stored fit of the base is read, and stops with advice that works when it is fitted further.
* Real sampler with one deviation per year: runs; on the scale of `sigma_r` it gives the same posterior within the
  error of short chains.
* Mistakes on purpose: `mistakes.md`.

## Decisions to confirm *(proposed)*

1. A fixed deviation keeps its place in the parameter vector (above).
2. Rows that share an estimate but have different `init`: an error on the new engine. RTMB takes their mean.
3. `methot_taylor_ramp()` returns one table per block for the new engine.
4. The SE of a deviation at a bound is that without the bound. On the new engine only.
5. Legacy preset: shared deviations are accepted with `1/m - SE^2 / sigma_r^2` and a message; weights stay refused.
6. A penalised fit with lambda 0 keeps the values of its configuration; `opal_bias_adjust()` gives 0.
7. `init_from()` takes b from fits of the new engine only. Where the fit held a deviation at 0 and `cfg` estimates it,
   `cfg` keeps its own.
8. Draws of another program from the runtime of an object keep the b of the object, not 1, because that is the density
   they were sampled from.
9. Decided by the project lead on 2026-12-31 and built in part 2: `init_from(fixed = "keep")` by default, `"replace"` as
   the option (`decisions.md`). A fixed deviation that keeps its value keeps its bias adjustment.

10. A weight of 0 on random or sampled deviations is accepted with a normal prior of their own, and b follows the SD of
    that prior, `(SD / sigma_r)^2`: b `sigma_r^2` is then the variance of their density, as everywhere else. With b = 1 a
    prior SD of 0.3 at `sigma_r` 0.6 would put mean recruitment 13% below the curve. Other priors stay refused: a Student
    prior has no finite mean of exp(deviation).

## For later

* #281: phased random effects call `.opal_inputs_for(x, random = )` for each phase.
* #310: projections take b from `.opal_draw_inputs()` for draws and `.opal_inputs_for()` for a fit.
* #351: `.opal_sampled_deviation_scale()` returns "natural" or "standard". With "standard", the bounds of the
  deviations are taken at the starting `sigma_r`.
* A model ported from a fit without bias adjustment (#320): `opal_setup()` already says that b = 1 overstates B0 in a
  penalised fit; the porting help has no sentence yet.

## Runs on the final code

* Whole suite, `NOT_CRAN=true`, one process per file: part 1 at 7cc164fc 216 files, 55,124 checks; part 2 at e85614ec
  218 files, 55,295 checks; no failure, 42 skipped in each. What changed after e85614ec is below.
* `R CMD check` without tests and vignettes: no error or warning, 2 notes that the base has too (hidden files of the
  worktree; `head` and `tail` without an import).
* Extended tests (`OPAL_EXTENDED_TESTS=true`), the 14 files that have some, with part 2: 12 passed at once. Two needed the
  new rules and pass since: the article `dev/vignettes/io-yft-matches-0.2.0.qmd` takes the fixed values of its fit
  (`fixed = "replace"`), and the comparison of MCMC on both engines gives 0.2.0's the full adjustment.
* Final heads: part 1 7cc164fc, part 2 e12cd39d. Since the full suite of part 2 (e85614ec): one help example, the
  article and one extended test. Part 1 alone had no extended run; part 2 contains it.

## Review of part 1 (`review.md`, `triage.md` on the orchestrator's branch)

Both parts are one pull request now, `tmp-361-bias-adjustment`; `pr-draft.md` is its text. The fixes are local commits
until the review of part 2 is done.

* Finding 1: `opal_compare()` counts what the density counts, `sum(count)` of `deviation_terms`. Not the number of rows
  too, as the review suggests: under the legacy preset a shared and an unshared fit have the same density and differ in
  rows only, and their objectives can be compared.
* Nits 4 to 7 done. For 7, steps that all have one value give it to their year in `init_from()`.
* Nit 5: DESIGN 5.4 is changed in this pull request, marked (proposed).
* Found beside nit 6: when two years share an estimate, the advice on a bound did not name the second year.

## Review of part 2

* b is the variance of the whole density for every weight: `.opal_deviation_variance()`. The legacy preset: every step
  that shares a deviation counts its prior too, so three steps with an SD of 0.3 at `sigma_r` 0.6 give 1 / (3 + 12).
* `init_from()`: b only from a penalised fit into a penalised configuration. Which adjustment of `cfg` is spared: see the
  second look below.
* `sigma_r` estimated with weight 0 and a prior: error at setup and in `opal_mcmc()`. `simulate()` of such a model
  (with `sigma_r` fixed) draws from the prior.
* All four cuts done: one rule for the variance; the branch for weight 0; `r0`; the scale of #351, which is kept
  as `scale-under-mcmc-351.patch` (apply with `git apply`).
* `bias_years` of the ramp are in model years on the new engine.
* Tests for the four mistakes that none noticed.

## Runs after both reviews

* Whole suite at 96c1ed60 (`NOT_CRAN=true`): 218 files, 42 skipped (the number of checks given here
  first was wrong, see the second look). Two files had one problem each, fixed in
  1aa0ad08, and pass: `compare-v7` (its adjustment of 0.9 is one that a user set, which `init_from()` spares now) and
  `spec-300-likelihoods` (drawing deviations stopped without a table of priors).
* After 96c1ed60: DESIGN 5.4, that guard of one line, and tests.
* Extended tests at 96c1ed60: 14 files, no failure. `R CMD check` without tests and vignettes: 2 notes, as before.
* Bundled models, both presets, objective and gradient at two points: to the last bit those of the earlier head e12cd39d;
  against the base only `io_yft` under the default preset differs, by the constant.
* 21 more mistakes on purpose (R1 to R5, S1 to S11, N1 to N5). N1, another parameter at its bound in the Hessian, was
  noticed only after a test by hand: in the small model of the tests such a bound changes no standard error.

## Second look (`review.md`, 49d8353 on the reviewer's branch)

* `init_from(fixed = "keep")` decided value by value and left half ramps. Now by block, whatever the origin: all of the
  adjustment of `cfg` stays when any of its values is other than 0 and 1 (ruling of 2026-12-31).
* **The count of 67,805 checks was wrong.** I added up the `PASS` lines of the logs, and testthat prints that line twice for
  a file with skips or failures (30 files of 218). The script takes the number from the test results now.
* `simulate()` under the legacy preset with weight 0, a prior and shared deviations draws from the product of the priors.
* Left as it is, with the reviewer: weight 0 on the initial ages alone, with a prior, is refused with an estimated `sigma_r`.
* Help and R35: b is worked out at the starting `sigma_r`; a prior of another form than normal is not in it.

Final head f7174240: whole suite, `NOT_CRAN=true`, one process per file: 218 files, 55,192 checks, no failure, 42 skipped. The
number is the sum of the column `nb` of testthat's results, which counts skips and warnings too; 55,104 passed. To run it
again: `as.data.frame(testthat::test_file(...))` for each file, and add up `nb`. Extended tests on this head: `io-yft-matches-0.2.0`,
`names-models-v7`, `opal-legacy` (with `init_from()`) and `values-v7`, no failure; the other ten and `R CMD check` ran at
96c1ed60. Six more mistakes on purpose (the reviewer's three, three new): all noticed.

## Gemini's review of f7174240 (`gemini-review.md`, end of `triage.md`)

All findings fixed as ruled, each with a test. 0d78cec3 (#441) is merged; one conflict, rows of messages in CONFIG-SPEC.

* B1, S1: steps of a year with one value give it to the year; others are named. Found with S1: quarters 1 and 2 of a fit went
  to the two halves of a year in a half-yearly model. They are not placed now.
* B2: `x$phases` of a tuned model comes from its configuration. A phase that only freed `sigma_r` goes, in both forms.
* B3: one normal draw from the product of the density and the priors, any weight. Other random effects: normal or lognormal
  priors; a lognormal prior with a weight is another density of the logarithm, which the draw respects.
* B4: messages `setup_deviation_prior` and `mcmc_deviation_prior`.
* simulate() and init_from() have a test file of their own, `test-deviation-draws-and-starts.R`, so that each stays under 60 s.

Runs. Whole suite, `NOT_CRAN=true`, at 24ab6857: 219 files, two tests with the old rules failed (`opal-setup-catalogue`,
`spec-300-likelihoods`). After it only tests changed, up to the head 3fd2de2e; the three files concerned pass there
(`spec-300-likelihoods` at d01a4b39, unchanged since). With these the sum of `nb` is 55,333, no failure, 42 skipped. Extended
tests: 8 files, no failure on the final tests. `R CMD check` without tests and vignettes: 2 notes, as before. Bundled models:
to the last bit as at e12cd39d. 16 mistakes on purpose, all noticed.

## Last check (`review.md`, 876a84e) and the merges

* 0464cfb6 (`301-parameter-names`) and 1d217a07 (`301-import`) merged. One function, `.opal_rows_labelled()`, finds a label or
  one of several names of an estimate, for profiles, phases and jitter. ENGINE-SPEC section 6 has the paragraph of this
  branch, with the exception of the import (weight 0).
* Under the default preset a prior beside a weight above 0 is refused by the import's `setup_prior_random` alone.
* Phases: where those of the object are not those of its configuration, the object's count, as before.
* A list for one model year, and the warning on weight 0 for a fixed deviation: fixed.

Runs, all at the head 6ca2df7c with the merges: whole suite, `NOT_CRAN=true`, 221 files, 55,875 checks (sum of `nb`), no failure,
42 skipped. Extended tests, all 15 files that have some: no failure. `R CMD check` without tests and vignettes: 2 notes, as before.
Bundled models: to the last bit as at e12cd39d. 5 more mistakes on purpose, all noticed.

## Merge of dev and of #450

* `dev` 09672bb7 (names, benchmarks, memory setting) and 91d7a850 (`301-followups`, #450) merged. Conflicts: `R/opal-mcmc.R`
  (the memory setting and the full bias adjustment of sampled blocks both hold) and the message rows of CONFIG-SPEC (both kept).
* The bias adjustment of the draws is set before their checksum is made; changed afterwards, the draws are refused.
* New tests in `test-bias-adjustment-v7.R`: `laplace = TRUE` with another bias adjustment, memory setting on and off; the checksum.

Runs, all at the head d59695dd: whole suite, `NOT_CRAN=true`, 224 files, 56,164 checks (sum of `nb`), no failure, 42 skipped.
Extended tests, 15 files: no failure. `R CMD check` without tests and vignettes: 2 notes, as before. Not run again on this head:
the bundled models to the last bit, and the mistakes on purpose.

## Merge of dev ad188e19 (#448, #449, #450)

* Conflicts with the catchability unit (#302) in `R/init-from-names.R`, `R/opal-legacy.R`, `R/opal-setup.R` and ENGINE-SPEC: resolved
  as in 04503490 (`tmp-444-on-361`), the four files are the same. Two differences elsewhere: the line in `R/config-catchability.R`
  that set `deviation_map$r0`, a field that is gone, is removed (no effect); `test-catchability-unit.R` has one more test and one
  extended (start of catchability with fixed and shared deviations; `init_from()` with the unit and the bias adjustment).
* Order in `init_from()`: q of a 0.2.0 fit is converted before the bias adjustment of a fit is taken by name. No harm: such fits have
  no adjustment by name, so `cfg` keeps its own.
* Test f5a7e038 of #444's session taken (127db977); it fails when joint sampling uses the configured adjustment.

Runs. Whole suite, `NOT_CRAN=true`, at 08a59d48: 225 files, 56,510 checks (sum of `nb`), no failure, 42 skipped; the head 127db977
adds one test with 3 checks, and its file passes there. Extended tests, 15 files: no failure. `R CMD check` without tests and
vignettes: 2 notes, as before. Bundled models: to the last bit as at 6ca2df7c, and as at dev except io_yft with the default preset
(the constant -11.427). Benchmarks: A/B of `opaka_setup` and `io_yft_setup` against dev, 5 rounds, passes, peak memory 0.999 to 1.003
times that of dev; against the committed baseline `opaka_setup` allocates 1.057 times as much (dev 1.033; limit 1.10).

## Prepared for after #442: `tmp-361-next`

`tmp-361-next` 41211c3b = 127db977 + `dev` 250cbafb (#451) + 360-min-age a32a3eb2 (#442). When #442 is in `dev`, the merge of
`dev` into `361-bias-adjustment` has to give this tree.

With `dev` 250cbafb:

* CONFIG-SPEC: the rows `mcmc_deviation_*`, `mcmc_bias_adjustment` (#361) and `mcmc_draws_chosen`, `check_failed` (#451): all kept.
* No conflict, but read: the new check judges spawning biomass and depletion of each draw, and may judge earlier draws again. It
  takes the inputs of the draws, with the bias adjustment of each run, so nothing to change.

With #442:

* `R/opal-legacy.R`, what the 0.2.0 engine cannot do: both reasons kept (`deviations`, `min_age`).
* CONFIG-SPEC: `setup_parameter_value` of #442, `setup_share_conflict` and `init_from_no_rows` of #361 (the other side had not changed
  these), and the two new rows of #442. ENGINE-SPEC: both decisions of 2026-12-31 kept.
* No conflict, but wrong together: the messages `init_from_cv_rule` and `init_from_reference_ages` (#442) say that the values of the
  fit mean something else in `cfg`, also where `cfg` keeps fixed values of its own (`fixed = "keep"`, #361). They are now said only
  where `cfg` estimates one of these values, takes it, or already has it (`.opal_init_gets()`) *(proposed)*. Tests in
  `test-growth-cv-outside.R` and `test-min-age-imports.R`, which fail without it.
* Ages from 0 and from one step give the same inputs, objective and bias adjustment of sampled deviations, with deviations by step
  and by year, and with initial deviations (tried, no test).

Whole suite, `NOT_CRAN=true`, at 41211c3b: 232 files, 57,649 checks (sum of `nb`), no failure, 42 skipped.
Extended tests there, 15 files: no failure. Bundled models there: to the last bit as at a32a3eb2 (#442), except io_yft with the
default preset (the constant -11.427 of #361). `R CMD check` and the benchmarks were not run on it.
