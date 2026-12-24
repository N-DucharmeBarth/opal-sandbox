# Review of `release-0.2.4` at ac98f987 (base 898a3853, 0.2.3)

**Verdict: ready for the external review after small fixes. Nothing blocking.** Three things to fix, two of them in text. The numbers of 0.2.3 are kept. No call that worked on 0.2.3 stops with an error on 0.2.4, unless the user turns warnings into errors (S3).

"Verified" means that I ran it. Scripts and logs: `/tmp/claude-0/s/191430816612/scratchpad/r5/`. #369 and the version/NEWS/README commit are missing on purpose and are not reported. I wrote down S1 to S3, N1 and N2 before I read `notes.md` and `news-draft.md`; the text findings about those two files came after.

## Should fix

### S1. On Windows the old checksum is not accepted, and the new test fails there
`R/opal-fit.R:82-87` (`.opal_text_checksum()`), `R/opal-fit.R:122-130`, `tests/testthat/test-model-signature.R:10`

The checksum is the md5 of a text file written with `writeLines(..., file)`. On Windows this writes CRLF line ends (`?writeLines` says so), so the same `opal_model()` has another checksum there:

| | Linux, macOS | Windows (calculated) |
| --- | --- | --- |
| 0.1.5 to 0.2.3 | `2474a488ded56f0666bc51793ce127fb` | `aa398708a97d185c3bed357074a7b8bc` |
| this branch | `edd474ef83b700dd17ebdd15d6a3bcfc` | `4b96f17387d3a12be2fff771344c4d7f` |

Only the first column is in the list. A Windows user of 0.2.3 who reads their own fits with 0.2.4 therefore gets the warning that this commit is meant to remove, and `expect_identical(current, ...)` fails. CI has no Windows job (`R-CMD-check.yaml:26-28`), so it would not show this.

* Verified on Linux only: I wrote the text with CRLF, put that checksum function into the package, and read an object with the old Windows checksum: "The model implementation checksum differs from the saved object." I had no Windows machine.
* Reproduce: `sig.R` (checksums), `win.R` (warning).
* Fix: list both values for `current` and for `earlier`, and compare with `%in%`; the test does the same. Do not change how the file is written: that would change the Windows checksum again.

### S2. `len_mid` from the workspace is used without a warning, but the help and NEWS say that there is one
`R/length-grid.R:71` (`build && !identical(absent, "len_mid")`), `R/opal-object.R:770-772` (`?opal_build`: "a warning now says so"), `news-draft.md` ("`opal_build()` now warns")

If the data list has both edges but no `len_mid`, and the workspace has a variable `len_mid`, the model uses that variable and says nothing. Leaving the numbers as in 0.2.3 is right. The silence is not: this is the case the warning is for.

* Verified: opakapaka without `len_mid`, with `len_mid <- data$len_mid + 3` in the workspace. The start objective is 67666.732 instead of 67665.472, on 0.2.3 and 0.2.4, with no warning.
* Reproduce: `b.R`, "ws len_mid shifted".
* Fix: warn here too. Some models do not read `len_mid` (weight and selectivity at age), so say "the model may read it from your workspace". Otherwise correct the two texts.

### S3. NEWS does not say that the new warnings stop scripts that turn warnings into errors
`news-draft.md`, "nothing that 0.2.3 built, fitted or read is refused" and "They change no value"

With `options(warn = 2)`, or a call inside `tryCatch(warning = )`, these stop before the fit or the sampling, where 0.2.3 finished:
* `opal_fit()` with random deviations and an adjustment below 1 (also the bundled ramps);
* `opal_mcmc()` of any penalised fit with a ramp, which is a common way to work;
* `opal_build()` of a stored object with `-Inf` catch.

This comes with any new warning and needs no code change. The user should know it, with the class names, so that a script can muffle one warning: `opal_bias_adjust_below_one`, `opal_composition_no_catch`, `opal_data_catch_invalid`, `opal_data_length_grid_workspace`, and the message `opal_init_bias_adj_default`.

* Verified: `b.R` ("random b<1 fit warn=2", "-Inf warn2 build"), `c.R` ("mcmc warn2", "mcmc tryCatch(warning)").

