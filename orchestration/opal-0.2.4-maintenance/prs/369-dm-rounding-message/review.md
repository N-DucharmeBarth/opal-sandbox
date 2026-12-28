# Review of PR #369, branch 369-dm-rounding-message

Head 80fb4402, base upstream/dev 3c0a5322. Report only; the branch was not changed.

**Verdict: not ready.** One blocking fault: `opal_setup()` stops on a data list from an old opal version that set up and evaluated before. Three should-fix findings are about the text: each of the three ways out can fail a user who follows it. The figures in the message are right, and no result changes.

Findings 1 to 5 and the share check were made before reading `notes.md`, `pr-draft.md` and `test-reconciliation.md`. Scripts: `/tmp/claude-0/s/191430816612/scratchpad/r4/` (`a.R` to `f.R`, `mut.sh`, `mut.log`).

## Blocking

### 1. `opal_setup()` stops on an import without `lf_n_fi` and `lf_n_int_fi` (new; verified)
`R/composition-schemes.R:360-361`; the error comes at line 389, `out[out$above | out$left_out > 0L, ]`.

The engine allows for these fields to be missing (`R/model.R`, "Length composition likelihood": `lf_n_fi <- split(lf_n, lf_fishery)`; the same for weight). The new code does not: `n` and `n_int` become empty, `left_out` is `NA`, and the filter fails. Lists prepared by opal 0.0.3 (before commit cf34efee) look like this.

Reproduction (`f.R`): `prep_lf_data()` of cf34efee^ on `opaka_lf`, whole fish, `lf_switch = 3L`; then `opal_from_legacy()`, `opal_setup()`, `opal_obj()`:

| | Result |
| --- | --- |
| base | sets up, objective 70315.9009905 |
| head | `Error: missing value where TRUE/FALSE needed` |

The sample here is whole fish, so the right answer is no message. A current list with both fields removed gives the same error (`c.R`; base objective 66176.584554). With only `lf_n_fi` missing there is no error, but the message says "median sample size NA".

A list without `lf_obs_ints` and with no fleet fitted also stops now ("incorrect length for 'group'"), but at base it set up and then failed on evaluation, so that is minor.

Suggested fix: use the engine's fallback, `split(lf_n, lf_fishery)`. Also make the check unable to stop a setup: return `NULL` when a field is missing or a length does not fit, or wrap the check in `tryCatch(..., error = function(e) NULL)`. Add a test that drops the fields. Not reachable on `main`, where only the preparation functions would call it.

## Should-fix

### 2. "Let the model estimate the weight" is not what happens for imports, the legacy preset and direct calls (verified)
`R/composition-schemes.R:411-415`.

| Route | Weight (theta) |
| --- | --- |
| `opal_config()`, default preset | estimated (`estimate = TRUE`, start 1): the text is right |
| imported Opakapaka model | fixed at 0.1; still fixed after `weights(var_adjust = 1)`; 0 active `log_lf_tau` |
| legacy preset, row added by `weights()` | fixed at 1 (its help says so; not run) |
| direct call with `get_map()` | `get_map()` fixes `log_lf_tau` and `log_wf_tau` |

A user who follows the text on such a model silences the message and has a fixed theta. The effective size is n (1 + theta) / (n + theta), so with theta 0.1 a sample of 116 fish counts as 1.1 fish. This is worse than the problem reported.

What the user must do: `parameter_values(cfg, "length_comp_theta", estimate = TRUE)` (checked: 3 active parameters afterwards); on a direct call, take `log_lf_tau` (`log_wf_tau`) out of the map.

Suggested fix: name that step where it is needed. In `opal_setup()` the parameters table says whether theta of the named fleets is estimated. On a direct call always say "and estimate `log_lf_tau` (not fixed in the map)". This matters most for `main`, where every user takes the direct route.

