# #301, last part: review of the import and of the benchmarks

Heads: `tmp-301-import` 8db54c7c, `tmp-301-benchmarks` 8085efe7, both against 8f3582cd. R 4.6.2, installed libraries, every number
below from my own runs unless it says otherwise. **1 blocking, 3 should fix, 7 nits, 3 questions of design.**

## Blocking

**1. `setup_prior_random` stops models that ran and were right** (`R/opal-setup.R:262`). It takes every parameter with `random = TRUE`
and a prior, without asking whether the parameter has another density. Two cases, both `opal_setup(cfg, engine = "event_walk")`,
default preset:

* *A random effect that is no deviation.* Catchability with `random = TRUE` and a lognormal prior (1, 0.5). The base fits it: objective
  0.4010, converged. Now: "'catchability' has 1 elements that are random effects and have a prior as well: two densities for one
  deviation. Remove the prior". There is one density, the prior. After the advice the model runs with none (objective 0.1673): the
  integral is over a flat q. The same with `B0`, `steepness` and `sigma_r`. ENGINE-SPEC section 6 speaks of deviations only.
* *Deviations whose own term has weight 0* (`weights(cfg, "recruitment", lambda = 0)`) and a normal prior (0, 0.6), sigma_r 0.6. On
  the base this is the same model as the usual one, to every digit shown: start -1.506216, optimum -2.029175, log B0 7.430131. Now it
  stops, and after the advice the start fails: "Newton failed to find minimum". Here the code follows the letter of section 6; its
  reason ("the deviations have their distribution already") does not hold.

*Fix, tried:* count only `recruitment_deviation` with the weight of `recruitment` other than 0, and `initial_deviation` with that of
`initial_recruitment`. The double density is still refused, the cases above pass. The sentence in section 6 needs the same condition.
No test has either case.

## Should fix

**2. The import branch uses up the limit of the memory job.** `opaka_setup`, `mem_alloc_bytes`, through the harness, identical in three
fresh processes: base 13,757,088 (1.0908 of the baseline), import 13,854,376 (**1.0986, limit 1.10**). My machine gives 0.9998 for the
baseline's own commit. The hosted value in the notes is 0.004 higher than mine for about the same base (1.095); with that the import
would be at 1.103 and fail. Renew the row in the benchmarks pull request and merge that one first. See "`opaka_setup`" below.

**3. The advice of `legacy_creep_order` does not always work** (`R/opal-legacy.R:232`). It looks at year and month, but says "sort
`data$cpue_data` by `ts`". `io_yft`, creep 0.01, a second value of index 1 in step 85, month 1, written below that of month 2: the
message comes; after `order(ts)` it comes again and the engines still differ (15239.1301 and 15239.1987). With `order(ts, month)` it
is gone and both give 15239.1987. Say "by `ts` and `month`" (text, CONFIG-SPEC row, test).

**4. Mistakes that no test notices.** Run against `test-messages-v7.R`, `test-opal-setup-catalogue.R`, `test-engine-walk.R` and
`test-make-tape.R` (import; the ids of the new messages stand in no other test file) and `test-benchmark-walk.R` and
`test-performance-gates.R` (benchmarks):

| Mistake | What is missing |
|---|---|
| creep that is estimated from 0 gives no message | a case with `estimate = TRUE`, `init = 0` |
| order of creep by year only | the case of finding 3 |
| a random deviation that is held (`estimate = FALSE`) counts for `setup_prior_random` | one held element |
| `setup_weight_of_selected` also for a weight by length | a version with basis "length" (the code is right) |
| legacy mortality message compares with the bin at the wrong end | the message itself, not only `.opal_format_apart()` |
| one unused fleet with weight samples frees all | two fleets, one used (the code is right) |
| 20 instead of 5 evaluations of the case with random effects | the number of evaluations; it sets the time of the check |
| `bet_walk_fit` without its limit of 40 iterations | which fit function it takes |

## Nits

5. `setup_weight_of_selected` also comes for a curve that takes everything (logistic with l50 = 1 cm), where nothing is wrong.
6. Its text is right but leaves out what follows. Proposal: "Weight is given at age only. {fleets} take the longer (or shorter) fish of an
   age class, but their catch is weighed with the mean weight of the class. If they take the longer fish, too many fish are removed for
   a catch in tonnes. Give biology() `length_weight` as well as `weight`." It also names versions, not fleets.