## Nits

* **N1. The workspace warning is repeated.** `R/bias-adjustment.R:736` (`.opal_fit_start_classes`). It comes 4 times in one `opal_fit()`, 12 times in a profile with 3 points, twice in `opal_mcmc()`, and once more in `opal_report()` and `plot_catch()`. Verified (`g.R`). Give it once per call like the others, or add its class to that list for profiles and grids.
* **N2. The workspace warning is not always true.** `R/length-grid.R:45-50`. (a) If the element is in the list as `NULL` (`data["len_lower"] <- list(NULL)`), the model does not read the workspace: the build fails with "'*this' is not a valid 'advector'", after a warning that says it does. Without the workspace variable, 0.2.4 fills the vector. (b) If only the edges are in the workspace and all three vectors are missing, the warning names `len_mid` as read too, and the build stops with "object 'len_mid' not found". 0.2.3 failed in both cases, so this is no regression, and the advice in the warning helps. Verified (`k.R`, `b.R`).
* **N3. `opal_fit_object_not_rebuilt` is not in NEWS.** `R/opal-fit.R:1155`. A user of legacy fits with partly fixed random deviations can meet this new warning. One sentence is enough.
* **N4. "Gradient identical" is true up to rounding.** `R/opal-fit.R:117`, commit text, `notes.md`. Where `sigma_R` is estimated, the gradient can differ in the last digit (relative difference 4e-16) because the order of the calculation changed. Objective and report are bit-identical. Verified (`h2.R`). Say "the same up to rounding".
* **N5. `notes.md` ("For `main-into-dev`") and `plan.md` (step 8) are wrong about dev.** `opal_model()` on dev has the same checksum as this branch (`edd474ef...`), at 1e212697 and at b2fa93c0. The checksum list can go to dev as it is. Verified (`sig2.R`).
* **N6. `opal_grid()` checkpoints.** The last paragraph of the NEWS draft is right (verified: `reused` is `FALSE` for an object made again, `TRUE` for one read from a 0.2.3 file). It stands under "Documentation", where a user with long grids can miss it. Move it to the top.

## Answers to the eight questions

1. **Does the promise hold? Yes, with S3 as the limit.** 0.2.3 and the head, installed side by side:
   * Objective, gradient (two points) and report of opakapaka (penalised; random `rdev_y`; both blocks random), `opal_baseline` and the three bundled fits: `identical()`.
   * Each element of the data lists of opakapaka and a small model removed, or set to `NULL`, and each parameter removed: 237 cases. The only differences are the 12 for `len_lower`, `len_upper` and `len_mid`, which failed on 0.2.3 and build now.
   * Default opakapaka fits (multinomial and Dirichlet-multinomial): the same stored fit. A profile, a multistart, a grid and `-Inf` objects: the same values. OSA: the same residuals; `include` counts 1284 rows instead of 1476, as announced.
   * A fitted object and a legacy fit written by 0.2.3 read and evaluate the same. `opal_update()` with metadata only, or with the object's own data, keeps the fit.
2. **Does ported code call something `main` lacks?** I found nothing missing. I raised these myself: both length-grid errors, the workspace warning, no-catch compositions, bias below 1 (fit and MCMC), the `init_bias_adj_a` note, `-Inf` catch, and the refusals and the "refitted once" note of the two new functions. The others (not rebuilt, not settled, changed fixed deviations, Hessian not positive definite, recovery advice) were raised only by the test suite, which passes.
3. **Choices where `main` differs from dev.** All seven are right.
   * Legacy fit with fixed random deviations: right. The rebuilt model is used only if it agrees, and `simulate()` keeps the fixed value (0.2.3 stopped with an error). The warning is useful and comes once.
   * Length vectors in the workspace: right not to fill. The warning needs S2, N1 and N2.
