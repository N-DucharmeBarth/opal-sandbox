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