### 3. `weights(distribution = "multinomial")` does not run as printed (verified)
`R/composition-schemes.R:417-418`. `weights(cfg, distribution = "multinomial")` stops with `argument "component" is missing, with no default`. The code knows the component: print `weights(cfg, "length_composition", distribution = "multinomial")`. Tests in both files match the present text.

### 4. "Combine length bins" does not say whose bins (verified)
`R/composition-schemes.R:416`. The natural reading in a configuration is `length_bins`. That does nothing, because the likelihood reads the data's bins: `io_yft_obs` with model bins of 5, 10 and 20 cm gives exactly the same message. Combining the bins of the data to 20 cm does help (10 fleets named become 6; `fishing_ll_1` 40% becomes 17%). Suggested text: "combine the length bins of the composition data". The help could say the same.

## Nit

5. **"The fitted distribution is too narrow" is not always true of a named fleet** (`composition-schemes.R:422`; verified). See the evidence on the limit: `fishing_bb_1` is named at 6% with a median SD ratio of 1.00. "Can be too narrow" would hold.
6. **Untested code** (verified by mutation). The tests still pass when any one of these is removed: the `removal_switch_f` filter (line 376), the `r$use` filter in the adapter (`opal-legacy.R:1795`), the `1e-10` floor (line 371), the `1e-8` margin at 5% (line 388), and naming the cap for a stored import (`opal-legacy.R:1793`). The first two cover each other in setup. The first alone matters for `prep_wf_data()` on data with a removed fleet; I checked that case by hand and it is right.
7. **Large sizes** print as "1e+05" (`number()`, line 403; verified with a sample of 100,000 fish).
8. **No message if a list is prepared with the multinomial and `lf_switch` is then set to 3 by hand**, and `opal_obj()` is called directly (verified). An import of it is checked. Acceptable, but the PR text says the message comes "on every route".
9. **`test-reconciliation.md` is incomplete.** It does not list the later change to "a sample left out alone ...". `notes.md` and `pr-draft.md` do.
10. **`pr-draft.md`**: the full suite and R CMD check were run on c1edd5a0, not on the head. The text says so; they need a run on the final head.

## Evidence on the 5% limit (the user's decision; not a finding)

SD ratio: SD of the sample after rounding divided by before. My calculation (`e.R`), not through the package.

**Too little.** A smooth sample (SD 4 cm, 1 cm bins) scaled down to n:

| n | Share lost | SD ratio | Message |
| --- | --- | --- | --- |
| 10 | 21.3% | 0.72 | yes |
| 20 | 10.3% | 0.81 | yes |
| 30 | 4.7% | 0.93 | no |
| 50 | 3.3% | 0.92 | no |
| 100 | 1.7% | 0.93 | no |
| 200 | 0.6% | 1.00 | no |

So a share of 2% to 5% can still go with an SD that is 7% to 8% too small, because the lost fish are in the tails. The ratio is not smooth in n.

**Too much.** In `io_yft_obs`, `fishing_bb_1` (6.0% lost) has a median SD ratio of 1.00, and `fishing_hd_1` (11%) and `fishing_other_4` (26%) have 0.96. The seven other named fleets have 0.66 to 0.83, so there the message is right.

A median also hides a fleet of which just under half the samples are badly affected (by construction; not run). At the other end, one tiny sample left out of many is enough for a message.

## What I checked and found right