4. **ac98f987: keep it, with S1 fixed.**
   * *Are the values the same for every kind of model?* Yes, up to rounding (N4). By reading: #356 only moves the two recruitment priors before the dynamics. They depend on the deviations and `sigma_r` alone, nothing changes those in between, and the new branch runs only inside `simulate()`. By running: the old and the new function on 18 kinds of model (three growth forms, SD form, lambdas, priors on deviations, random blocks, two seasons, a crashed stock (its objective is NaN in both, the penalty is the same), initial F, three composition likelihoods, estimated `sigma_R`).
   * *What does the checksum depend on?* Not on the R version (4.1.3, 4.5.3 and 4.6.2 agree), kept source references, byte compilation or the locale (C, UTF-8). So `load_all()` and the oldrel, release and renv jobs are safe. It does depend on Windows (S1), and on covr, which the test skips.
   * v0.2.0 to v0.2.3 all have the accepted checksum; v0.1.2 has another one and still warns. I did not check 0.1.5 itself.
   * If the checksum ever differs, the old warning returns; nothing is accepted by mistake.
5. **`methot_taylor_ramp()` and `opal_bias_adjust()`: correct.** On opakapaka `b_y` and `b_a` agree with my own calculation from the inverse Hessian within 2e-15. From an adjustment of 1, `B0` goes from 4740.5 to 4460.5 after one refit and 4463.1 when settled (3 refits): 0.06% apart, as the help says. The ramp gives -0.09%, as the help says. The result passes the check and can be saved and read. The refusals work: not fitted, random, lambda, prior, shared, no deviations, not converged, bad arguments. The default opakapaka fit (no Newton steps) is refused as not converged, with the right advice. Methot and Taylor, SS3 and r4ss are credited.
6. **Help sentences: true.**
   * 1/m, and the numbers for shared deviations (6.5% too low; `1/2 - s`; `(1 - 2s)(1 - s)`): derived by hand, they agree.
   * `sigma_R`: 0.212 when estimated on the bundled opakapaka data. I did not repeat the 12 simulated data sets.
   * `truncate`: with minimum bin 3 and maximum bin 13 of 15, both end bins hold 6 and 42 observed fish; predicted 6 and 42 with `"accumulate"`, 3 and 13 with `"truncate"`.
   * `simulate()`: 0.4% fewer fish on opakapaka; draws use `sigma_r` whatever the lambda; shared deviations are drawn separately; a prior on a random block makes it fail. I did not check the 5.1% of `io_yft_data`.
7. **NEWS draft:** correct apart from S2, S3, N3 and N6.
8. **Tests: good.** On existing tests of `main` only two expected texts changed, both with a reason. The tests left out need `opal_setup()`, `opal_from_legacy()` or #355. I broke the code in 19 places, one at a time; each time at least one test failed. The full suite (`NOT_CRAN=true`): 794 tests, 6647 expectations, 0 failed, 3 skipped, 22 minutes with other jobs on the machine. The new test files take 9 of these 22 minutes.

## Not run

R CMD check, the extended tests, the self-tests and benchmarks, `roxygenise()`, the vignettes, anything on Windows or macOS, and a real MCMC sampler (a stub was used). The `wcpo_bet` example of `?get_data` was run only through the tests.

---

# Second check: `local-369` at b09765e2 (three commits after ac98f987)

**Verdict: not quite clean. Nothing blocking; two small things to fix (T1, T2), both can be a few words or one line.** S1, S2 and N1 to N4 are fixed as ruled. The figures of the rounding message are right, and the prepared data are the same as in 0.2.3. Scripts are in the same folder as before.

## Should fix

### T1. The third way out is incomplete when `log_lf_tau` or `log_wf_tau` is estimated
`R/composition-schemes.R:460` (`.opal_dm_rounding_message()`, last entry of `ways`: "or use the multinomial: wf_switch = 1")

The multinomial does not use tau. A user who estimated it with the Dirichlet-multinomial, as the first way out tells them to, and then only changes the switch, keeps a parameter without information. The fit check fails: Hessian not positive definite, `log_wf_tau` "Bad". With tau fixed in the map the same fit passes. With the default and bundled maps tau is already fixed, so those users are fine.

