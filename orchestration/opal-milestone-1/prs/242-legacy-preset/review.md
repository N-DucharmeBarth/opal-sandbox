# #242 legacy preset and adapter: pre-PR review

Branch `242-legacy-preset` (fork) at 83b386f, base `upstream/dev` 3efc6f8.
Worker notes and draft: sandbox `claude/opal-milestone-1-242-legacy-preset`
@ 1be2eb2. Reviewer session_01DnfY2Fb5v3dUHBR6uUAyHp, 2026-12-14. Report
only; nothing pushed to the fork.

Counts: **1 blocking, 2 should-fix, 7 nits, 4 design questions.**

## Blocking

### B1. Edited likelihood weights are silently ignored when the source has `lambdas` (verified)

`R/opal-legacy.R:744-748` puts `lambdas` in the record's `values` entry,
and `.opal_adapter()` restores it (`:797`, `data[names(v$data)] <- v$data`)
whenever the `values` hash matches. That hash
(`.opal_legacy_hash_values()`, `:709-716`) does not cover
`cfg$likelihood`. When the source data list has `lambdas`, an edit to any
`likelihood.lambda` row (index, recruitment, initial recruitment, prior,
penalty, and also length or weight compositions) is dropped with no
message. The adapter runs 0.2.0's original weights.

Reproduced: opakapaka quickstart with `data$lambdas <- list(rec = 0.5, lf = 1)`
(identity round trip holds). After the import:

* recruitment lambda set to 2 and index lambdas to 3: no message,
  `out$data$lambdas` is still `list(rec = 0.5, lf = 1)`. Without the record
  the same tables give `rec = 2`, `cpue = c(3, 3)`;
* length-composition lambda of `fleet_01` set to 7: the
  "Compositions changed" message fires (the `derived` hash covers those
  rows), but `lambdas$lf` is still 1, and the objective is identical
  (`identical()`) to the unedited model.

No bundled model has `lambdas` (`io_yft` builds its weights through
`lf_var_adjust`), so the identity and recompute tests pass. Spec §8.4 lists
the `values` entry as the parameter list, prior list and converted data
vectors; `lambdas` is not in it. This also breaks the §8.4 rule that an
engine-read entry is used only while the rows it came from are unchanged.

Fix: drop `"lambdas"` from `value_fields` (the adapter already derives
`lambdas` from `likelihood` and `prior_mapped_only`). Check that identity
still holds for a source with `lambdas` (the record's layout restores
element order and storage modes). The other option is to add `cfg$likelihood`
to the `values` hash, but every likelihood edit would then also recompute
the parameters. Add a test: a source with non-default `lambdas` gives
identity, and an edited `likelihood.lambda` reaches `out$data$lambdas`.

## Should-fix

### S1. `init_from(opal_obj)` re-tapes the model when the fit already holds the parameter list (verified by reading; plausible failures)

`.opal_init_parameter_list()` (`R/opal-legacy.R:1503-1510`) calls
`RTMB::MakeADFun(cmb(opal_model, x$data), x$parameters, ...)`, evaluates
`fn` and returns `parList(par)`. A fitted `opal_obj` already stores that
list: `fit$parameters <- obj$env$parList(opt$par)` (`R/opal-fit.R:689`,
read by `.opal_fit_or(x$fit$parameters, x$parameters)` in
`R/opal-object.R:419`). The re-tape also:

