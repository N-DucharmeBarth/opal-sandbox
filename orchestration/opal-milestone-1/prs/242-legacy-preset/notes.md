# #242 legacy preset and adapter: worker notes

Fork branch `242-legacy-preset` on upstream `dev` 3efc6f8. One commit.
Brief: `brief.md` beside this file. PR text: `pr-draft.md`.

## What the branch does

* `R/opal-legacy.R` (new, all #242 code):
  * `opal_from_legacy(data, calendar, parameters, map, bounds, random, phases)`
    (exported): 0.2.0 inputs to an `opal_config` with the legacy preset.
    Builds `opal_data()` tables (catch at the step's first month, positive
    entries only; index rows at their month when inside the step, else the
    first month with `legacy_month_outside_step`; composition counts
    `obs * n * var_adjust`), calls `opal_config(preset = "legacy",
    catch_method = "harvest_rate", length_bins = )` with its messages
    muffled, then writes settings (first_catch_step, n_age, min_age,
    length/weight edge tolerances, weight grid, growth_plus_group,
    prior_mapped_only), versions (selectivity forms from `sel_type_f` /
    `sel_basis_f`; growth, growth_variability, biology vectors with basis
    from length, length_weight; all `"base"`, version_map target NA),
    parameters (values, map -> estimate/share, bounds, phases, random,
    priors), the phases table (explicit form) and likelihood rows. Every
    row origin `"preset"`.
  * `.opal_adapter(cfg)` (internal, temporary): configuration -> list(data,
    parameters, map, bounds, random, phases) for `opal_obj()`. Every field
    is derived from the tables; the record (`cfg$legacy`) then restores
    layout, engine-unused columns and the hash-guarded values/derived/catch
    entries (spec 8.4). Edited rows -> `setup_legacy_recomputed` message.
    Stops with the 9.5 ids on what this engine cannot run (catch method,
    timing, intervals, spawning/recruitment, partitions, deviations,
    initial state, per-step versions other than catchability, analytic q,
    sexed compositions). opal_setup() (#243) owns full validation.
  * `init_from(cfg, fit)` (exported, gap A3): fit (opal_obj with a fit, or
    an engine-scale parameter list) -> `parameters.init`, origin "user" on
    changed rows. The opal_obj path re-tapes the model to call
    `env$parList()`; only the parameter-list path is tested (no fitted
    object in the tests; the opal_obj path is a thin wrapper).
* Gap items: U1 (per-step catchability versions of one index -> separate
  0.2.0 indices; creep estimated or nonzero on a split index ->
  `stage_versions`), A1 (mirrors in version_map: copies of the version's
  slots, shared map levels), A3 (`init_from()`), A11 (spec rows), U5
  (legacy keeps 0.2.0 priors/bounds exactly: they are imported values),
  U4 (origin rule below).
* Hand-offs from wave 2: `len_bin_*` via `opal_config(length_bins = )`,
  `weight_bin_*` settings from the legacy list; absent catch = zero (only
  positive catch rows; -1 restored from the record); io_yft_obs is not
  touched (the legacy path imports `io_yft_data`).

## Shared-file edits (for #244 and the maintenance PRs)

* `R/opal-config.R`: 7 lines at the end of `opal_config()` (legacy preset:
  origin "default" -> "preset" in timing, parameters, likelihood) and the
  `@param preset` / `@seealso` roxygen. No other change.
* `_pkgdown.yml`: `opal_from_legacy`, `init_from` appended to the
  "Configuration" reference section (#244 may add verbs in the same block).
* `dev/CONFIG-SPEC.md`: §5.3 (origin under the legacy preset), §6.1
  (`init_from()`), §8.1 (structure test scope before #246), §8.2 (not
  imported: `n_season > 1`, `sel_fa_external`), §8.3 (par_sel by
  version_map, mirrors A1, map fresh labels, bounds/random/phases rule, U1
  paragraph, A11 rows), §8.4 (`catch` entry, hash coverage, dropped
  default fields). Not touched: §6.2/§9.3 (verbs, #244).
* `tests/testthat/test-golden-opaka.R`: one new test (golden model through
  `opal_from_legacy()` and the adapter, fn and gradient identical to the
  direct model and equal to the reference at start and MLE).
* Not touched: `R/opal-object.R`, `R/opal-fit.R`, `NEWS.md`.

## Design decisions (sent to the orchestrator as the early message)

1. U4: under `preset = "legacy"` every default row is `"preset"`; data rows
   stay `"data"`; imports are all `"preset"`.
2. §8.1 structure test: before #246, `opal_config(preset = "legacy")` has
   no biology versions and logistic default forms, so the test compares
   calendar, partitions, partition_groups, timing, recruitment, spawning,
   outputs and the versions/version_map rows opal_config writes (forms
   aside). #246 extends it.
3. Bounds: `opal_obj(bounds)` is per active parameter, so the adapter
   passes NULL when every active bound equals get_bounds()'s, else a
   data.frame(lower, upper) in active order.
4. `n_season > 1` and `sel_fa_external`: not imported (error); no bundled
   model uses them.
5. Record `catch` entry for MFCL's -1 code; values hash covers versions
   and version_map too.
6. A field the adapter writes that the source lacked is dropped when at the
   engine's default (n_index 1, min_age 1, default len_* grid,
   removal_switch_f 0, cpue_data$index all 1, empty priors).

## Verification

* `tests/testthat/test-opal-legacy.R` (new, 18 tests): identity for B, O,
  W, Y (`identical()` data, parameters, map; bounds NULL, random empty,
  phases NULL; adapter silent); recompute path (record dropped) against
  the source: every data field `all.equal` (1e-12) except the spec 8.5
  exceptions, which are checked loosely (B lf_obs_* at 1e-5; integer
  `lf_obs_ints`/`lf_n_int`/`lf_n_int_fi` off by at most 1), catch with -1
  as 0, cpue_data columns, priors by name; parameter lists identical and
  maps' codes identical; golden objective/gradient; edit -> recompute
  message (parameters and compositions separately); bounds, random,
  cumulative and explicit phases round trips (with and without record);
  -1 code; preset origins and forms; opal_config(preset = "legacy")
  structure; U1 (one series with 4 quarterly q versions gives the same
  cpue_data, q, tau, lambdas, par and objective as 4 separate series of
  one fleet; creep -> stage_versions); A1 mirror; init_from(); message and
  error ids.
* Recompute exceptions observed (spec 8.5 table holds): io_yft
  `lf_n_int`/`lf_n_int_fi` differ by 1 in many samples (effective n at
  x.5), not "a few"; read only by the Dirichlet-multinomial likelihood.
* Without the record, the parameter list is in the adapter's canonical
  order (not the source's), so prior `index` values and bounds order differ
  from B/W/Y sources; the tests compare by name. Spec 8.5's "parameter
  lists have no recompute exception" holds per element.
* `R CMD check --no-manual --ignore-vignettes` with NOT_CRAN=true on
  83b386f's content (tarball built before the last test addition, the
  init_from(opal_obj) case, which was then run on its own and passes):
  Status 2 NOTEs, both as on dev (.renvignore; head/tail globals in
  composition-schemes.R); tests FAIL 0 | WARN 32 | SKIP 6 | PASS 9890.
* Golden test file with NOT_CRAN=true: all pass, including the new test.
* Branch head 83b386f (one commit on upstream dev 3efc6f8).
* Rd pages render (`tools::Rd2HTML`) and examples run; `check_pkgdown()`
  not run (the `quarto` R package is missing here, as for earlier workers);
  the two new topics are listed in `_pkgdown.yml` (checked by script).

## Open questions

* io_yft `lf_n_int` recompute differences are frequent (x.5 effective
  sizes); the spec 8.5 table says "a few". Text could say "where the
  effective n is a half-integer".
* Should `opal_from_legacy()` keep `opal_config()`'s informational messages
  (e.g. `config_fleet_no_data`)? Muffled now: they describe the import, not
  user choices. Warnings pass through.
* `init_from(opal_obj)` re-tapes the model to get the full parameter list;
  #248 may prefer a stored `parList` if the fit object keeps one.

## Review fixes (review.md on claude/opal-milestone-1-242-review @ d8ba499)

Fork head 7a1e288: one commit on 83b386f.

* B1: `lambdas` left the `values` entry; new record entry `weights`
  (source `lambdas`, hash of `likelihood`, `prior_mapped_only`, the
  catchability `version_map` rows, fleet and index names). Edited weights
  recompute (message "Weights changed ..."). Test: opakapaka with
  `lambdas = list(rec = 0.5, lf = 1)`: identity; edited recruitment/index
  lambdas reach `lambdas$rec`/`$cpue`; edited composition lambda reaches
  `lambdas$lf` ("Compositions and weights changed"). Failed on 83b386f.
* S1: `init_from(opal_obj)` reads `x$fit$parameters` (no re-tape, no
  `fit$par` fallback); "no fit" error otherwise. The test with a set
  `fit$parameters` failed on 83b386f; the old fake `fit$opt` test was removed.
* S2: four tests (removal_switch_f 1 for a fleet with all compositions
  unused; prior_lambda 0.5 -> prior `lambda`; index month 2 kept inside a
  quarter, in the table and in the recomputed cpue_data; an edited catch
  table gives 0 at wcpo_bet [265, 1, 12]). Reviewer's surviving mutants
  rerun against test-opal-legacy.R: removal KILLED, prior_lambda KILLED,
  index_month KILLED, catch_hash KILLED.
* N1/N2: every user-facing error is `.opal_abort()`: `legacy_argument`
  (argument errors, including the calendar's wrong type and init_from's),
  `legacy_not_imported` (n_season > 1, sel_fa_external, a prior the table
  cannot hold); `legacy_calendar` keeps the step count and table-mismatch
  texts; spec §9.6 lists them all. N3: §8.4 `values` row aligned. N4: §8.5
  uses the measured wording (15 of 1114 io_yft samples). N5 normal
  assignment. N6 catch pieces accumulate (defensive; no test, unreachable
  while timing is at 0). N7 message: "{What} changed since import: their
  engine inputs are recomputed from the tables." (spec text updated).
* D1: ?init_from says the list form is 0.2.0's and a table-keyed form
  follows with stage 1b. D2: §8.4 sentence on rlang hash stability. D4:
  ?opal_from_legacy says the import is silent apart from
  `legacy_month_outside_step` and warnings.
* Verification on 7a1e288: test-opal-legacy.R all pass; R CMD check
  (NOT_CRAN, --no-manual --ignore-vignettes): 2 NOTEs as on dev; tests
  FAIL 0 | WARN 32 | SKIP 6 | PASS 9913.

## Rebase onto dev 6e7878b (#244 verbs, #274) and the verb interaction

Fork branch `tmp-242-rebase` (for review; `242-legacy-preset` unchanged at
7a1e288): the two commits rebased (e02a4df, 4221011) plus one commit
(dd71442).

* Conflicts: NAMESPACE (both exports; regenerated with roxygen),
  `_pkgdown.yml` (both: `opal_from_legacy`, `init_from` after
  `summary.opal_config` in "Configuration"; the verbs' section kept).
  CONFIG-SPEC merged without conflict.
* Verbs keep `cfg$legacy` (they edit tables and return the object). Hash
  coverage: form/vary/priors/parameter_values/initial_state ->
  `values`; weights -> `derived` + `weights`; catch timing -> `catch`;
  settings -> every record entry depending on them; the rest are read from
  the tables. Rows the engine cannot run are rejected (stage ids). Spec
  §8.4 paragraph added.
* Found by the tests: `form()` resets a fleet's selectivity rows with prior
  "none" while other fleets keep 0.2.0's normal prior, which the adapter
  rejected (one prior type per 0.2.0 parameter). Fix: elements without a
  prior take the type with lambda 0 (0.2.0's per-element prior lambda),
  placeholder parameters from the first prior element. Test checks the
  par_sel prior equals the sum over the other fleets. Spec §8.3 priors row.
* Test added (one test_that, 38 expectations): form() (new form, default
  slots and map, rest unchanged, finite objective; "fixed" rejected),
  priors() (par1/par2/lambda on the engine scale), parameter_values()
  (q init, rdev fixed -> map NA, B0 upper -> bounds), weights()
  (dirichlet + var_adjust -> lf_switch 2, lf_var_adjust; index lambda ->
  lambdas$cpue), vary(by_mirror()) (copied slots, shared levels, same
  sel_type), timing() fraction 0.5 / by_blocks() / by_devs() rejected,
  setting(first_catch_step) -> first_yr_catch; each checks the record is
  carried unchanged.
* Verification on dd71442: test-opal-legacy.R passes; R CMD check
  (NOT_CRAN, --no-manual --ignore-vignettes): 2 NOTEs as on dev; tests
  FAIL 0 | WARN 32 | SKIP 6 | PASS 10173.

## Second review fixes (review-rebase.md on claude/opal-milestone-1-242-review2 @ fd30ac2)

Fork branch `tmp-242-review3-fixes` @ ae6861b: one commit on dd71442
(`242-legacy-preset` and `tmp-242-rebase` not pushed). Every new test was
run against dd71442's `R/opal-legacy.R`/`R/opal-verbs.R` and failed (6
tests: B1, B2, S1, S2, N3, D1), and passes now.

* B1: `.opal_legacy_apply_shape()` restores list elements by name only;
  when the element set changed it shapes each surviving element by name
  and keeps the current names/attributes; unnamed lists only by position
  when the lengths agree. Tests: the reviewer's sequence (priors and
  lambdas swap fields: all other fields identical to the source, finite
  objective) and the prior swap (each prior's index names its parameter).
* B2: after the record's `first_yr` is restored, `first_yr_catch` =
  `first_catch_step + first_yr - 1`. Test: opakapaka with first_yr 1949,
  first_yr_catch 1953, B0 edited by 1e-12: first_yr_catch 1953 and the
  objective identical to the source data's at the same parameters.
* S1: the adapter reads a parameter table in which fleets without a
  `length_comp_theta`/`weight_comp_theta` row (when compositions of that
  type exist) get 1 (0 on the log scale), fixed. Test: after
  `weights(distribution = "multinomial")` the model runs; log_lf_tau is
  fixed for all fleets. The objective is the source's less the prior terms
  of the removed elements: 0.2.0 counts priors on fixed parameters, and
  removing the rows removes their priors (lambda-0 placeholder). Checked to
  1e-12 against the explicit dnorm terms. Not identical to the source, as
  the review suggested: the difference is the removed priors.
* S2: `cpue_data` year/month/metric restored only under a hash of the
  index rows, fleets, index timing and catchability version_map (new
  `columns$cpue_hash`), else from the tables. Test: baseline after
  `vary(catchability, by_seasons())`: year from ts, (ts, month) pairs as the
  source.
* Sweep of positional restores: map levels (only when setequal), map order
  (setequal), the catch cells (hash), first_yr (one scalar, now consistent
  with first_yr_catch). No other.
* N1: spec §8.3 priors row sentence (opal_mcmc() tempering warning).
  N2: §8.4 sentence (form/length_time/biology_timing equivalent at
  fraction 0). N3: some random flags -> `stage_random_effects` (test).
  N4: ?init_from: call it before adding versions. D1: `verb_phase_table`
  message in `parameter_values()` (R/opal-verbs.R, #244's file, 8 lines;
  spec §9.3 row; test).
* Verification on ae6861b: R CMD check (NOT_CRAN, --no-manual
  --ignore-vignettes): 2 NOTEs as on dev; tests FAIL 0 | WARN 32 | SKIP 6 |
  PASS 10205.

## Copilot review of PR 287 (ae6861b)

Fork branch `tmp-242-copilot-fixes` @ e945cdf: one commit on ae6861b
(`242-legacy-preset` not pushed). Each item reproduced first; every new
test fails against ae6861b's `R/opal-legacy.R` (checked by swapping the
file) and passes now, except where noted.

| Comment | Verdict | Fix and test |
|---|---|---|
| 4921743751 (index order, creep) | Reproduced: cpue_data with index 2 first and rows in reverse time gave renumbered indices (q of index 1 applied to index 2) and reordered rows. | The record keeps the source's index names in numbering order (`columns$index_order`; the adapter uses it while the current names are among them) and the source row keys (index, ts) under the cpue hash; rows are put back in source order while the hash matches. Test: unsorted opakapaka cpue_data with nonzero creep: identity, identical objective, and after a parameter edit cpue_data, q and creep unchanged. |
| 4921743802 (import bounds with random effects) | Reproduced: bounds from an obj with random = "rdev_y" (fixed effects only, as opal_obj() takes them) were rejected (length mismatch). | Active positions exclude random parameters; their rows keep 0.2.0's default bounds. The earlier round-trip test was itself wrong (bounds over rdev too) and now uses the random-effects obj. Test: import with those bounds; identity; recompute gives one bound per obj$par element. |
| 4921743845 (recycled scalar index values) | Reproduced: scalar log_cpue_q over two indices became two independent rows; after an edit, two estimated q and the prior counted twice. | Import: one share label for a recycled estimated scalar. Adapter: written back as one value (no map, as the source) while the rows are the same element and the record says the source had one value. Test: scalar log_cpue_q: one share; identity; after a B0 edit log_cpue_q is scalar, no map, objective identical to the source data at the same parameters. |
| 4921743888 (spawning output) | Reproduced: spawning(output = "mature_biomass") passed. | stage_spawning for output other than spawning_potential or share other than 1 (spec 9.5 row). Test. |
| 4921743931 (adapter bounds include random) | Reproduced with rdev random plus a changed B0 bound: bounds had obj$par + 75 values. | Bounds accumulate only for non-random parameters. Covered by the bounds tests (recompute length = obj$par). |
| 4921743977 (phase NA for estimated rows without a share) | Reproduced: parameter_values(B0, phase = 2) gave phases$log_B0 NA. | Fixed elements identified by `estimate`. Test: phases$log_B0 2. |
| 4921744016 (biology reads every version) | Reproduced: an unused natural_mortality version doubled data$M's length. | The version version_map selects. Test: unused M version, data$M as the source. |
| 4921744057 (no index observations, if (NA)) | Not reproduced as stated: with no index rows the weights helper returns 1, no `if (NA)`. Two real problems on that path: cpue_switch 1 when an index likelihood row remained, and catchability rows of a removed series failing as missing slots. | cpue_switch needs index rows; per-index parameters not written without a 0.2.0 index. Test (both variants: rows left in place, rows removed): runs, cpue_switch 0, finite objective; fails on ae6861b (missing catchability). |
| 4921744094 (scalar use = FALSE) | Reproduced: weights(recruitment, use = FALSE) left rec at 1 (also init_rec, prior, penalty). | Scalar terms with use = FALSE get lambda 0 (spec 8.3 lambdas row). Test for all four. |
| 4921744135 (n_cap NA ignored) | Reproduced: one fleet capped at 100, the other NA: the cap applied to both. | NA counts as a value: mixed -> setup_likelihood. Test, and equal caps still apply. |
| 4921744183 (init_from scalar) | Reproduced: a scalar log_cpue_q went to index_1 only. | Expanded with the import's rule. Test: both catchability rows exp(-1). |

Sweep of the same classes: version filtering (selectivity, q, stock-recruit
and priors already go through version slots; biology fixed above); use =
FALSE (index rows via cpue_switch/lambda 0, compositions via
removal_switch_f, scalar terms fixed above); random effects in bounds and
phases (bounds fixed; cumulative phases for random parameters are allowed by
opal_obj(), unchanged); recycled scalars (import, adapter, init_from fixed;
priors follow the written parameter length). No other instance found.
Spec: §8.3 (bounds over fixed effects; recycled per-index values; selected
biology version; index numbering and row order; lambdas 0 for unused scalar
terms; n_cap NA; cpue_switch), §9.5 stage_spawning row.

Verification on e945cdf: R CMD check (NOT_CRAN, --no-manual
--ignore-vignettes): 2 NOTEs as on dev; tests FAIL 0 | WARN 32 | SKIP 6 |
PASS 10236.

## Review of the Copilot fixes (review-copilot-fix.md on claude/opal-milestone-1-242-review4 @ 13574c2)

Fork `tmp-242-copilot-fixes` @ f3335dd: one commit on e945cdf (two on
ae6861b). Four new tests, each failing against e945cdf's
`R/opal-legacy.R` and passing now.

* S1: explicit phases sized from the written parameter (a collapsed
  recycled value has one entry). Test: scalar log_cpue_q with explicit
  phases, B0 edited: one entry, `.opal_obj_phases()` accepts it.
* S2: `.opal_legacy_hash_cpue()` hashes only the placing columns (index,
  fleet, year, month, season) with fleets, index timing and catchability
  version_map; row order and the engine-unused columns are restored while
  they match, edited values stay on their rows (also review-3 N2). Test:
  unsorted source with creep, one index value edited: cpue_data equals the
  source with the same edit, objective identical.
* N1: rows sharing one label collapse to the first row's value. Test: one
  of two recycled q rows edited: scalar log_cpue_q at the first row's value,
  one prior element.
* N2: `setup_legacy_random_bounds` message (spec 9.6 row). Test: none for
  default bounds, the message after `lower = -3` on random rec devs.
* N3: ?opal_from_legacy and the bounds length error say random effects are
  excluded; pr-draft lists the user-visible e945cdf changes.
* Nit in B.2: `.opal_legacy_recorded_length()` checks the shape before
  using it.
* Verification on f3335dd: R CMD check 2 NOTEs as on dev; tests FAIL 0 | WARN 32 | SKIP 6 | PASS 10246.
* 242-legacy-preset fast-forwarded to f3335dd (PR 287 head). Copilot reply script: copilot-replies-287.sh (11 replies).