* Verified on opakapaka with simulated weight samples, with one and with two fisheries (`ways.R`, `ways.log`, "way3 multinomial, map as for the DM"). For lengths the same step passed the check in this example, because `log_lf_tau` moved to 0; it still has no meaning there.
* Fix: add "and fix log_wf_tau in the map (NA)" to that line.

### T2. Your own optimiser: nothing warns about a length grid from the workspace
`R/opal-lifecycle.R:130` (`opal_attach_fit()`, `warn = FALSE`), `R/opal-object.R` (`opal_rtmb()`), `news-draft.md` ("The functions that build a model now warn about it")

`opal_obj()`, then `opal_rtmb()`, `nlminb()` and `opal_attach_fit()` is a documented route. On it the model reads the workspace and no call says so. At ac98f987 it did. The comment "`opal_fit()` has warned" is not true here. The numbers are those of 0.2.3. `-Inf` catch is silent there too when the check is off (this was already so).

* Verified: `w1.R`, "external route": 0 warnings, for all three vectors and for `len_mid` alone.
* Fix: in `opal_attach_fit()`, `.opal_build(x, warn = is.null(x$build))`. `opal_fit()` attaches an object that is built already, so it would still warn once. I did not try this change. Otherwise write in NEWS that `opal_rtmb()` and `opal_attach_fit()` do not warn.

## Nits

* **T3. Changing the switch after the preparation.** `prep_lf_data(data, wide)` followed by `data$lf_switch <- 3L` gives no message, although samples can be left out. 0.2.3 did say so there, because it printed its message for every switch. Verified (`n.R`). One sentence in the help or NEWS: give the switch to `prep_lf_data()`.
* **T4. "Combine length bins" does not always cure it.** The text says "no cure" only where `var_adjust` or a cap was used. If the counts in `lf_wide` were scaled down before the call, the function cannot know it. Eight samples of 5 fish made from 200: 100% of them above 5% on the fine bins, still 87.5% with bins three times wider, silent only with bins five times wider. Verified (`n.R`). "Can help" would be true for all.
* **T5. The class of the rounding message is not in NEWS.** `opal_setup_dm_integerization` is in the help only. Add it beside `opal_init_bias_adj_default`.

## Answers

1. **Fixes of the first review: right, except T2.**
   * *Once per call:* yes for `opal_build()`, `opal_fit()`, a refit, `opal_profile()`, `opal_multistart()`, `opal_jitter()`, `opal_grid()`, `opal_mcmc()` and `opal_read(rebuild = TRUE)` of built and unbuilt objects.
   * *True each time:* yes. No warning for an element that is `NULL`, for a complete list, or where the grid is filled; "may read" for `len_mid` alone; no warning before the build that fails without midpoints.
   * *Missing elsewhere:* `opal_check()`, `opal_report()`, `opal_osa()`, `opal_diagnose()` and the plots say nothing. That is right, as the object came from a call that warned, except on the route of T2.
   * *`NULL` elements:* I found no call of 0.2.3 that changes. The model did not look such an element up in the workspace, so it failed there if it needed it, and gives the same value now if it did not.
   * *Checksums:* both values are in both lists, and they are the ones I calculated.
2. **Rounding message: right, except T1.**
   * *Figures:* compared with my own calculation from the raw counts (own pooling, cap, adjustment and allocation of whole fish) on 1,500 random inputs, lengths and weights, one to three fisheries. 992 gave a message. Fisheries, sizes, shares, losses and samples left out agree in all but 4, where only the last printed digit differs (66.25% shown as 66.2 or 66.3).
   * *Ways out:* full counts and the multinomial, for lengths and weights with one and two fisheries: no message, the optimiser converges, and the check passes if tau is mapped as T1 says. Estimating tau for a fishery without samples makes the check fail for weights, so that half of the first way is needed. Combined bins: also silent and fitted, but in that example the fine bins were already silent; the cure itself is shown by `n.R` and by the package's test.
   * *Against 0.2.3:* the same 1,500 inputs, `opaka_quickstart_inputs()`, and 165 odd or incomplete ones (each data field removed, `NULL`, `NA` or cut short; odd switches; long, list and empty input): data lists, errors and warnings are `identical()`.
   * *Old message:* gone; nothing in `R/`, `tests/`, `vignettes/` or `man/` uses its text. The fields `*_dm_zero_n_f` and `*_dm_zero_weight_f` are still there. 0.2.3 did print it for all three switches, as NEWS says.
   * *Removal flags:* `prep_lf_data()` sets them all to 0, as before, so the length message names every fishery in the data. That is what the likelihood then reads.
   * *Tests:* 17 changes to the code (12 for this message, 5 for the fixes), one at a time; a test failed each time. Without a change all pass.
