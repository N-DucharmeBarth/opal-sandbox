# Pre-PR review of #379

Head `8c6d7bfc`, base `upstream/dev` `b2fa93c0`. Report only; nothing was pushed to the fork.
**4 blocking, 8 should-fix, 7 nits, 1 design question.** All findings were run on the head unless marked otherwise.

"Repeat" means the test author already has a test for it in `tmp-379-spec-tests` (`test-spec-379-findings*.R`). I found the case before I read those files. They are not on the pull request branch, and the head still fails them.

Common set-up (`cfg`): default preset, `dt = 1`, 2001-2015, 24 age classes, fisheries LL and PS with length compositions, index LL_cpue, `sigma_r` 0.6, `initial_state(cfg, initial_f = 0.05)`. `fit` is that model with the initial deviations estimated (objective 187.3291). "Objective" is the value at the start of the rebuilt model.

## Blocking

### B1. The setup message prints a call that stops with an error when there are no bias adjustment rows (new, verified)
`R/opal-silent-changes.R:87` and `:53`. An absent recruitment adjustment counts as 1, so the message appears, but `parameter_values()` cannot edit rows that do not exist. The bundled `opal_baseline` and `wcpo_bet` imports have no such rows.

```r
c1 <- opal_from_legacy(opal_baseline_data, list(first_year = 1952, dt = 0.25),
                       opal_baseline_parameters, opal_baseline_map)
c2 <- parameter_values(c1, "recruitment_deviation", init = 0, estimate = FALSE)  # says nothing, b stays 1
opal_setup(c2)
#> 268 recruitment deviation(s) are fixed at 0 with a bias adjustment other than 0 ... 16% lower at
#> sigma_R = 0.6 ... For none: cfg <- parameter_values(cfg, "recruitment_bias_adjustment", init = 0, index = 1:268).
parameter_values(c2, "recruitment_bias_adjustment", init = 0, index = 1:268)
#> Error: parameter_values(): no parameter 'recruitment_bias_adjustment' in the parameters table.
```

This breaks ruling 1 (a printed call runs) and ruling 4 (a verb called on an imported configuration changes b, with the message).
**Fix:** `parameter_values()` adds the recruitment rows (1, and 0 where fixed at 0) when it fixes deviations at 0 and there are none. The setup message prints a call only when the rows exist, else says which rows to add.

### B2. A value given to an already fixed deviation now gets b = 0, silently, and the result differs from `dev` (new, verified)
`R/opal-silent-changes.R:55`. Fixing first writes b = 0. A later `init` other than 0 leaves that 0. The same model written in one call has b = 1.

```r
a <- parameter_values(cfg, "recruitment_deviation", init = 0.3, estimate = FALSE)
b <- parameter_values(cfg, "recruitment_deviation", estimate = FALSE)
b <- parameter_values(b, "recruitment_deviation", init = 0.3)     # no message
```

| Objective | head | `dev` |
| --- | --- | --- |
| recruitment, one call | 386.9012 | 386.9012 |
| recruitment, two calls | **394.3832** | 386.9012 |
| `initial_state(deviations = rep(0.3, 24))` | 388.8698 | 388.8698 |
| `initial_state(deviations = TRUE)`, then `init = 0.3` | **387.8690** | 388.8698 |

This is a change of results outside the listed deviations (those fixed at 0), and it depends on the order of the calls.
**Fix:** a deviation that was fixed at 0 with b = 0 and gets another value while still fixed takes b = 1, as `initial_state()` writes it, with `verb_bias_adjustment`.

### B3. `init_from()` treats a Dirichlet-multinomial dispersion of exactly 1 as "no value" when `cfg` is multinomial (new, verified)
`R/opal-silent-changes.R:202`, `unused(0)`. Without a row the model is multinomial, which is not a Dirichlet-multinomial with theta 1. Theta 1 is opal's own default start, so any fit with theta fixed there is affected.

* One fleet's theta fixed at 1 (PS), the other estimated. The message names LL only. After its printed call, setup stops:
  ```r
  m <- weights(cfg, "length_composition", distribution = "multinomial")
  init_from(m, fit1)
  #> ... run cfg <- weights(cfg, "length_composition", target = c("LL"), distribution = "dirichlet_multinomial") ...
  # after the printed call and a second init_from() (no message), opal_setup():
  #> Likelihood for length_composition of 'LL' and 'PS': distribution take one value per composition
  #> component on this engine (they differ between fleets).
  ```