7. "has 1 elements" in `setup_prior_random`.
8. A stock whose other classes have 4e-10 of the spawning output (fecundity 1, 1e-9, 0) passes, with "the youngest age class, 100% of
   the unfished spawning output". The limit of the error is 1e-12.
9. `notes.md`: "119 random recruitment deviations"; the case has 75.
10. CONTRIBUTING, "each value or gradient optimises them": the measured calls start at the optimum of a point 1e-10 away (2 joint
    gradients, 3 Hessians); after a move of 0.01, 5 and 5. A slower inner search would hardly show. Say so.
11. CONFIG-SPEC, row `setup_spawning_youngest`: "R23). with" needs a capital.

## Questions of design

* Random deviations with the weight of recruitment 0 and *no* prior pass set-up and fail at the start. Should set-up refuse those?
* A configuration of one's own with unsorted index rows and creep differs between the engines too (67885.95 and 67885.92 when creep is
  given after the import), and nothing says so. Worth a message until #309?
* `wcpo_bet` ships with a catch of -1, so every import of it now gives `legacy_catch_negative`. True, but is the datum to be corrected?

## `opaka_setup`: where the 9% come from

Harness, bytes allocated against the baseline of ca85ff29 (cumulative at each merge):

| after pull request | ratio | step |
|---|---|---|
| 419 (likelihoods) | 1.010 | +1.0 points |
| 422 (#316, hardening) | 1.033 | +2.2 |
| 428 (objects) | 1.039 | +0.6 |
| 431 (curves by partition) | 1.057 | +1.9 |
| 434 | 1.058 | 0 |
| 436 (#427, gaps) | 1.087 | +2.9 |
| 437, 438 | 1.085 | -0.2 |
| base of these branches | 1.091 | +0.5 |
| import | 1.099 | +0.8 |

By function (warm call, kB): tables of the new engine for the diagnostics +387, marking names as UTF-8 +231, parameter table +164, structure +132,
composition bins +89. It is spread over checks that were wanted, about 1 MB in all, and the time has not grown (0.24 s then, 0.23 s
now). **Renew the baseline row**; leaner code is not worth a change. If something is to go, `.opal_mark_utf8()` could leave plain ASCII
columns alone.

## Benchmarks

* **Same model:** Opakapaka, IO yellowfin and bigeye give the same objective (13 digits) and gradient (within 2e-11) on both engines.
  The tape is new at each build; the parameters change at each call; the first value is asked for.
* **The gate:** local A/B with five rounds and an engine slowed heavily on purpose: all four timed cases fail on time (2.54, 2.09, 1.91,
  2.02 times) and tape size; `opaka_gr` (0.2.0) passes. I did not try a small slow-down; the 1.21 to 1.40 in the draft are from hosted
  runs whose logs I could not read.
* **Time:** acceptable. The step grows by some 40 to 50%, the job by 28% as the draft says, within the third allowed. The slowest
  machine has 7 of 30 minutes left, so nothing more fits.
* Ten mistakes on purpose, eight noticed.

## Simpler (three)

1. Take `opaka_walk_fn` off pull requests: the gradient contains it, the reason already given for IO yellowfin. The saving is not measured.
2. `.opal_setup_check_prior_random(cfg, inputs, issue)` does not use `inputs`.
3. `.opal_forms_text()` splits labels at " of " that `.opal_form_label()` has just pasted; both could read the table of versions.

## Checked and found right

* **Messages on sound models:** none of the six ids on Opakapaka, `opal_baseline`, `io_yft` (both engines) or the ten stored fits that
  import; `wcpo_bet` has the catch of -1 only. The other stored fits of the case studies do not import (#308).
* **`random = NULL`, base against import, all `identical()`:** objective, gradient, Hessian, report (Opakapaka and `opal_baseline`, as lists
  and configurations); with random effects; with `makeadfun_args`; the stored object without its provenance; a fit and its
  estimates; the table of a multistart from three starts; what MCMC gives the sampler; 50 draws with one seed.
* **Catch below 0:** the 0.2.0 engine gives the same objective for -1 and 0, as the message says; NA, whole numbers and a fleet with
  nothing else work. **Creep:** no message for sorted, interleaved or incomplete series, and the engines agree there.
* **Spawning:** only the youngest class, or none, stops. **Weight samples:** used, weight 0, no row, `use` NA or one of two fleets used
  all stop without `length_weight`; out of use they pass, and report and fit run.
* **Stored fits:** ten, relative difference at most 4.7e-15, as claimed.
* **"Done before", five tried, all true:** conflicting priors on a shared value (new engine only), `length_grid_tails` in `opal_compare()`,
  inputs checked in `opal_check(scope = "mcmc")`, `opal_tune_sigma_r()` and `opal_bias_adjust()` refuse, catch not taken is found.
* **Mistakes on purpose, import:** 22, of which 16 noticed (corrected, see the check of the fixes).
* **Tests run:** 12 files, 2,925 checks, 0 failures, 2 skipped.

## Not checked

Whole suite, extended tests, `R CMD check`, Windows and macOS, hosted runs and their logs, the new messages with several partitions, a
fit under the slowed engine, the numbers in the help of `weights()`, and the text of the issues behind the gate labels.

# Check of the fixes

Heads: `tmp-301-import` d806760d, `tmp-301-benchmarks` d60d0906, against dev 0e9e676f. **Findings 1 to 4 and 7 to 11 are fixed; 5 and 6 brought
two new points that should be fixed (A, B) and one nit (C).** The benchmarks are ready.

**Correction of the first review.** The mistake "`use` ignored" of finding 4 had changed another line with the same text. Placed
rightly, the first tests notice it too: 6 of 22 mistakes were unnoticed, not 7. "One unused fleet frees all" was real.

## New

**A, should fix. Set-up stops with an internal error for a curve that is 0 on all length bins** (`.opal_selected_longer()`). Two fleets,
weight at age, bins 20 to 145 cm, logistic with l50 = 400 and a width of 1: "values must be length 1, but FUN(X[[1]]) result is length 0".
The base sets the model up, says that l50 lies outside the bins, and gives a finite start. All of `taken` is 0, so every change is NaN
and `which.max()` has no result. Such a start is poor, but the user no longer sees why. Skip the curve when `max(taken)` is 0, with a test.

**B, should fix. "Longer" or "shorter" is often the wrong way round.** The side comes from the one class with the largest change, mostly a young
one of which few fish are caught. I took the bundled models' own curves, growth and mortality, unfished numbers and a weight of
length^3, as if weight were given at age. Of 46 selectivities of catches, all 46 are named, and 12 with the side opposite to the
error in weight per fish (where that is over 1%; 6 over 5%):

| fleet | message | weight per selected fish against the mean at age |
|---|---|---|
| `opal_baseline` fleet_12 | longer: too many fish removed | -19.9%: too few |
| `io_yft` fleet_02, fleet_03 | longer | -8.1%, -7.9% |
| `io_yft` fleet_06, fleet_10 | longer | -5.8%, -5.6% |
| `opal_baseline` fleet_04 | longer | -5.7% |

A dome takes the longer fish of young classes and the shorter ones of old classes, so one word per fleet cannot be right. This
goes back to my own proposal of a text, which had one direction. *Simplest fix:* leave the side out, which also shortens the code:
"{fleets} select by length within an age class, but the catch or index is weighed with the mean weight of the class, so too many
or too few fish are removed for a catch in weight. Give biology() ...".

*The two limits.* They keep a curve quiet that takes everything (l50 = 1, 30 and 40 cm: no message), which is their purpose. Among real
fleets they separate nothing: 13 of the 46 have an error below 1% and are named as well. Acceptable for a message; no finer rule is worth it.
On the bundled models and the case studies as they are the message cannot come: they have the legacy preset.

**C, nit. Three mistakes no test notices:** `initial_deviation` left out of `setup_prior_random`; its weight read from `recruitment`; creep
said at set-up for a configuration that was never imported. The code is right in all three.

## Checked

* **1:** "prior only" equals the usual model again (start -1.506216, optimum -2.029175, log B0 7.430131). With random recruitment and initial
  deviations and a prior on both: weights 1/1 names both, 0/1 the initial ones only, 1/0 the recruitment ones only, 0/0 passes. A prior on just
  the one whose weight is 0 passes. Legacy preset passes. Two that share a value count as elements (5); held ones do not (3).
* **2:** only the row of `opaka_setup` changed in the baseline. Against it, here: benchmarks 0.996, import 1.010. The order of merging
  in the draft is right.
* **3:** sorted by `ts` and `month` the message is gone and the engines agree (15239.1987). Set-up says it for creep given after the import.
* **4:** all seven other unnoticed mistakes are noticed now. Of 18 mistakes in the import 15 are noticed (C), of 5 in the benchmarks all.
* **The case that went** is `opaka_walk_fn`. The gate is still good for models with random effects: `opaka_random_walk_gr` stays, and the
  memory job has its build and value. Local A/B with 15% more operations on the deviations: both Opakapaka cases fail, on tape size;
  time (1.14 for the random case) stays within its interval on my busy machine. What it cannot see, a slower inner search, now stands in CONTRIBUTING.
* **Drafts and NEWS:** true, but for "names the fleets that take the longer or shorter fish" (B); NEWS then needs "takes the longer fish"
  changed as well.
* **Tests:** 10 files, 2,892 checks, 0 failures, 1 skipped. Not run: whole suite, extended tests, `R CMD check`; hosted runs not read.

# Last check of the import before the pull request

Head 9ee34a05: the commits a322c96c and 9ee34a05, compared with their merge bb2d9cb0 (67ff9d03 with 0d78cec3). **Nothing found that stops the
pull request; three nits.**

## Point 3, the order of index rows with creep

* **Fuzz:** 282 random imports of Opakapaka: rows sorted, shuffled, reversed within a step or with two neighbours exchanged; 0 to 4 further values in a
  step, in other months; model years from January, April and October; creep in none, one or both indices; one index switched off in about a third, all
  indices in a tenth. In **every** case the message at set-up came exactly when the engines differed (98 with, 184 without), the import said the same, and
  the 0.2.0 engine gave the objective of the source list **to the last bit** (compared where no index was switched off).
* **The change of results is right.** An own configuration (legacy and default preset) with values of August and March in one step, in this order, and creep 0.1:
  before 0.9940 on the 0.2.0 engine and 0.4842 on the new one; now 0.4842 on both, which is also the value of the sorted table, before and now.
* **Every other model is identical.** What the 0.2.0 engine gets, `identical()` before and after: the four bundled models as they are, with rows reversed, with creep,
  with both, with an edited SD, and with a row left out (with and without creep and reversal); five stored fits of the case studies (EPO bigeye, North Pacific swordfish); own
  configurations with sorted rows. For rows out of order in a step *without* creep the rows now stand in order of time, and the objective is the same to the last bit.

## The other points

* **2:** samples outside the calendar need no `length_weight`, and the model gives a finite start; one inside, or of another fleet, does; weight 0 does; the
  0.2.0 engine asks as before.
* **4:** a fleet that takes everything is not named beside one that selects; the pairs work on made-up inputs with two partitions (the test).
* **5, 6, 10:** no spawning output at all stops both engines; only the youngest class stops the new one alone; 0.995 reads "over 99%", 0.9949 "99%"; a mortality
  of 0 gives its own error only. **8:** the help names the three messages.
* **Question 1:** random effects that are all held give the new engine none, and the same value as a model without them.
* **`opaka_setup`** allocates 1.034 of the new baseline row (1.009 before these commits; limit 1.10): the curves of point 5. No action needed.
* **Draft and NEWS** name the change of results and where it applies. Both true.

## Nits

1. Two of 18 mistakes on purpose are not noticed: biology paired with every curve, and fleets named by their curve alone. They matter only for a biology that changes with
   time, which set-up refuses for now. A test belongs with that stage.
2. `.opal_legacy_cpue_keys()` and `cpue_keys` in the record of an import have no reader any more. They can go with #309.
3. An import whose rows are out of order, with creep, changes to order of time as soon as an index row is added or removed. The results of the 0.2.0 engine then change
   without a word. This was so before; the message at import is the only sign.

**Tests:** 10 files, 17,433 checks, 0 failures, 2 skipped. Not run: whole suite, extended tests, `R CMD check`. Point 1 is for #361 and was not looked at.
