# Review of `380-truncate-warning` at 032bb70a (base 8e71f5f1)

**Verdict: good. Nothing blocking.** No result changes. The warning comes when it should, once, and with the right shares. One thing should be fixed: the second way out, as `opal_setup()` prints it, can end in an error (V1). The rest are nits.

Scripts and logs: `/tmp/claude-0/s/191430816612/scratchpad/r5/t380/`.

## Should fix (minor)

### V1. The second way out fails in `opal_setup()` when a whole sample lies outside the range
`R/composition-schemes.R:399-400` ("set their counts to 0")

If all fish of a sample are outside the range, setting their counts to 0 in `cfg$data$compositions` leaves a sample without fish. `opal_setup()` then stops: "The configuration's `data` is not an opal_data object as opal_data() stores it; rebuild it with opal_data()". The user did what the warning says. The check itself is older (`R/opal-config.R:654`): `opal_data()` drops samples without fish, so the edited table no longer matches.

* Verified: two fleets, one sample with no fish in the range (`s.R`, case `allout`; `j.R`; `k.R`). After `cfg$data <- opal_data(cfg$data)` the setup runs without the warning. Direct calls drop such a sample themselves and are fine.
* Fix: for `opal_setup()`, say where and how, for example "set their counts to 0 in `cfg$data$compositions`, then run `cfg$data <- opal_data(cfg$data)` (it drops samples with no fish left)". CONFIG-SPEC's row and a test with such a sample go with it.

## Nits

* **V2. No warning for an import whose list lacks `lf_var_adjust` or `lf_row_fi`** (or the `wf_` ones). `R/composition-schemes.R:414`, `:416`. `opal_from_legacy()` itself accepts such a list (it takes 1, and the order by fishery), so the check could too. The preparation always writes both fields, so only a list edited by hand is affected. Verified (`j.R`). Fix: leave `var_adjust` out of the product, because it is one value per fishery and cancels in the share; and give `row_fi` the fallback of `.opal_legacy_comp_rows()`.
* **V3. The help is not true for samples on bins of their own.** `R/opal-verbs.R:762-763` says that counts outside the range are added to the end bins "whatever `tails` is"; `R/prep-lf.R:88-90` and `R/prep-wf.R:53-55` say the same in short. Samples on their own bins are not pooled and the range does not apply to them. Add "for samples on the model's bins" once, in `weights()`.
* **V4. Two gaps in the tests** (the code is right in both):
  * *Options after an exit in the middle.* With `on.exit()` in `.opal_prepare_quietly()` replaced by a reset after the call, all tests pass. A test: `tryCatch(opal_setup(cfg), warning = identity)`, then both options are `NULL`.
  * *Order of samples in an unchanged import.* With `pooled[unlist(row_fi)] <- native_i` replaced by `pooled <- native_i`, all tests pass. A test needs an import with samples on the grid and on their own bins, given in another order than by fishery.

## What I checked

1. **No result changes: confirmed.**
   * 3,000 random direct calls (lengths and weights, three likelihoods, own and native bins, cap, `var_adjust`, kept and removed fisheries): data lists and all other warnings are `identical()` to the base.
   * 14 configurations through `opal_setup()`: six small ones, and `opal_baseline`, `opakapaka`, `wcpo_bet` and `io_yft` as imported and with `"truncate"`. Engine inputs, objective, gradient and report are `identical()`. `wcpo_bet` is not finite at its start in either version, so only its inputs were compared.
2. **True in every case: yes.** In the 3,000 calls it came in exactly the 1,030 where my own rule says so; fishery, share and the named end agree in all.
   * *Prediction side, by reading:* `.opal_composition_registry()` cuts the matrix to the range for native samples, lengths and weights, and `"accumulate"` adds the outside rows to the ends. Samples on their own bins keep all their bins on both sides.
   * *Edges:* the first bin outside counts and the first inside does not. One-sided ranges name only their end.
   * *Silent* for `"accumulate"`, unfitted and not kept fleets, removed fisheries (weights), samples without fish, and no fish outside.
   * *Weight grid:* a native weight grid narrower than the model's weights loses predicted fish with both `tails`. No data are pooled there, so silence is right.
   * *Reading:* a component with `lambda = 0` still warns, as in #369.
3. **Once: yes.** One per component from `opal_setup()` with new data, from unchanged imports, and from imports edited in `use`, `min_size`, `lambda` or steepness. `opal_from_legacy()`, `opal_obj()`, `opal_fit()`, `opal_update()`, `opal_check()`, `opal_estimates()`, `opal_data_weights()` and printing give none; none of them prepares the data again.
4. **Shares: right,** against the raw counts, also with `n_cap` and `var_adjust`. After an import with `var_adjust` they equal those of the direct call. With a cap before the import, the samples count with their capped sizes, as the help says.
5. **Ways out: both work, except V1.** Run on nine configurations: small ones with one, two and three fleets, `opal_baseline` (lengths and weights), `opakapaka` and `io_yft`. No warning afterwards, and a finite objective. The printed call also works on an unchanged import. For direct calls the package's tests run both, for lengths and weights.
6. **Option `opal.setup_fleets`: right.** It is `NULL` after a normal call, after `tryCatch(warning = )`, and with `options(warn = 2)`. Only a direct call made inside a warning handler during `opal_setup()` would see it: it then names a fleet instead of a fishery. That is harmless.
7. **Texts:** true and clear, apart from V1 and V3. The vignette's advice is right. The NEWS entry in `pr-draft.md` is fine. The figures (86%, 11%, 606%; 1 to 2%) are those of the brief. **I could not compare them with issue #380:** this session has no access to it.
8. **Tests:** with the direct check removed, tests of both files fail. I broke the code in 17 places, one at a time; 13 were caught. Two of the other four are V4. The other two change nothing visible in these tests: `var_adjust` (it cancels, see V2), and the names set to `NA` for unfitted fleets in `.opal_adapter()` (`R/opal-legacy.R:995`), where `removal_switch_f` already keeps the fleet out.

## Not run

The full suite (running elsewhere), R CMD check, `roxygenise()`, rendering of the vignette, Windows. The port `local-380` was not reviewed. Fields missing from an import were tried on lengths only, apart from a first part of the weight fields.

# Check of the fixes (d1969e0b)

**Clean. V1 to V4 are fixed as described.** `j.R`: an import without `lf_var_adjust` or `lf_row_fi` now warns; everything else ends as on dev (same errors, same objective). Both mutations of V4 now make a test fail (`mut4.py`), and without them all 166 expectations of the two test files pass.

**Always printing `cfg$data <- opal_data(cfg$data)` is harmless in every case I could think of** (`k2.R`). Where nothing was changed it returns the same object; `opal_setup()` itself refuses a configuration for which that is not so. So running it twice (lengths and weights both warn), or without setting any count, does nothing. After setting the counts to 0, the setup ran without the warning and with a finite objective in eight cases: one sample gone; a whole fleet gone (as set up by default, and with each of the two likelihoods named); every sample of the model gone; and three opakapaka imports, one of them unchanged since the import. No new warning appeared. `opal_data()` says which samples it drops.

Not run: the full suite, R CMD check, `roxygenise()`.