* Both fixed at 1: no message at all. The rebuilt objective is **112 lower** than the fit's.

The spec test "theta without rows" asserts the silence for theta 1 with a parameter list, so it needs a case with a fitted Dirichlet-multinomial object.
**Fix:** when the fit's switch is 2 or 3, report every fleet with that composition type and no row, whatever the value. Print one call for all of them.

### B4. The printed call for the bundled map estimates the added parameters, without bounds (repeat, verified)
`R/opal-silent-changes.R:395`. With K multipliers for four ages:

```r
# as built:              log_B0 1, log_cpue_q 4, rdev_y 268
# after the printed call: log_B0 1, log_cpue_q 4, log_k_mult 4, par_sel 21, rdev_y 268
```

The four `log_k_mult` have bounds -Inf to Inf. The call says "keep the bundled map" and does not name them. `test-silent-changes.R` counts only `par_sel` after this call, so it passes.
**Fix:** `map = utils::modifyList(get_map(parameters), opal_baseline_map)`. I ran it for this case: 21 `par_sel`, no `log_k_mult`.

## Should-fix

### S1. For a multinomial fit given as a parameter list, the message offers a call that changes the likelihood (new, verified)
`R/opal-silent-changes.R:200-202`, `:321`. A list carries no distribution, so a placeholder `log_lf_tau` is reported as lost. The message says "To keep them, run `weights(..., distribution = "dirichlet_multinomial")`".

```r
v <- multinomial_fit$fit$parameters; v$log_lf_tau[] <- 1.5   # unused by a multinomial model
#> objective: fit 169.22; init_from() 169.22; after the printed call and init_from() 309.83
```

The worker's `pr-draft.md` says the developer article meets this message with its multinomial fit. Only `?init_from` warns about the distribution.
**Fix:** for a list, say in the message that the values matter only if the fitted model was Dirichlet(-multinomial), or do not report them.

### S2. The printed `initial_state()` call resets the bounds and phase of existing `initial_f` rows (repeat, verified)
`R/opal-silent-changes.R:276-289`. LL with `lower = 0.001, upper = 1, phase = 2` becomes `1e-12, 3, NA` after the call. This has no effect while the row is fixed, but ruling 13 says the call must not change anything else.
**Fix:** treat a row as `plain` only if its bounds, phase and share are the defaults; else describe the rows to add.

### S3. `init_from()` with a list says "from the fit" when b is the engine's default, and changes a model's own objective (partly repeat, verified)
`R/opal-silent-changes.R:359`, `:371`.
* The parameter list of `fit`, into `cfg` with both sets of deviations fixed: recruitment gets b = 1, the 24 initial deviations stay at 0 and are not mentioned. The objective is 1.79 above the fit's.
* A model's own list, with recruitment deviations fixed at 0.3 and b = 0 (from B2): 412.91 becomes 403.34.

Ruling 14 asks for the default. The sentence should then say so: "a parameter list has no bias adjustment, so the default is used (recruitment 1, initial ages 0); pass the fitted object to take the fit's". The second case goes away with B2 for new configurations.

### S4. The fit's initial-age b is lost without a message when `cfg` has `initial_deviation` rows but no `initial_bias_adjustment` rows (repeat, verified)
`R/opal-silent-changes.R:361`, `!is.na(b)`. Fixed deviations, fit with b = 1: 189.11 against the fit's 187.33. The recruitment case (no rows, fit with b = 0.5) gives 187.70 against 187.81. The bundled `io_yft` import has this layout. The notes leave it to #373, but it is P1's own case: the rows are missing, and the engine's value for them is 0.
**Fix:** name the missing b rows in `init_from_no_rows`.