* drops `x$makeadfun_args`, which `.opal_obj_make_runtime()` and the
  rebuild in `opal-fit.R:1006-1016` pass (#265);
* uses the raw `x$data`, not `.opal_runtime_data()` (prior_mapped_only
  resolution);
* costs a full tape and an evaluation (an inner Laplace optimisation for
  random-effects models), which takes seconds to minutes for io_yft-sized
  models;
* has a dead fallback, `x$fit$par`, which the opal fit structure does not
  have.

The test (`test-opal-legacy.R`, "init_from() writes estimates") builds a
fake `x$fit$opt` and so never meets a real fit.

Fix: `x$fit$parameters` when not NULL; else stop "no fit" (or re-tape
through `.opal_obj_make_runtime()` only as a fallback for objects without
it). Test with an object whose `fit$parameters` is set. This answers the
worker's open question 3: no new stored `parList` is needed for #248.

### S2. Four adapter behaviours are untested: 4 of 16 mutants survive (verified)

Mutation run: 16 single-line mutants of `R/opal-legacy.R`, with
`test-opal-legacy.R` run against each. 12 were caught (cpue `se`
perturbed by 1e-15, table-to-engine conversion perturbed by 1e-15, no
restore of the -1 catch cells, no restore of the derived fields, `values`
hash forced to match, numeric level order, cpue row order, `var_adjust`
left out of the counts, bounds never default, cumulative phase values,
catch month, `derived` hash forced). These survived:

| Mutant | Line | What is untested |
|---|---|---|
| `removal[f] <- 0L` | `:1438` | `removal_switch_f` = 1 for a fleet whose used compositions are all `use = FALSE` (no bundled fleet has it) |
| `if (FALSE)` for prior lambda | `:1296` | `prior_lambda` other than 1 written to the 0.2.0 prior `lambda` |
| index month always the step's first month | `:266` | placement of an index row at its own month inside a multi-month step (masked by the record's `cpue_data$month`) |
| catch hash forced to match | `:808` | -1 cells restored after an edited catch table (spec: then 0) |

Fix: one small test per row (for example, opal_baseline with one fleet's
length likelihood `use = FALSE`; a prior with `lambda = 0.5`; a quarterly
index row in month 2 imported at month 2; wcpo_bet with an edited catch row
gives 0 at [265, 1, 12]). With B1's fix, also add the lambda test.

## Nits

* N1. Error style: user-facing errors in `opal_from_legacy()` and
  `init_from()` use `stop()` with no id (`:112`, `:116`, `:120`, `:123`,
  `:127`, `:132`, `:411`, `:519`, `:551`, `:1468`, `:1472`, `:1483`,
  `:1505`). `opal_config()` uses `.opal_abort("config_argument", ...)`,
  and the file itself uses ids for `legacy_calendar` and
  `legacy_sample_collision`. Suggest `.opal_abort("legacy_argument", ...)`
  (spec §9 row) for the argument errors, and `legacy_not_imported` for
  `n_season` and `sel_fa_external`.
* N2. `legacy_calendar` is used for three texts (`:170`, `:186`, `:203`);
  spec §9 gives only the step-count text. List the other two, or use the
  argument id for the wrong-type case.
* N3. Spec §8.4 table, `values` row: still says the hash covers "the
  `parameters` rows, the length settings and `dt`". The paragraph under the
  table gives the full coverage; align the row, or have it point to the
  paragraph.
* N4. Spec §8.5, io_yft row (worker's open question 1): measured 15 of 1114
  samples differ in `lf_n_int`/`lf_n_int_fi` (15 of 43446 cells in
  `lf_obs_ints`), and 52 samples have a half-integer effective n. "A few"
  is fair. Suggest "differ by 1 where the effective n is a half-integer
  (15 of 1114 io_yft samples)".
* N5. `.opal_legacy_settings()` ends with a right assignment
  (`settings[...] -> out`, `:383`), which no other code in the package
  uses.
* N6. `.opal_adapter_data()` writes catch with `c3[cbind(step, 1L, f)] <-
  value` (`:1163`): two pieces of one fleet in one step would overwrite,
  not add. This is hard to reach today (observation timing other than 0 is
  refused first; not checked whether opal_data() rejects duplicate rows), but it is cheap
  to accumulate defensively.
* N7. `setup_legacy_recomputed` text: "Parameters and Compositions changed
  since import: the engine's parameters and compositions inputs ..."
  (capital in the middle, "compositions inputs"). It matches the spec
  template; consider "parameter and composition inputs".

## Design questions (not blocking)

* D1. `init_from()` takes a list keyed by 0.2.0 engine names
  (`log_B0`, `par_sel`, ...). This name set goes away in stage 1b. #248
  and the stage 1b engine may want a table-keyed form too (a data frame
  with quantity/parameter/version/target/index and value, as
  `opal_config_parameters`), so that a fit from the new engine feeds it
  without the 0.2.0 layout (DESIGN §7: no public API tied to positions).
* D2. The record is an element `cfg$legacy` of the configuration. #244's
  verbs, `print.opal_config` and any saving or serialisation must carry it
  unchanged, and must not expose it as a table. `rlang::hash()` of data
  frames also depends on the rlang version and on attributes such as
  `row.names` type, so a configuration saved and reloaded under another
  rlang may give a "recomputed" message with no edit. That is safe (the
  model is the same), but the message would confuse. Worth one sentence in
  §8.4.
* D3. Under `preset = "legacy"`, `opal_config()` writes the default
  `"logistic"` forms and no biology versions until #246 (accepted, §8.1
  text). The structure test documents the scope; fine.