* **Share lost.** My own calculation from `io_yft_obs$compositions` gives the same fleets, median sizes, shares and left-out counts, for `var_adjust` / `addtocomp` of 1 / 1e-8, 1 / 0.001, 5 / 1e-8 and 20 / 0.001. By hand: all fish in one bin, one-bin grid, tail pooling, ties, `addtocomp` 0, sizes of 50,000 and 1e8 with 0.001, and two bin schemes in one call.
* **Whole fish** are silent: 4,000 random samples at each `addtocomp` of 0.001, 0.01, 0.05 and 0.1 lose nothing (4 x 4,000, own calculation).
* **Which samples.** A removed fleet is not named (import and `prep_wf_data()`). Imports without `lf_nbins_i`/`lf_scheme`/`lf_rebin_s`, without `lf_n_int_fi` or without `lf_var_adjust` work.
* **Fleets and partitions.** Engine fleets map one to one to fisheries. Several partitions per fleet were not tested.
* **Once per component.** Setup 1, unchanged import 1, edited import 1, direct call 1; `opal_obj()`, `opal_update()` with data or lambdas and `print()` 0. Kept once in the setup's messages. No option is left behind.
* **Speed.** 5 ms for the 1,241 samples of `io_yft_obs`.
* **No result changes.** Data, parameters, map, objective (18391.8513052806) and gradient are identical to the base for `io_yft_obs`; the data list is identical for the Opakapaka import.
* **Changed expectations.** The new texts in `test-setup-start-messages.R` only follow the new wording. The corrected spec samples sum to 1,000, so `var_adjust` 100 gives the size of 10 the comments state. The changed "left out alone" expectation follows the ruling. All justified.
* **Help, CONFIG-SPEC and NEWS** describe the trigger as the code does. No borrowed work that needs credit was seen.

## Mutations (`mut.sh`; `test-setup-start-messages.R` and `test-spec-369-dm-rounding.R`)

| Mutation | Failing tests |
| --- | --- |
| none (control) | 0 |
| `fisheries` ignored | 15 |
| mean instead of median share | 3 |
| left-out sample counted as lost | 2 |
| median size without left-out samples | 1 |
| adapter does not report | 18 |
| preparation also reports in setup | 15 |
| `removal_switch_f`, `r$use`, `1e-10`, `1e-8`, stored cap (one at a time) | 0 each |

## Port to `main` (compared with tag v0.2.3)

* `.opal_inform()` does not exist: use `message()`, or a small classed condition. The help must not promise the class `opal_setup_dm_integerization` unless it is added.
* `lf_switch` and `wf_switch` are integer codes there. The text must say `lf_switch = 1`, not `"multinomial"`, and the tests must pass 3.
* The base code differs: 0.2.3 prints "integerization skipped" for every likelihood, also the multinomial. The port must remove that message, and NEWS should say that multinomial models no longer get it.
* Not portable: `R/opal-legacy.R` (adapter, `.opal_prepare_reporting()`), the option `opal.dm_report_fisheries`, the `fleets` argument and its texts, the `weights()` help, the CONFIG-SPEC row, and every test that uses `opal_config()`, `opal_setup()` or `opal_from_legacy()`.
* Portable: `.opal_dm_rounding()` (`%||%` exists there) and the direct-call tests, with numeric switches.
* Finding 2 applies in full: `get_map()` fixes theta there too.
* The NEWS entry says "opal now says"; for 0.2.4 it should name `prep_lf_data()` and `prep_wf_data()`.

## Entry paths

| Path | Message | Checked |
| --- | --- | --- |
| `opal_config()` + `opal_setup()` | once | run |
| unchanged import, current fields | once | run |
| unchanged import, 0.0.3 fields | **stops (finding 1)** | run |
| edited import | once | run |
| direct `prep_lf_data()` / `prep_wf_data()` | once each | run |
| `opal_update()` | none | run |
| `opal_read()`, `opal_from_fit()`, `init_from()` | none expected (they do not call the adapter) | grep only |

## Callers

| Function | Callers | Affected |
| --- | --- | --- |
| `.opal_adapter()` | `opal_setup()` (`R/opal-setup.R:1679`) and tests | yes: speaks, and can stop |
| `.opal_prepare_reporting()` | `.opal_adapter_compositions()`, twice | yes: silenced |
| `.opal_prepare_compositions()` | `prep_lf_data()`, `prep_wf_data()` | yes: speaks on direct calls |
| option `opal.dm_report_fisheries` | the two places above and one test | no leak |

## Tests run