3. **NEWS draft:** true and clear, with T2, T3 and T5 open. The entry that waits for #369 is right. The `suppressWarnings(..., classes = )` example works, also with `options(warn = 2)`.

## Not run

The full suite at b09765e2 (only the files `length-grid`, `model-signature`, `prep-lf`, `prep-wf`, `composition-schemes`, `dm-rounding-message`, `spec-369` and `spec-338-catch`), R CMD check, the extended tests, `roxygenise()`, Windows.

---

# Third check: `release-0.2.4` at f06ac44b (last pass before the version commit)

**Verdict: clean. Nothing blocking and nothing to fix in the code.** The comparison with 0.2.3 shows no change of results. Two small points on the NEWS text (U1, U2) and one optional nit (U3). The head was installed anew. Scripts and logs: `/tmp/claude-0/s/191430816612/scratchpad/r5/` (`runfin.sh`, `runfin.log`, `cmpfin.R`, `cmp2.R`, and the folder `r3/`).

## Findings

* **U1 (minor, NEWS, "New functions").** The list of fits that `methot_taylor_ramp()` and `opal_bias_adjust()` refuse does not name a fit that has not converged. A user is likely to meet this one first. The default fit of the opakapaka quickstart model is refused: largest gradient 0.00577, limit 0.001. After `opal_fit(fit, newton_steps = 2)` it works. The error says what to do, and `?methot_taylor_ramp` says it too. Suggested: "Both need a converged fit (`newton_steps` helps), and refuse fits the formula does not apply to: ...". Verified for `methot_taylor_ramp()` (`r3/t2.R`); by reading for `opal_bias_adjust()`, which uses the same check.
* **U2 (nit, NEWS wording).**
  * Take out the two pairs of "WAITING FOR #369" / "END OF #369" comments, and fill in the date.
  * Rewrap the long line in the first paragraph ("New are two functions ...").
  * "The functions that build a model now warn about it, and `opal_attach_fit()` for an object that is not built" is true but hard to read. Suggested: "The functions that build a model now warn about it. With your own optimiser, `opal_attach_fit()` gives the warning."
  * "opal's new engine, now in development" is not explained to a user of 0.2.3. The sentence is true as a plan: opal's `dev/DESIGN.md` on dev (line 1003, decided 2026-12-22) says that the default preset of the new engine does not round. "Is planned to fit" would be safer than "will fit", as it is not built yet.
* **U3 (nit, optional).** With your own optimiser and `opal_attach_fit(check = FALSE)`, `-Inf` catch in a stored object gives no warning. 0.2.3 gave none either, but NEWS says such an object "still builds, fits and samples, now with a warning". Verified (`r3/t2.R`). Leaving it is fine.

## Answers

1. **New since b09765e2: right.** T1, T3, T4 and T5 are done as ruled.
   * *T2: the author's version is right, and better than mine.* Mine does add a second `-Inf` warning to the one of the check (I ran it). With the author's version the workspace warning comes once with your own optimiser, for all three vectors and for `len_mid` alone. Attaching again to the fit gives none, and neither does `opal_attach_fit()` on an object of `opal_build()`, which has warned already. All other functions warn as often as before.
2. **#369 on dev (8e71f5f1) against the port: nothing is missing for direct calls.**
   * The rule and the calculation of the figures (`.opal_dm_rounding()`, `.opal_dm_rounding_read()`) are the same code. What dev has more is for configurations: fleet names, printed `weights()` and `parameter_values()` calls, the cap of an import, and switches given by name.
   * The port says more in four places: tau fixed in the map; "can help"; `lf_var_adjust` and `lf_cap` only where they were used; and the sentence on giving the switch in the call. dev can take these over with `main-into-dev-0.2.4`.
   * dev's specification tests that are not in the port use `opal_setup()` or a configuration.