* D4. Muffled `opal_config()`/`opal_data()` messages during import (open
  question 2): agree. They describe choices the import makes, not the
  user's. `legacy_month_outside_step` is raised outside the muffling and
  reaches the user, and warnings pass through. Consider listing in the
  `opal_from_legacy()` docs that the import is silent apart from that
  message.

## Checked and clean

* **Identity round trips**: the four `identical()` tests compare the whole
  `data`, `parameters` and `map` lists (not selected fields), plus
  `bounds` NULL, `random` empty and `phases` NULL, under
  `expect_silent()`. The mutants show they are sensitive to 1e-15 changes
  in engine-read values (cpue `se`), to row order and to the record's
  restores. The parameter list and map come from the record in the
  identity path, but the recompute test checks them `identical()` from the
  tables (the 1e-15 conversion mutant fails it), so table-to-engine
  conversion is covered.
* **Invariants 4 and 5**: the diff touches no engine file (`R/opal-model*`,
  `prep-*`, `rebin_matrix()`, `opal-object.R`, `opal-fit.R` are unchanged);
  no contract or checksum change. Golden test via the legacy path:
  `fn`/`gr` identical to the direct model at start and MLE.
* **0.2.1 behaviours**: `rebin_matrix()` and the pooled end-bin edges
  (#221) are untouched, and the adapter reaches them only through
  `prep_lf_data()`/`prep_wf_data()`. The adapter returns no
  `makeadfun_args`, so the #265 restrictions are not bypassed (see S1 for
  `init_from()`). The random-effect start check is untouched.
* **U1**: one series with four quarterly versions gives the same
  `cpue_data`, `log_cpue_q`, `log_cpue_tau`, `lambdas`, `par` and objective
  as four series. Creep on a split index gives `stage_versions`. Index
  observation terms that are estimated are shared through the
  duplicate-row path (`anyDuplicated(i[r$estimate])`, `:1055`).
* **A1**: mirror slots are copied and share map levels. The test checks two
  estimated `par_sel` entries and a finite objective.
* **A3**: the parameter-list path is correct. Origin is `"user"` on changed
  rows only, and a round trip of the source list leaves the table
  identical.
* **A11**: spec rows added; `wf_edge_tol` default matches `prep_wf_data()`
  (1e-8 x width), and `lf_allow_misaligned` is derived from
  `composition_require_aligned`.
* **U5**: bounds equal to `get_bounds()` give NULL (from the table, not
  stored); priors are imported per element and written back exactly
  (recompute test, 1e-14).
* **U4 / origins**: `.opal_structure_tables()` already writes `"preset"`
  under the legacy preset; the new loop covers `timing`, `parameters`,
  `likelihood`, as spec §5.3 says. Tested both presets.
* **Hash-guarded record**: the `values`, `derived` and `catch` guards work
  for parameters, compositions and catch (except B1 for weights); edits
  give `setup_legacy_recomputed`.
* Test run on 83b386f (R 4.6.2, NOT_CRAN=true): `test-opal-legacy.R` and
  `test-golden-opaka.R` 842 expectations, 0 failures, 0 warnings, 0 skips.
  No `options()`, environment, RNG or file leaks; the tests cache through
  `.opal_test_cache` only.
* Downstream: no caller outside the new file and its tests (package,
  `dev/`, `data-raw/`, vignettes). `_pkgdown.yml` lists both topics. The
  #244 overlap is NAMESPACE/_pkgdown only (ignored as instructed).
* Not run: full `R CMD check` and `check_pkgdown()` (the worker reports
  check with 2 NOTEs as on dev).