`setup-start-messages` 37 tests, `spec-369-dm-rounding` 24, `opal-setup-catalogue` 4, `opal-legacy` 55: 0 failures, 0 errors, 1 skip. No existing test catches findings 1 to 4. Not run: the full suite and R CMD check.

---

# Fix check, head 15c67344 (`tmp-369-review-fixes`, base 2156b980), 2026-12-22

**Verdict: nearly clean.** The blocking fault is fixed. One should-fix is left, in the advice for a direct call. The rest are nits. Line numbers are those of 15c67344. Scripts: `g.R`, `h.R`, `k.R`, `k2.R`, `mut2.sh` in `/tmp/claude-0/s/191430816612/scratchpad/r4/`.

## The findings of the first round

| Finding | State |
| --- | --- |
| 1, blocking: setup stops on an old import | fixed |
| 2: theta not estimated everywhere | fixed for `opal_setup()`; for a direct call see A; one rare case, B |
| 3: multinomial call does not run | fixed, lengths and weights |
| 4: whose bins | fixed |
| 5: "too narrow" | fixed in the message and the help |
| 6: untested code | fixed: each piece now fails a test when removed |
| 7: "1e+05" | fixed |

## Should-fix

### A. Direct call: "do not fix log_wf_tau in the map" also frees theta of fisheries without samples (verified)
`R/composition-schemes.R`, `.opal_dm_rounding_message()`, the `direct` branch of `theta`.

The map element is one vector for all fisheries. Taking it out of the map frees theta of every fishery, also of those with no samples of that type. Nothing then informs those values: `get_priors()` has a prior for `log_lf_tau` but none for `log_wf_tau`.

Reproduction (`k.R`): Opakapaka data, lengths and weights of fisheries 1 and 3 only, both elements out of the map. Diagonal of the Hessian:

| | Fishery 1 | Fishery 2 (no samples) | Fishery 3 |
| --- | --- | --- | --- |
| `log_wf_tau` | 0.525 | **0** | 0.0523 |
| `log_lf_tau`, with `get_priors()` | 29.6 | 0.25 (the prior only) | 0.25 |
| `log_lf_tau`, no priors | 29.4 | **0** | 0 (its samples round to 1 fish, which say nothing about theta) |

A zero there makes the Hessian singular, so there are no standard errors. With `factor(c(1, NA, 2))` the free values all have curvature. The worker saw this for configurations and names the targets there; the direct text needs the same. It matters most for 0.2.4, where the direct text is the only one, and in models where few fisheries have weight samples.

Suggested text: "and estimate `log_wf_tau` of the fisheries with samples (NA in the map for the others only)".

## Nits