### S5. The help and CONFIG-SPEC promise more than the code does (new, verified)
`R/opal-legacy.R:1955` and `dev/CONFIG-SPEC.md:1949`: "Priors do not move, so the rebuilt model has the fit's objective". That is not true for estimated deviations whose b differs (left to #373): 0.71 off with a ramp fit and default b, 1.15 off after `opal_bias_adjust()`. `?init_from` also advises `parameter_values(cfg, "initial_deviation", estimate = TRUE)` if the fit estimated them. For a fit with an initial b of 0 (the engine's default) that call sets b to 1, and the objective goes from equal to 3.30 off.
**Fix:** "...so they do not add a difference from the fit's objective", plus one sentence that the b of estimated deviations is not taken from the fit and how to set it.

### S6. The printed `opal_obj()` call does not run when the user gave no `parameters` (repeat, verified)
`opal_obj(data, model = "baseline")` with `data$growth_model <- "richards"` prints a call that uses `parameters`: `Error: object 'parameters' not found`. When the user supplied `bounds`, the printed call also leaves them out.
**Fix:** print `get_parameters(data = data, model = "baseline")` when the parameters were not supplied, and say that supplied bounds must match the new map.

### S7. After #297, `init_from()` stops with an R error when selectivity rows are missing (new, verified on a local merge)
`R/opal-silent-changes.R:214` reads `.opal_selectivity_slots`, which #297 removes. Git merges the R files without a conflict.

```r
# 8c6d7bfc merged with tmp-297-gemini-fixes; cfg without some 'selectivity' rows
#> Error in FUN(X[[i]], ...) : object '.opal_selectivity_slots' not found
```

It fails only when such rows are missing, and no test on this branch has that case.
**Fix at the rebase:** `.opal_form_slots(quantity, form)`, which also needs the fleet's active selectivity quantity, and a test with missing selectivity rows.

### S8. Two rules have no test on the branch (new, verified by mutation)
Both mutants pass every `test-silent-changes.R` test I ran on them (all but the bundled-baseline one):
* `init_from()` takes the fit's vector (`:359` changed to always use the default). The only test uses a list.
* An absent recruitment b counts as 1 in the setup message (`:87` changed to 0). This is B1's case.

If the spec tests join the pull request, check that they cover both.

## Nits

1. `:183` "the default prior of A, B and C **is** now centred on the new starting value"; with six or more rows the list ends "and 1 more".
2. Selectivity priors are named "index 1", "index 2". The slot names (`l50`, `l95_minus_l50`) exist, `priors(slot = )` takes them, and an assessment scientist would know them.
3. The message about a moved prior also appears for fixed parameters (`growth_k`) and unused slots (logistic slots 3-6), where the prior has no effect on the estimates.
4. The setup message says "0% lower at sigma_R = 0.05". Use one decimal, or "less than 1%".
5. An initial F of 0 in the fit is reported as lost against the default of 1e-8, which has the same effect (ruling 2).
6. Growth parameters are called "biology (log_k)". "growth (log_k)" would be clearer.
7. `verb_bias_adjustment` can list many single steps ("index = c(1, 2, 3, 5, 6, 8, ...)"). Ranges would be shorter.

## Design question (not blocking)

* `init_from()` cannot tell a list of a multinomial model from one of a Dirichlet-multinomial model (S1, S3). Should `?init_from` recommend the fitted object, with the list form for 0.2.0 fits only?

## The project lead's rulings
None is wrong for results on its own. Ruling 17 (freeing gives 1) combined with the advice in `?init_from` gives S5's 3.30. Ruling 14's default for a list gives S3.

## Where #297 and #348 change this one in meaning

| Branch | Effect |
| --- | --- |
| #297 | S7. The default prior rules this change calls (`.opal_default_priors()`) are not altered in the parts I read. |
| #348 | Age selectivity slots get their own names (`a50`, ...): use the displayed name if nit 2 is taken. It also records who wrote each parameter row: `init_from()` marks changed rows `"user"`, so they will show as set by the user. |

## Entry paths

| Path | Tested | Result |
| --- | --- | --- |
| New configuration and verbs | yes | b by the rule for `TRUE`, vectors, partly fixed, `per_year` with `dt = 0.25`; B2 |
| Phase-held, random, shared deviations | yes | phase-held and random are not treated as fixed; fixing one of a shared pair stops in setup with the existing `setup_share_conflict` |
| `opal_from_legacy()` of the four bundled models | yes | no new message from import, setup or `init_from()` with their own list; starting values unchanged; B1 after a verb |
| `init_from()` with a fitted object | yes | objective equal to the fit's (difference 0) for: same `cfg`; missing F and deviations after the printed call; fixed deviations with b = 1, with a ramp, and after `opal_bias_adjust()` |
| `init_from()` with a list | yes | S1, S3 |
| `opal_save()` / `opal_read()`, then refit | yes | no message |
| b given as one number in the data | yes | the engine does not evaluate it for a model with several steps ("Initial objective or gradient is not finite"), so no fit can have it |
| `model = "baseline"`: K multipliers, Richards, other order | yes | message once; B4, S6 |
| `model = "baseline"` with random effects | no | the run was killed for lack of memory |
| Sandbox converters | searched | none of the case-study or shared code calls `opal_setup()`, `init_from()` or `initial_state()` |

## Once per call (ruling 18)

| Call | #379 messages |
| --- | --- |
| `opal_setup()` with fixed zeros and b = 1 | 1 |
| `opal_obj(setup)`, `opal_fit()`, `opal_jitter()`, `opal_multistart()` (4 starts), `opal_bias_adjust(max_refits = 2)`, `opal_update()` and build, `opal_read()` and refit, `opal_compare()` on that model | 0 |
| `opal_multistart()` from an unbuilt baseline object with another layout | 1 for 3 fits (the fit itself replaced by a stub that builds) |
| The same from a built object; rebuild; `opal_update(data = )` or `(parameters = )` | 0 |
| `opal_update(bounds = NULL)` | 1 (the bounds are resolved again) |

opal has no retrospective function. `opal_profile()` passes map and bounds; `opal_grid()` was read, not run.

## Caller sweep

| Changed | Readers and writers | Verdict |
| --- | --- | --- |
| `initial_state(deviations = )` b | `R/lambdas.R` advice text (updated, right); `dev/vignettes/io-yft-matches-0.2.0.qmd` (drops the b rows) | not affected |
| `recruitment()` b | no other caller in `R/`; follows the first row's `estimate`, as before | not affected |
| `parameter_values()` | `vignettes/io-yft-new-interface.qmd` (`estimate = FALSE` on a slot, b ramp) | no new message, no change |
| `parameter_values()` on imports without b rows | `opal_baseline`, `wcpo_bet` | B1 |
| `init_from()` | the developer article (list, multinomial) | S1 |
| `.opal_default_priors()` (read) | `opal_config()`, `form()` | same rule; not changed |
| `opal_build()` message | multistart, jitter, fit, MCMC, profile, grid, plots | once; see above |

## Checked and clean

* **By hand:** `exp(-0.6^2 / 2)` = 0.83527. The ratio of recruits with b = 1 and b = 0 is 0.83520 (the spawning biomass differs slightly), and of initial numbers 0.83527. Deviations of 0 with b = 0 give exactly the numbers of a model without deviations.
* **Default priors:** each rule row of the small model, double normal and double Richards slots, cessation and Richards growth at `dt = 0.25`, two calls in a row, blocks, three indices with different new centres. Centre and SD are the rule's. Every printed `priors()` call for the small model's rows restored the old centre and changed nothing else. A different prior set by the user stays; an unchanged `init` says nothing.
* **CONFIG-SPEC corrections:** the stage timing rows, the `opal_setup` fields and the three signatures match the code. Exception: S5.
* **The article sentence** is right.
* **Mutations:** reverting the b of `initial_state()`, `recruitment()` and `parameter_values()`, the prior move, the `init_from()` b and its message each fail a test.
* **Tests:** 19 test files run one by one without environment variables: 3,113 expectations pass, 0 fail. 55 tests skip silently that way, among them all of the IO yellowfin and fuzz files (they need `NOT_CRAN`, which `devtools::test()` sets). With `NOT_CRAN=true` (and `OPAL_EXTENDED_TESTS=true` for the first three) `io-yft-matches-0.2.0`, `io-yft-new-interface-part1`, `io-yft-new-interface-refined`, `opal-setup-fuzz` and `setup-start-messages` pass with no skips. `opal-legacy` with `NOT_CRAN=true` passes too, with 1 skip.
* **Not done:** the articles were not rendered, `R CMD check` and a full `devtools::test()` were not run, and the memory figures in the notes were not repeated.

## The worker's claims
* "with the call that adds their rows **and changes nothing else**" (`pr-draft.md`): not true for S1 and S2.
* NEWS says fixed recruitment deviations give other numbers than before; it should not also cover deviations fixed at other values (B2).
* "a fixed deviation with no bias row is left alone (#373)" (`notes.md`): see S4.

## Fix check 1

Fork branch `tmp-379-review-fixes`, f3997fe8 on 8c6d7bfc, against rulings 19 to 31. Dev is b2fa93c0.

**Verdict: go, after C1 and C2.** No blocking finding. C1 is message text and C2 is two tests; neither changes a result. S7 waits for the rebase on #297 (ruling 30).

### Findings

| | Severity | Finding | Input |
| --- | --- | --- | --- |
| C1 | should fix | The advice for a lost bias adjustment does not run when only some deviations are fixed. The message names the fixed ones only; `opal_setup()` then stops because it needs one row per step or age class. Suggested: ask for a row for every step or age class (the fit's b for those named; 1 for the other recruitment steps, 0 for the other ages). | Small model, no `recruitment_bias_adjustment` rows, steps 1-5 fixed, fit with b = 0.5: "add rows ... (index 1-5)". Adding them: "has 5 rows but needs one per step (15)". The same for initial ages 1-4 of 24. |
| C2 | should fix (tests) | Two rules of ruling 22 can be broken without a failing test (the five files listed under Mutations). The code is right. (a) From a bare list, a deviation that already had a value other than 0 keeps b = 0. (b) A fitted object without a vector gives recruitment b = 1. (b) is the part of S8 that is still open. | (a) Drop `take <- take & old$init[rows] %in% 0`: the user's own list would go from 412.91 to 403.34. (b) Default 0 instead of 1: fit without `bias_adj_y` into deviations fixed at 0 leaves b = 0; the real code gives 1 and difference 0. |
| C3 | nit | `?init_from`: "Priors do not move with `init_from()`, so they add no difference from the fitted model's objective" holds only when `cfg` has the fit's priors. | Fit made after `parameter_values(selectivity, version = "LL", slot = "l50", init = 60)`, put into the configuration before that call: 0.0014. |
| C4 | nit | Fixing at 0 and then giving a value is dev's result except when the user set a ramp: b becomes 1, not the ramp. It follows from rulings 17 and 25 and is said in the message, but the help mentions the lost ramp only for freeing. | b = 0.5, deviations fixed at 0.3: one call 400.16, two calls 396.70 (dev 400.16 both ways). |

### 1. The earlier findings, rerun

| Finding | Result |
| --- | --- |
| B1 | Fixed. The printed setup call runs on a configuration without rows, and the message is then gone. `opal_baseline`: the verb adds 268 rows at 0 and setup is silent. |
| B2 | Fixed. Two calls equal one call: 386.9012 (recruitment) and 388.8698 (initial ages), as dev. |
| B3 | Fixed. One or both theta fixed at 1, and Dirichlet: one call for both fleets, difference 0 after it. A fitted multinomial says nothing. |
| B4 | Fixed. K multipliers, Richards and initial deviations: the printed call gives the 21 bundled selectivity parameters, frees no added block, and all bounds are finite. |
| S1 | Fixed. A bare list gets no `weights()` call. |
| S2 | Fixed. With the user's own bounds and phase no `initial_f` call is printed; with plain rows the call gives difference 0. |
| S3 | Fixed. List into fixed deviations: difference 0. The user's own list: unchanged. |
| S4 | Named now, for both kinds of deviation; the advice is C1. |
| S5 | Fixed. The help's route gives difference 0. |
| S6 | Fixed. The Richards call runs without a `parameters` object. |
| S7 | Waits for #297. |
| S8 | Fit vector tested; the default is C2(b). |
| Nits | Slot names, unused slots, ranges, "less than 1%", growth label and initial F of 0 are done. |

Every type of printed call was run as printed on at least one of these inputs. For user-supplied `bounds` the message was read; its call was not run to the end.

### 2. Results against dev

Ten small configurations give the same objective to 12 digits: start, estimated deviations, some fixed at 0.2, a ramp, a ramp with new starting values, initial deviations of 0.1, bounds only, `init_from()` from the fit and from its list, and no b rows. Those that differ are the intended ones: deviations fixed at 0 (377.538 to 381.277) and a moved default prior (379.308 to 379.301). C4 is the one other difference found. Three more configurations stop with the same error on both sides (per-year recruitment, a phase gap, a normal steepness prior), so they compare nothing.

### 3. The added b rows (ruling 26)

* Fixing 3 of 15 steps writes 0 for those and 1 for the others. The objective equals that of a configuration that had the rows (378.2159).
* At `dt = 0.25`, fixing 2002 step 2 sets element 6, and the vector and objective equal those with rows (395.7073).
* Rows of 1 alone change nothing: `opal_baseline` is 4087.16408339 with and without them.
* No rows are added when deviations are freed or fixed at another value, or for initial ages.
* The four bundled imports, with no verb call, stay silent and unchanged.
* `recruitment()` needed no change: when it rewrites the deviations it already writes b, 0 where they are fixed.
* A table with only some of the b rows still stops in `opal_setup()`, as before.

### 4. `opal_baseline` with recruitment fixed at 0

The claim is right, and the comparison hides nothing. On dev the absent rows mean b = 1, so every recruitment is multiplied by exp(-0.6^2 / 2) = 0.835. At the starting B0 (872,989) the stock then cannot supply the catch: harvest rates sum to 1.06 from step 201 (2002), and the likelihoods are not finite. With b = 0 the catch can be taken.

| | b = 1 (no rows) | b = 0 |
| --- | --- | --- |
| Starting B0, dev | not finite | 8566.313 (rows added by hand) |
| Starting B0, fix | | 8566.313 (rows added by the verb) |
| 1.6 x B0, dev | 4299.626 | 4340.582 |

So dev gives the fix's number once it has the same b. Where both are finite the intended change is 41 units. The start of 8566 is a poor fit, not an error.

### 5. Tests and mutations

* The changed spec tests follow rulings 22, 26, 27 and 28 and are not weaker: "rows are not added" became the exact rows and the cases without them, and the theta test now covers the list, theta 3 and theta 1, with the call run and `opal_setup()`. `findings-map-defaults` only gained `get_map` in its environment. The baseline map test moved to its own file and now runs the printed call.
* 16 files (the 14 of #379, `opal-verbs`, `bias-adjustment-config`), `NOT_CRAN=true`: 504 pass, 0 fail, 0 skipped. `test-silent-changes.R` takes 17 s.
* Mutations: 8 of 10 caught: added rows, value after fixing at 0, theta by value, fit vector, lost b, setup call, `initial_f` bounds, and the map call without `get_map()`. The two others are C2. The first nine ran against `silent-changes`, `silent-changes-review`, `spec-379-bias-verbs`, `spec-379-findings` and `spec-379-init-from`; the map one against `silent-changes-baseline` and `spec-379-findings-map`.

### 6. Messages and help

Read in full; true and readable except C1, C3 and C4. The CONFIG-SPEC rows match the messages.

**Not done:** full suite, `R CMD check` (not needed), article rendering, the baseline with random effects.

## Fix check 2 (last check before the PR)

Fork branch `tmp-379-on-dev`, 2c475f9f on dev 59bd47ab, against rulings 11 to 42, this review and `gemini-review.md`.

**Verdict: no-go until F1 to F3 are done; all are small.** The code gives the right results in every case run. F1 is a check of an earlier blocking finding that was lost, F2 is a change of model without a message, F3 is PR text that is not true. F4 is wanted in the same commit. Another full review is not needed: the F1 mutation and the F2 input are enough.

### Findings

| | Severity | Finding | Input |
| --- | --- | --- | --- |
| F1 | should fix (test lost) | The blocking finding B4 (the printed map call frees the K multipliers, without bounds) no longer has a test that fails. `test-spec-379-findings-map.R` caught it at f3997fe8 and was removed under ruling 37. Its replacement in `test-silent-changes-baseline.R`, `expect_true(all(is.na(x$map$log_k_mult)))`, also passes when the map has no such entry, because `all(is.na(NULL))` is TRUE. The Richards and SD check has the same flaw. Suggested: first `expect_length(x$map$log_k_mult, 2)`, and for Richards and SD that the added names are in `names(x$map)`. No extra model build is needed. | Break: `utils::modifyList(list(a = parameters)[0], opal_baseline_map)` in the printed call. The file passes (27 of 27); the model then estimates 2 `log_k_mult` with infinite bounds. |
| F2 | should fix, or a decision for the user | `init_from()` says nothing when the fit has fixed zeros with b = 1 and the configuration has b = 0. This is every fit made before this change with `initial_state(deviations = TRUE)`, or with recruitment deviations fixed at 0. Ruling 32 keeps the configuration's b, which is fine; the silence is the problem. The 0 has no row changed and `opal_setup()` sees b = 0. Suggested: a message that names them, with no change of numbers. | Small model, `initial_state(cfg, initial_f = 0.05, deviations = TRUE)`: fit on dev, then the same script and `init_from(cfg, fit)` here starts 1.736 above the fit's objective, no message. On dev the difference is 0. With recruitment deviations fixed at 0 and b = 1 in the fit: 2.468. |
| F3 | should fix (PR text) | Two sentences are not true. (a) "Priors do not move with `init_from()`, so they add no difference from the fit's objective": only if the configuration has the fit's priors (C3; the help was corrected, the PR text was not). (b) "so the order of the calls does not matter": not with a ramp (C4; the text says so itself under "Choices to check"). | (a) 0.0014 in fix check 1. (b) 400.16 against 396.70 in fix check 1. |
| F4 | should fix (tests) | Three more rules can be broken without a failing test. (a) Gemini S1: a fleet whose compositions the **fit** did not use is not reported; the test only covers a configuration that does not use them. (b) Gemini S3: `opal_build()` passing on which arguments the user gave. (c) S6: `opal_build()` passing on that `parameters` was not supplied, so that the call has no `parameters` object. For (b) and (c) only the message function is tested, with the values given by hand. | (a) `TRUE` for the `removal_switch_f` condition. (b) `given` not passed. (c) `FALSE` for the origin of `parameters`. |
| F5 | nit | The PR text says two tests build the bundled model; it is one test with two builds. | |

### 1. Accepted findings

31 deliberate breaks at 2c475f9f. 27 are caught, among them: the fit's b for every fixed deviation (B1 of Gemini, four ways), the list rules, the engine default, quoting, mixed distributions, group, rounding, largest change, added rows at 1, advice for every row, `initial_f` bounds, theta of 1, the slots read one by one, the age names, the count of selectivity values, and each verb and message removed in turn. The four that pass are F1 and F4. The breaks in `opal_build()` and in the printed map call, and the selectivity count, ran against `test-silent-changes-baseline.R`; the others against the other `silent-changes` and `spec-379` files.

### 2. Rebase

* `git range-diff` pairs little, because nine commits became three. Instead I merged cf6a33d3 into 59bd47ab and compared the result with the head. They differ only in the two conflicts, the slot code in `opal-silent-changes.R` and the new `test-silent-changes-registry.R`.
* CONFIG-SPEC: #348's newer `estimates_*` rows are kept, the older copies dropped, and `init_from_no_rows` kept. Catalogue test: both entries kept. Nothing of #297, #348 or #380 is undone.
* Slots come from `.opal_form_slots()`. The two-slot form and the a50 names are tested, and breaking either fails.

### 3. Existing expectations

Against dev, two existing test files change. `test-opal-verbs.R` has one expectation changed, as point 2 of the issue asks (b of deviations fixed at 0: 1 to 0). `test-opal-setup-catalogue.R` gains one entry. Nothing is removed, skipped or loosened. Within the branch, F1 is the one loss I found.

### 4. Warnings and memory

* **Warnings: not new.** I ran 136 test files one by one (all but `benchmark-models`; `NOT_CRAN`, extended): 16,992 pass, 0 fail, 12 skips, 44 warnings in seven files. The same seven files on dev give the same 44 warnings, text for text. No #379 test file warns.
* **Peak RSS: the +8.3% did not repeat.** `io_yft_setup`, three alternating rounds, MiB:

| | dev | head |
| --- | --- | --- |
| Peak RSS, memory layer | 456.0, 454.9, 454.6 | 437.5, 457.2, 457.2 |
| Allocation | 1588.94 | 1589.00 |
| Peak RSS, timing A/B layer | 165.8, 167.2, 166.9 | 159.7, 159.6, 160.2 |
| R heap, timing A/B layer | 220.8 | 201.5 |

Other jobs ran at the same time, so I draw nothing from the times.

### 5. Round trips and silent changes

* Fits with b as a ramp, 1 and 0, into configurations fixed at 0, fixed at other values and half fixed: nine of nine give the fit's objective (largest difference 3e-14). A configuration given its own fit does not change.
* Against dev, the ten unaffected configurations of fix check 1 are again identical to 12 digits.
* The exception is F2.

### 6. PR text

"Closes #379" is there, and it is plain. F3 and F5 are the corrections. I could not read the issue on GitHub from this session.

**Not done:** `R CMD check`, `test-benchmark-models.R`, article rendering, the baseline with random effects.

## Fix check 3

Head 5d471bdb, one commit on 2c475f9f; notes and PR text at b96f6a3. Only what changed.

**Verdict: go, once G1 (wording) and the two cheap tests of G2 are in.** No number is wrong and no further check by me is needed.

| | Severity | Finding | Input |
| --- | --- | --- | --- |
| G1 | should fix (wording) | `init_from_bias_kept` says something untrue in the most ordinary case. The last recruitment deviation of a fit is usually estimated at exactly 0, so an ordinary fit put into a configuration with fixed deviations always raises it: "on deviations fixed at 0 ... its starting objective differs from the fit's". The fit did not fix that deviation, and the objective is the same. Naming it is right (that step's recruitment does change). Suggested: "on deviations that are 0 in the fit and held at 0 in `cfg`" and "its starting objective **can** differ". The same "differs" is in `?init_from` and the CONFIG-SPEC row. | Small model, recruitment estimated with b = 1, `init_from()` into the same configuration with the deviations fixed at 0: message for index 15, difference 0. |
| G2 | should fix (tests) | Both stated gaps are real; see below. | |
| G3 | nit | "give those adjustment rows the fit's values" cannot be followed when `cfg` has no such rows. | `initial_state(cfg, initial_f = 0.05)` without deviations, fit with b = 1: `parameter_values(cfg, "initial_bias_adjustment", init = 1)` stops with "no parameter". |
| G4 | nit | PR text, row 2: after the cut the sentence runs on: "gets 1 back (`verb_bias_adjustment`), a configuration without ...". A semicolon is missing. | |

### The points

* **F1:** fixed. The break now fails.
* **F2:** fixed apart from G1 and G3. The old fit is named (24 initial-age deviations, 1 in the fit, 0 in `cfg`), the numbers do not change (still 1.736 above the fit) and following the advice gives difference 0 (tried for recruitment). Quiet for a configuration's own fit (estimated and fixed), for equal adjustments, for estimated deviations and for a list.
* **F4:** fixed. Breaks (a), (b) and (c) each fail a test.
* **F3, F5:** fixed, but for G4.
* Four further breaks are caught: no `init_from_bias_kept` message, naming estimated deviations, the message raised for the bundled layout, and the message removed from `opal_build()`.

### The two stated gaps

**1. A build with only `map` supplied.** Not covered. Treating a lone `map` as not supplied in `opal_build()` passes all three `silent-changes-baseline` files (39 of 39). The bundled model is not needed for this: a small model marked `model = "baseline"` has another layout and raises the message. This test takes about 2 s, and fails under that break:

```r
i <- spec379_quiet(opal_setup(spec379_config()))$inputs
out <- spec379_capture(opal_build(opal_obj(i$data, i$parameters, map = i$map, model = "baseline")),
                       "obj_bundled_map_unused")
expect_identical(out$n, 1L)
expect_match(out$text, "so the bounds come from get_bounds()", fixed = TRUE)
expect_identical(out$value$map, i$map)
```

**2. A user-written `intersect()` map.** Its last line covers this too: a supplied map must be used as given. Replacing the supplied map by `get_map()` passes the same 39, and fails that line.

A related gap: the `opal_baseline_map[intersect(...)]` form of the printed call, used when a bundled block is absent, is never tested. Without it the printed call stops with "The map contains unknown parameters". No build is needed, in `test-silent-changes-baseline.R`:

```r
parameters <- opal_baseline_parameters
parameters$log_wf_tau <- NULL
x <- printed(said(parameters), data = opal_baseline_data, parameters = parameters)
expect_true(all(names(x$map) %in% names(parameters)))
```

I read the rest of the table against the tests: each replacement exists and tests what the table says.

**Not done:** full suite, `R CMD check`.
