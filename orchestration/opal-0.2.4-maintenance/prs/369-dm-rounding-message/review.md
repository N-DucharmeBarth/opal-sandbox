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