3. **Against 0.2.3: no result changes.** Compared exactly (`identical()`, or `all.equal()` with tolerance 0), except where noted.

   | Compared | Result |
   | --- | --- |
   | Bundled models (opakapaka penalised and with random effects, `opal_baseline`): objective, gradient, report | identical |
   | Stored fits of the package (`assessment_example`, `io_yft_age_sf_fit`, `opaka_quickstart_fit`), read and rebuilt | identical |
   | 237 models with one data field or parameter removed, or a data field set to `NULL` | the same, except 12 without a length grid: 0.2.3 failed, 0.2.4 builds them (#357) |
   | Default fits of opakapaka, multinomial and Dirichlet-multinomial | identical apart from run times |
   | Profile, multistart, grid, projection, MCMC with a stub sampler | same values; the profile's fits also differ in signature, target identity and time stamps, as expected |
   | OSA residuals | same sum and number of residuals; `include` is `TRUE` for 1284 rows instead of 1476 (#349, in NEWS) |
   | Object and legacy fit saved by 0.2.3, read by 0.2.4 | same values |
   | Grid checkpoints of 0.2.3 | used when `x` is read from the file; fitted again, with the same results, when `x` is made anew (as NEWS says) |
   | `prep_lf_data()`, `prep_wf_data()`: 1,500 random and 165 odd inputs | data lists, errors and warnings identical |

   * Calls that end differently do so as NEWS says: the new warnings, which become errors with `options(warn = 2)`; and `simulate()` with random deviations, which failed and now works.
   * The figures of the rounding message again agree with my own calculation, except the last printed digit in 4 of 1,500 inputs (ties).
   * `mcmc_fit` and `opaka_mcmc_fit` are not files for `opal_read()`; both versions refuse them with the same error.
4. **NEWS draft:** true, clear and complete for a user of 0.2.3, with U1 and U2.

## Not run

The full suite, the extended tests and R CMD check (as asked), `roxygenise()`, the vignettes, Windows or macOS, and a real MCMC sampler.

---

# Fourth check: the port of #380, `local-380` at ba06fa53 (one commit on f06ac44b)

**Verdict: clean, no findings.**

* **No result changes.** 3,000 random calls of `prep_lf_data()` and `prep_wf_data()` (three likelihoods, both tails, own and native bins, cap, `var_adjust`, removed and kept fisheries; about 450 with a data field missing, `NULL` or `NA`) give `identical()` data lists, errors and other warnings to f06ac44b. The data lists are the model's only input that this commit touches, so objective and report cannot change.
* **The warning** came in exactly the 836 complete calls where my own rule says so, with the same fisheries, shares and ends of the range.
* **Text and help:** true and clear. Both ways out are arguments or steps that exist in 0.2.4. The help says that samples on their own bins are not concerned and that a list prepared earlier is not checked. The figures are those of the brief; I could not compare them with issue #380 (no access).
* **Names of dev:** none left in code, help, vignette or these tests (`opal_setup()`, `opal_from_legacy()`, `weights()`, `cfg`, the options). The class `opal_setup_truncate_tails` keeps dev's name, as `opal_setup_dm_integerization` does.
* **Tests:** `test-truncate-tails.R` (29), `test-spec-380-truncate-tails.R` (64) and `test-composition-schemes-prep.R` (168 expectations) pass.
* **NEWS:** the entry and the class in the table are right.

Not run: the full suite and R CMD check (running elsewhere), `roxygenise()`. Scripts: `/tmp/claude-0/s/191430816612/scratchpad/r5/t380/` (`pf.R`).

---

# Fifth check: the fixes of the Gemini review, `tmp-024-gemini-fixes` at 3cd56619 (`8012cb8d..3cd56619`), and the help text 4a63d2f2

**Verdict: good to release. No blocker, no result differs, nothing that ran with 0.2.3 stops.** Y1 is worth fixing before the release, because a class name is hard to change later. Y2 to Y5 can wait.

## Findings

**Y1 (small, fix before the release). One class now has two meanings.** `opal_bias_adjust_random` is the new name of the warning (adjustment below 1, or above 1/m). It was already the class of the *error* with which `methot_taylor_ramp()` and `opal_bias_adjust()` refuse a fit with random effects (`R/bias-adjustment.R:99` and `:713`). `tryCatch(..., opal_bias_adjust_random = )` around `opal_bias_adjust()` catches both. NEWS says "Each new warning has a class of its own". Both are new since 0.2.3, so a rename costs nothing now, for example the error to `opal_bias_adjust_random_effects`. `tests/testthat/test-bias-adjustment.R:107-108` name the error's class.
Reproduce: `tryCatch(opal_bias_adjust(fit_with_random_rdev), opal_bias_adjust_random = class)` gives `"opal_bias_adjust_random" "opal_condition" "error" "condition"`.

**Y2 (minor, not new in this diff). "Below 1" is also said where another lambda is on the deviations.** With `lambdas$rec = L`, the prior variance of a deviation is `sigma_R^2 / (L m)`, so the right adjustment is `1 / (L m)`. For `L = 2` and `b = 0.5` (right) opal warns and asks for 1; for `L = 2` and `b = 1` (too high) it says nothing. The new "above" part is limited to a lambda of 1; the "below" part is not. The simple way out is the same limit for both. The general way is to compare with `1 / (L m)`. The help limits its statement to a lambda of 1, so it is right. The same holds for a prior in `data$priors` on the deviations, which neither part looks at.
Reproduce: `opal_example_inputs()`, `rdev_y` free and random, `data$lambdas <- list(rec = 2)`, `data$bias_adj_y <- rep(0.5, 12)`, `opal_fit()`.

**Y3 (nit). A rounded 1/m warns.** The tolerance is 1e-8, so `b = 0.333` for three shared steps gives "Bias adjustment below 1 ... mean 0.333". A tolerance of about 0.01 would do.

**Y4 (nit). Two odd inputs on which the no-catch check is silent although the model fits them.** (a) `first_yr` or `first_yr_catch` as a 1x1 matrix, an array or a `ts`; `as.vector()` would do. (b) The Dirichlet-multinomial with `lf_n_fi` set to `NULL`, where the likelihood reads only `lf_n_int_fi`. `prep_lf_data()` makes neither.

**Y5 (nit). Text.** `release/news-draft.md` still has the old class `opal_bias_adjust_below_one` (lines 96 and 106) and the old description. If the GitHub release text is made from it, copy NEWS.md instead. In opal the old class name is gone; only the internal function names keep "below_one". One line of NEWS.md is overlong ("about such an object, which cannot be built, and ...").

## The questions

1. **Nothing stops, no result differs.** 2,679 short fits of altered `opal_example_inputs()` with 0.2.3 and with this head: 47 data fields and the map, about 30 changes each (character, fraction, factor, logical, names, class, list, data frame, repeated, reversed, NA, negative, 0, removed, `NULL`, complex, matrix, array, date, Inf, huge, one value, empty, `ts`, `I()`, raw, hexmode), for three likelihoods and shared random deviations. 1,616 run in both with identical objective and optimum, 1,057 fail in both, 0 fail only in 0.2.4, and 6 run only in 0.2.4 (`len_lower`, `len_upper` or `len_mid` absent). No warning other than opal's new ones differs.
2. **No silence on good data.** Among the 1,622 that run, the no-catch warning is missing only where the change removes its cause, for a data frame as catch, and for Y4. `.opal_informing()` lets interrupts through and hides only errors and warnings of the check itself. The user's own code does not run inside it.
3. **Subscripts.** Against the flat predictions in the model's report (`lf_pred_row`): 600 random models with fractional steps, lambdas of 0, removal switches 0 to 2, samples of size 0 and a later first year of catch. The number of samples agrees in all 600 (105 of them with such samples). Factors, logicals, negatives, 0 and NA are in the sweep above. A step of 1e9 costs no time or memory.
4. **`.opal_fishery_fitted()`** agrees with the likelihood for each switch and lambda in those 600 models. An unreadable field counts as fitted, so at worst it warns too much; the likelihood itself fails for a switch of NA.
5. **The 1/m rule is right.** The recruitment prior counts each copy, so a deviation that m steps share has variance `sigma_R^2 / m`. Drawing six pairs with that variance (4,000 draws, `sigma_R` 0.4) gives mean recruitment of 0.954 of the deterministic value for `b = 1` (theory 0.961, Monte Carlo error about 0.005) and 1.001 for `b = 1/2`. Partly shared groups, fixed elements and shared initial deviations get the right m. Deviations that are not shared, or are penalised, do not get the new part, so an ordinary annual model does not. The branch's own test covers the bundled models; I read it but did not repeat it.
6. **`opal_bias_adjust()`.** A converted legacy fit whose optimum is 1e-10 or 9e-9 outside a lower or an upper bound is refitted. The result lies inside the bounds, and building, fitting, updating, multistart, jitter, saving and `opal_read(rebuild = TRUE)` work, also with an empty cache. `opal_profile()` works too; at the upper bound it refuses profile values beyond the bound, as it should. The workspace and catch warnings come once per call, not once per refit. For adjustments that are all 0 and priors of weight 0 I read the code and the new tests and found nothing wrong; I did not test them separately.
7. **NEWS and help** agree with the behaviour, apart from Y1 and Y2. Reading, converting or saving a legacy fit now gives the workspace warning once. `opal_from_fit()` followed by `opal_fit()` gives it twice, because these are two calls.

**4a63d2f2 (help of `opal_profile()` and `opal_mcmc()`): true for this branch.** `do_dynamics()` takes `sum_F <- sum(F_f)` over all fleets of the time step, whatever ages they catch, and penalises `1 - sum_F` with `posfun()`. When `log_B0` is lowered, the penalty starts while the largest harvest rate at age is still 0.88 (`opal_baseline`) or 0.73 (`opal_example_inputs()`). I did not reproduce the figures of the commit message (109 and 0.49 for a shift of 0.05): at the bundled starting values and at my fit of `opal_baseline_data` the penalty is 0 for that shift. They are not in the help.

## Comparison with 0.2.3

| What | Result |
| --- | --- |
| Bundled models and stored fits | identical, except that the version notice names 0.2.4; `mcmc_fit` and `opaka_mcmc_fit` are refused by both with the same error |
| 237 altered models (149 opaka, 88 small) | 225 the same; 12 (length grid absent or `NULL`) failed and now build |
| 2,679 altered inputs, short fits | 1,616 identical, 1,057 fail in both, 6 now run, 0 newly fail |
| Default fits, profile, multistart, grid, OSA, projection | identical apart from times and version fields; the `include` column of `opal_osa()` as in NEWS (1,476 to 1,284) |
| `prep_lf_data()`, `prep_wf_data()`: 1,500 random and 165 odd inputs | identical |
| 3,000 more `prep_*` calls, against the stored run of my #380 check, not against 0.2.3 | identical |

The remaining differences are the new warnings, and calls with `options(warn = 2)` or `tryCatch(warning = )` that stop at them, as NEWS says. One run of the sweep hung in 0.2.3; the same inputs passed when repeated, and 0.2.4 did not hang.

Not run: the full suite and R CMD check (running elsewhere), `roxygenise()`, the vignettes, a real MCMC sampler, and any code at 4a63d2f2 (text only). Scripts: `/tmp/claude-0/s/191430816612/scratchpad/r5/g4/` (`g.R` and `gc.R` sweep, `t.R` and `t1.R` checks, `st.R` 1/m, `pp.R` penalty).

**Addendum, a582724a (read only, nothing run): right and complete.** Y1 to Y3 are fixed: the class `opal_bias_adjust_value` is used in the code, NEWS and all tests of the warning, `opal_bias_adjust_random` remains only for the error, a lambda other than 1 (`rec` or `init_rec`) skips both directions, and 0.333 for three steps is accepted.
18306387 has the same diff as 4a63d2f2, without the figures I could not reproduce. Y4 stays open as a nit, as decided.