* **B. Shared theta (rare; verified).** If theta is fixed and shares its value with a fleet that the message does not name, the printed call frees only one of the two, and `opal_setup()` stops: "Parameter 'length_comp_theta' elements sharing 's' differ in estimate." Reproduction: two fleets a and b, `share = "s"`, both fixed, only a affected (`h.R`). The error is clear and `share` was set by hand here. Adding the fleets that share to `target` would fix it.
* **C. Two pieces of the new code are untested.** The tests in `test-setup-start-messages.R` still pass when `encodeString()` is replaced by plain quotes, and when the call names all affected fleets instead of only those with fixed theta. Both work now (see below). One test with a quote in a fleet name and one free fleet covers both.
* **D. CONFIG-SPEC row**: "in model bins" should be "in the bins the likelihood reads" (the data's bins), the point of finding 4.
* **E. `pr-draft.md`**: the first paragraph still says the fitted distribution "is too narrow". "Every printed call runs as printed" has exception B.
* **F.** The printed calls return a changed `cfg` but do not assign it. `cfg <- parameter_values(...)` would be safer to copy.

## What I checked

1. **Old and odd lists.** The opal 0.0.3 list, with lengths and weights prepared by that version's own functions: whole fish set up with no message, and the objective equals the base (70327.3447882). 324 changed lists (each `lf_`/`wf_` field dropped, shortened, given an `NA` or doubled, and 60 random sets of 2 to 4 fields dropped): 258 set up at the base and the same 258 at the head. 400 random calls of `prep_lf_data()` and `prep_wf_data()` (sizes with NA, infinite, 3e9 and 1e-300, caps, odd `removal_switch_f`): same result or same error text as the base in all 400.
2. **Does the guard hide a message that is due?** I found no such case in a list the engine can evaluate. The guard needs the fields the engine needs, with the engine's fallbacks. It covers the reading, not the writing of the text; nothing I tried made that part fail.
3. **Theta call** (`h.R`). Printed only where the engine's map fixes theta of a named fleet, and only for those fleets. Checked: all fixed; one of two fixed; only the fleet without samples free; shared and free; shared and fixed among named fleets; imported shared maps; default preset estimated and fixed. In each case except B, the call frees exactly the named fleets.
4. **Printed calls.** Run as printed for lengths and weights, with fleet names holding double and single quotes, double spaces, a backslash, a percent sign, brackets, a semicolon, a tab (lengths), accents and Japanese characters (lengths). In a C locale the accent is printed as an escape that parses back to the same name.
5. **`removal_switch_f` missing.** The weight likelihood does not read it as "none removed": the model stops with "object 'removal_switch_f' not found". But the import does read it so (`R/opal-legacy.R:687`), and `prep_wf_data()` alone does not write the field. So the exception is right: no wrong message can come from it for a model that runs, and saying nothing would lose the message for a weight-only preparation.
6. **Filter removed.** The adapter no longer filters on `use`. `removal_switch_f` and the fleets kept in the preparation cover it; fleets not fitted stay silent.
7. **Nothing else changed.** Data, parameters, map, objective (18391.8513052806) and gradient for `io_yft_obs` are identical to the first-round base (3c0a5322; 2156b980 differs from it in documents only). One message per component.
8. **Mutations** (`mut2.sh`, `test-setup-start-messages.R` only): removal filter 3 failing tests, 5% margin 1, `pmax` 1, stored cap 1, `tryCatch` 1, `n_fi` fallback 2, theta map 1, plain numbers 1, quoting 0, all fleets as target 0.
9. **NEWS and help** agree with the code.

## Opinion on the length of the message (not a finding)

Yes, the shorter form is clearer. For `io_yft_obs` the message is 1,126 characters and says "median share lost to emptied bins" ten times. I would write the legend once:

"Affected (median sample size, median share of fish lost): fishing_hd_1 (5, 11%), fishing_ll_1 (3, 40%), ..."

* Keep words for samples left out, as they apply to few fleets: "fleet_1 (2.3, 58%, 1 of 75 samples left out)".
* A fleet named only for a left-out sample has no share above 5%. Leave the share out there, "fishery 9 (304, 1 of 88 samples left out)", and drop it from the legend when no fleet has one.
* Several tests and the CONFIG-SPEC row match the present wording and would change.

## Tests run on 15c67344

`setup-start-messages` 45 tests, `spec-369-dm-rounding` 24, `opal-legacy` 55: 0 failures, 0 errors, 1 skip. Not run: the full suite and R CMD check.

---

# Last check, head 21607e32 (base 1e212697), 2026-12-22

**Verdict: clean.** No findings. Script: `n.R` in `/tmp/claude-0/s/191430816612/scratchpad/r4/`.

1. **A, direct-call advice.** Followed on the `k.R` case (`factor(c(1, NA, 2))` for lengths and weights), the Hessian diagonal is 29.6, 0.25, 0.525, 0.052, with smallest eigenvalue 0.052: every free theta has curvature.
   * Without priors, `log_lf_tau` of fishery 3 is still flat at these scaled-down sizes, because most of its samples round to 1 fish. With the whole advice followed (fish measured, no `var_adjust`) it is not: 99.6, 16.7, 0.98, 0.28 without priors.
2. **Shorter list.** The figures for `io_yft_obs` are the same as before for all 10 fleets. It reads clearly for a share only, a left-out sample only (the legend then drops the share), both, and a mix: "fishery 1 (5, 8%), fishery 2 (5, 1 of 3 samples left out), fishery 3 (5, 8%, 1 of 3 samples left out), fishery 5 (0.3, 1 of 1 samples left out)". The mix agrees with the table behind it.
3. **C to F** are done. Both printed calls run with `cfg <-` and change `cfg`; after the first, the message no longer mentions theta; after the second, there is no message. The quoting and the "fixed fleets only" rule now have a test (the two mutations were not repeated).
4. **After the rebase.** The four earlier commits are unchanged (`git range-diff`). Against dev 1e212697 only the 11 files of this PR differ, and the only R lines removed are those of the old rounding message and its helper.
   * `io_yft_obs` with the catch of one fleet removed in two steps gives the rounding message, the bias adjustment message and the no-catch warning once each from `opal_setup()`, and none again from `opal_obj()` or `opal_rtmb()`. A fit was not started.
   * Data, parameters, map and objective (18391.8513052806) for unchanged `io_yft_obs` are the same as at 3c0a5322.
5. **Documents.** The CONFIG-SPEC row, NEWS and `pr-draft.md` agree with the code. The PR text states exception B, and that the full suite and R CMD check were not rerun on this head: update that sentence when your run is done.

Tests: `setup-start-messages` 46, `spec-369-dm-rounding` 24, `spec-368-composition-no-catch` 10, `bias-adjustment-config` 4, `opal-setup-catalogue` 4: 0 failures, 0 errors, 0 skips. Not run: the full suite and R CMD check.

# Check of the Gemini fixes, head a175fbee (base b2fa93c0)

**Nearly clean: no blocking finding, 1 should-fix, 5 nits.** Nothing that set up before stops, and no number changes.

## Findings

**A. Should-fix, verified. For an import whose sizes were scaled or capped before the import, the message promises what its sizes call cannot do.** `R/composition-schemes.R:475-494` (`sizes`, the calls, "(run both: one alone does not help)"), `R/opal-legacy.R:1817` (`stored`).
The import's table then holds the scaled counts and `var_adjust` is 1. The printed `weights(..., var_adjust = 1, n_cap = NA)` changes nothing. Only theta is freed, on the scaled sizes: the "one alone" that the message says does not help.

| Import (`prep_lf_data()`, theta fixed) | Median sizes before | After both calls | Message after |
| --- | --- | --- | --- |
| counts scaled before preparation | 2.3 / 1.2 | 2.3 / 1.2, theta free | still there, now without a call |
| whole counts, `lf_cap = 5` | 5 / 5 | 5 / 5, theta free | still there |
| whole counts, `lf_var_adjust = 50` | 2.3 / 1.2 | 115 / 60, theta free | gone |

With theta already estimated in the first import, the sizes call is printed alone and does nothing.
The text does not say that the table may hold scaled counts. The tests cannot see this: `expect_way_out()` compares the sizes with the table's counts, not with fish measured.
Suggested: print the sizes call only where it changes something, and for an unchanged import say in words that sizes scaled or capped before the import must be replaced by the fish measured in `cfg$data$compositions`; `weights()` cannot restore them. Reproduction: `r.R` in the scratch directory `/tmp/claude-0/s/191430816612/scratchpad/r4/`.

**B. Nit, verified. Removing the cap also changes fleets that are not named, and only a code comment hints at it** (`R/composition-schemes.R:484`, "all fleets share one cap"). With `n_cap = 5` and only `a` named, `b` goes from 5 to 1000 fish, with its theta still fixed. Suggested comment: "removes the cap for all fleets, also those not named".

**C. Nit, verified. A fleet that shares theta is freed without a word.** `b` not named, `var_adjust` 20: theta is now estimated jointly from `a` at 100 and `b` at 50 (scaled down). Setup works. It also works when the sharer has no samples or `use = FALSE` (one free theta). A comment on the call would do: "with the fleets that share it".

**D. Nit, verified. "(run both ...)" is also printed above three calls** (with the cap line). "run all, in order" fits every case.

**E. Nit, verified. `var_adjust` below 1.** The sizes call lowers the size (6 to 3) and the message stays. The advice is right, but it does not cure the rounding.

**F. Nit, read only.** The header comment of `.opal_dm_rounding()` has a broken wrap ("NULL when / the / component", `R/composition-schemes.R:360-362`).

## The points asked

1. **Rule: right.** My own calculation on `io_yft_obs` gives the same fleets and the same printed figures: 11 of 16 at `var_adjust` 1 (`fishing_gi_4` 46.2%, the lowest named; `fishing_other_1` 23.9%, the highest not named), and all 16 at 5. The tests for 5 of 20, 5 of 21, exactly 5%, left-out samples and all left out pass, and fail when the rule is altered. No help, spec, NEWS or code text still states the median rule.
2. **Printed calls: work** (setup runs, theta estimated for the named fleets) with theta rows present, absent for some or all, shared, and shared with one absent; default preset, legacy import unchanged and edited; a cap; a cap added to an import; theta estimated already for some or all. Sizes become the table's counts; see A for when those are not fish. For weights I ran only the import without `log_wf_tau`; the other weight cases rest on the PR's tests, which pass.
3. **Side effects:** A, B, C.
4. **Gemini 2 to 9:** done as in the triage. 2, 3, 4 and 6 have tests that fail when the fix is undone. 5.1, 8 and 9 are in the text. 7: I did not check each `skip_on_cran()`.
5. **No change:** `io_yft_obs` data, map and objective (18391.8513052806) have the values of the earlier rounds; the Opakapaka import with `lf_var_adjust = 50` has the same data, map, objective (66185.9123058796) and gradient at base and head. 324 damaged lists: the same 258 set up at both. 400 random preparation calls: identical.
6. **Message:** clear and true in the forms I printed, apart from A to D. The direct form is right.
7. **Tests:** the changed expectations in the spec tests follow from the user's rule only. `test-setup-start-messages.R` 365 expectations, `test-spec-369-dm-rounding.R` 133, `test-opal-legacy.R` 963: 0 failed, 1 skip (extended test).
   Of 17 mutations, 14 are caught. Not caught: the constant at 0.24 (harmless: no test case lies between), `any(capped)` dropped from `sizes` (`R/composition-schemes.R:475`), and the `group == "all"` filter. The last 16 ran against the rounding tests only, not the full files.
8. **Documents:** help, CONFIG-SPEC row, NEWS entry and `pr-draft.md` match the code. They need A too: CONFIG-SPEC says "or possibly applied to stored fields". The simulation figures in `pr-draft.md` are Gemini's, as it says; I did not rerun them.

Not run: the full suite, R CMD check, and the fits after the printed calls.

# Check of the last commit, head 9876db1d (a175fbee..9876db1d)

**Not yet clean: 1 should-fix (one line), 3 nits. The earlier findings A, B, C, D and F are fixed.**

## Findings

**G. Should-fix, verified. The cap call can be missing: the cap is read from fleets that are not fitted.** `R/opal-legacy.R:1814`, `table_cap = rep(r$n_cap[!is.na(r$n_cap)][1], n)`. This takes the first cap in the table, also from a fleet with `use = FALSE`. The adapter reads the cap from the fitted fleets only, and unequal caps are allowed for the others.
Case: fleets `b`, `a` in that order; `b` is `use = FALSE` with `n_cap = 50000`; `a` has 100 fish and `n_cap = 5`. The message names `a` (5) and says "use the number of fish measured", with no call. With the order `a`, `b` the call is printed and works. At a175fbee the call was printed whenever any cap was set.
The reverse also happens: a cap of 50 on the disabled `b` alone prints the cap call for `a`, which has no cap. That call is harmless.
Suggested: take the cap from the rows with `use` TRUE, as `.opal_adapter_compositions()` does.

**H. Nit, verified. An import scaled before it, with a table cap that binds only once the counts are corrected.** Counts divided by 50 before the import, then `n_cap = 50`: no cap call, because the cap does not bind on the scaled counts. After the counts are corrected and theta is freed, the sizes are 50, not 115 and 60, and the message is gone. For an import, printing the cap call whenever the fitted fleets have a cap would cover it.

**I. Nit, verified. `var_adjust` below 1 can print a cap call that changes nothing** (`R/composition-schemes.R`, `size <- pmax(...)`). 5 fish, `var_adjust` 0.9, cap 5.5. The cap is applied before `var_adjust`, so `n * var_adjust >= cap` alone is the right test.

**J. Nit, verified. "one alone does not help" was dropped, rightly, where only a theta row is missing, but the bins line still says "no cure where var_adjust or a cap has scaled the sizes down" when the cap does not touch the named fleet.** The sentence is conditional, so it is not false.

## The points asked

1. **A: fixed.** I corrected the counts as the message says, then ran its calls, for counts scaled before the import, `lf_cap = 5` and `lf_var_adjust = 50`. Each time the median sizes are 115 and 60, the fish measured; theta is estimated for both fleets; the message is gone.
2. **Conditions:** right for a cap that binds only at `var_adjust` 1, a cap that binds only an unnamed fleet (rightly no call), a missing theta row with right sizes, and different `var_adjust` with and without a cap. For weights: a cap with `var_adjust`, and different `var_adjust` with a cap. The weight case with right sizes gave no message, so a missing weight theta row alone was not tested. Exceptions: G, H, I.
3. **B, C, D: true** wherever I saw them printed, except the harmless cap call in G and I. "One alone does not help" appears only where a size changes and theta is freed.
4. **`group == "all"` filter: safe to remove.** A theta row with another group stops `opal_setup()` before the message, on a configuration, an unchanged import and an edited one: `opal_setup_reference` if the group does not exist, `opal_stage_sex` if it does. The adapter refuses it again (`R/opal-legacy.R`, `.opal_adapter_parameters()`). A theta row with target `NA` still sets up.
5. **CONFIG-SPEC and `pr-draft.md` match the code,** except G: both say the cap call is printed where the cap holds a named fleet's size down.

Tests: `test-setup-start-messages.R` 400 expectations and `test-spec-369-dm-rounding.R` 133, 0 failed. The Opakapaka import has the same data, map, objective and gradient as at b2fa93c0. Not run: the full suite, `test-opal-legacy.R`, R CMD check, new mutations.
Reproduction: `v.R` (G) and `v2.R` (H, I, weights, groups) in `/tmp/claude-0/s/191430816612/scratchpad/r4/`.

# Check of the cap fix, head 50dbdaaa (9876db1d..50dbdaaa)

**Clean. G, H and I are fixed.** I read the diff and reran `v.R` and `v2.R`. G: with the disabled fleet first or second, the cap call is printed and the size goes from 5 to 100; a cap on the disabled fleet alone prints no cap call. H: after the counts are corrected and all printed calls run, the sizes are 115 and 60, theta is estimated and the message is gone. I: no cap call. `use = NA` and `var_adjust = NA` stop `opal_setup()` with its own error (`opal_setup_likelihood`) before the message. With no fitted fleet, there is no message; with no fitted fleet that has a cap, no cap call. A data list without `lf_var_adjust` gives no error: an import sets up, and prints the cap call when its table has a cap; for the helper called directly with `import = FALSE` the cap call is left out, but a configuration prepared by `opal_setup()` always has the field. `test-setup-start-messages.R`: 406 expectations, 0 failed. CONFIG-SPEC matches. `pr-draft.md` needs two small updates: line 18 does not say that an import with a cap always gets the cap call, and line 36 still says 400 passed. Not run: the full suite and the other test files at this head.
