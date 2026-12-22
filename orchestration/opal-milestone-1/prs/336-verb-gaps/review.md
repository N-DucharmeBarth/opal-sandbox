# #336 verb gaps and setup defects: pre-PR review

Reviewer session, 2026-12-17. Fork branch `336-verb-gaps` at 0df7835 (one
commit), base upstream `dev` 2aecdde. I read the brief, issue draft 28,
usability-review §3 (C1, C5, D1-D4a), the worker's notes, pr-draft and
`dev-failure-output.txt`, and DESIGN §2, 6, 7. Line numbers refer to 0df7835.

**Counts: 0 blocking, 4 should-fix, 6 nits, 3 design questions.**

The orchestrator's two decisions are implemented as decided. Item 5 is done in
setup: the table is left alone, one helper (`.opal_setup_unused_dispersion()`)
drives both the map and the message, and `use = TRUE` restores the estimate with
no stored state. Item 6 fills a fixed row only for fleets with no catch rows.
All six items do what the issue asks on the cases it names. The findings below
are edge cases, message text and one test placement.

## What I ran

| Check | Result |
| --- | --- |
| R CMD check, **with tests** (`--no-manual --ignore-vignettes`, `NOT_CRAN=true`, `OPAL_SOURCE_ROOT` set) | Status: 2 NOTEs (hidden `.renvignore`; unimported `head`/`tail`, both pre-existing), examples OK. Full suite: `[ FAIL 0 \| WARN 36 \| SKIP 9 \| PASS 12422 ]`, 992 s elapsed. The skips are the usual env-gated ones, and none is in `test-verb-gaps.R`. |
| `test-verb-gaps.R` alone, `NOT_CRAN=true` | 38 pass, **4.0 s** after package load (about 11 s with `load_all`, as the worker says). Within budget. |
| Same file against `dev` 2aecdde | 7 failures + 5 errors, 8 pass. That is 12 failing expectations or tests, not 13; testthat counts errors per test, so the totals differ from the worker's count but tell the same story. All 7 `test_that()` blocks fail on dev. |
| Item 3, real case (below) | 20-fishery list against 17 fleets: `legacy_shape` error. Sliced est17: placed, and `opal_setup()` passes. |

### Mutation checks (each fix reverted alone, `NOT_CRAN=true`)

| Mutation | Caught by |
| --- | --- |
| m1 `weights()`: named vectors ignored | 2 failures, weights test |
| m2 `vary()`: only first target mirrored | 3 failures, vary test |
| m3 `init_from()` size check off | 3 failures, init_from test |
| m4 adapter compares all rows (`fitted <- r`) | 1 error, use = FALSE test |
| m5a adapter does not map the theta off (message kept) | 1 failure, dispersion test |
| m5b message removed (map kept) | 1 failure, dispersion test |
| m6 no initial-F fill | 1 error, initial-F test |
| m6b fill **every** missing fleet, including those with catch | 1 failure, initial-F test, **only with `NOT_CRAN=true`** (see S4) |

All fixes are covered. The one gap is m6b in the default (CRAN) tier.

### Item 3 on the real case

I rebuilt the developer article's configuration (fork `248-io-yft-vignette`,
`dev/vignettes/io-yft-matches-0.2.0.qmd`, chunks c2-data to c2-initial: 17
fleets, double normal for 16, quarterly catchability by `by_seasons()`, K
multiplier rows, `initial_state(deviations = TRUE)`) on this branch and on dev,
and called `init_from()` with `cache$c2$parameters` (from that branch's
`inst/extdata/io_yft_new_interface_cache.rds`).

* Branch, 20-row list: stops with `opal_legacy_shape`. The message names
  `log_lf_tau` (20 against 17), the first mismatched element in list order (see S1).
* Branch, est17 (par_sel, log_lf_tau and log_init_F_f sliced to 17, as in
  the article): placed, and `opal_setup()` succeeds. `fishing_ps_4`'s six
  selectivity rows equal row 4 of `est$par_sel` exactly. This is the review's
  example slot, and on this branch it is correct.
* Dev, 20-row list: no error (the defect). Dev, est17: the same as branch.
* Note: without `vary(catchability, by_seasons())` the configuration has 1
  index series and the 4 `log_cpue_q` values stop the call. That is correct:
  the check also covers index-series shape.

## Blocking

None.

## Should-fix

### S1. `init_from()` reports only the first mismatched element
`R/opal-legacy.R:1702-1720`. The check aborts inside the loop over names. In
the real 20-against-17 case, three elements are wrong: `log_lf_tau`,
`log_init_F_f` and `par_sel`. The user fixes `log_lf_tau`, reruns, gets
`log_init_F_f`, reruns, and then gets `par_sel`. That is three round trips for one cause.
* Fix: collect the mismatches before the loop, one per element with both sizes,
  and stop once, listing them all, e.g. "`log_lf_tau` has 20 values but the
  configuration needs 17; `log_init_F_f` 20 against 17; `par_sel` 20 rows
  (fleets) x 6 against 17 rows". Update the `legacy_shape` row in CONFIG-SPEC
  to match. The test can keep its regexps, plus one case with two wrong
  elements.

### S2. `setup_dispersion_unused` text lacks its verb, and differs from CONFIG-SPEC
`R/opal-setup.R:1222`. The format is `"Dispersion %s %s not estimated: ..."`,
so the message reads "Dispersion parameters length_comp_theta of 'ps' and
length_comp_theta of 'survey' not estimated". CONFIG-SPEC's row has
`{is|are} not estimated`. Also, "the fleet's compositions" is singular when
several fleets are listed, and "It is held" is singular after a plural list.
* Fix: add `if (length(rows) == 1L) "is" else "are"`, and choose the
  fleet(s)/it/they wording by count, as `setup_version_no_data` does just above.
  Optionally shorten each item to `'ps' (length_comp_theta)`.

### S3. All rows `use = FALSE` with unequal values: setup accepts, the adapter rejects
`R/opal-legacy.R:1604`: `fitted <- if (any(r$use)) r[r$use, ] else r`. Setup's
own check (`R/opal-setup.R:1185`) looks only at `use %in% TRUE` rows and skips
when fewer than 2 are left. When every fleet of a component is disabled with
different `tails` or `add_to_comp`, setup's check passes, and then the adapter
stops with `setup_likelihood`, naming all four fleets (my case U3: two
fisheries `tails = "truncate"`, two `"accumulate"`, all `use = FALSE`). The
component is not read, so the error is spurious, and the NEWS line ("compares
... only across fleets with use = TRUE") is not true in this case.
* Fix: with no fitted row, take the first row's values (they are unused).
  Add a test case.

### S4. The "fleet with catch and no row is still reported" check runs only when NOT_CRAN
`tests/testthat/test-verb-gaps.R:142-151`. The `partial` check comes after
`skip_on_cran()`, but it needs only `opal_setup()`, not a build. Without
`NOT_CRAN`, mutation m6b (fill every missing fleet, so a fished fleet silently
gets F = 1e-8) passes the file. This is half of the orchestrator's item 6
decision.
* Fix: move the `partial` lines, and the three `expect_*` on
  `s$inputs$...`, above `skip_on_cran()`. Keep only the build and `fn`/`gr`
  after it.

## Nits

1. **`setup_defaults` still counts the rows that setup maps off.**
   `.opal_setup_message_defaults()` (`R/opal-setup.R:~1604`) counts
   `estimate %in% TRUE` rows. With `ps` and `survey` disabled it says
   "composition_dispersion 4" while 2 are estimated. Exclude
   `.opal_setup_unused_dispersion(cfg)` rows. This is one line.
2. **`weights()` with `target = NULL` and an unnamed vector uses table row order.**
   `var_adjust = c(1, 2, 3, 4)` goes to the likelihood rows in the order they
   sit in the table. That is not documented: the roxygen and CONFIG-SPEC say
   "in `target` order". Either document it ("with `target = NULL`, in the
   order of the component's rows, listed by the error message"), or see D1.
3. **Order dependence when a named vector adds a target.** With `target =
   NULL`, `lambda = c(survey = 2), var_adjust = c(1, 2, 3)` stops (3 values,
   4 targets), but `lambda = c(1, 2, 3), var_adjust = c(survey = 2)` works.
   The named vector extends `targets` part way through the loop at
   `R/opal-verbs.R:765`. Resolve all the names first, then check the
   unnamed lengths against the original targets. This is rare; a sentence in
   the docs would also do.
4. **Message for a scalar component.** `weights(cfg, "recruitment", lambda =
   c(1, 2))` says "there is 1 target ('NA')". Say "one number for
   recruitment", as the named case already does.
5. **`legacy_shape` wording.** "needs 17 values (17 values)" repeats itself.
   Print the parenthesis only for `par_sel` ("17 rows (fleets) x 6 (102
   values)"). "another set of fleets, ages or years" could name the one that
   applies (fleets for `log_lf_tau`, `log_wf_tau` and `log_init_F_f`, years
   for `rdev_y`, ages for `init_rdev_a`, K-multiplier ages for `log_k_mult`).
   The `n_cap ... take` grammar in the adapter message is pre-existing.
6. **"without catch" means "without catch rows".** A fleet whose catch rows
   are all 0 is still required to have an `initial_f` row (checked: it
   errors). That is defensible, but NEWS, CONFIG-SPEC and the code comment
   should say "no catch rows". The dispersion test also prints the
   `setup_defaults` and grid messages: `expect_message()` lets the other
   messages through. Wrap them in `suppressMessages()` with a classed handler.

## Checked and fine

* **weights().** Named vectors (all, subset, NA as no cap, integer mixed
  with NA) and unnamed vectors in `target` order are `identical()` to the
  per-target loop, including a `target` order that differs from the table
  order. Unknown names give `verb_unknown_target`. A name outside the given
  `target` gives `verb_unknown_target` naming `target`. Wrong length,
  duplicate names, a partial name (`p`) and a list all stop. Scalar
  arguments given alongside a named vector (`use = FALSE`) still apply to
  every target. Duplicate `target` entries are de-duplicated first, so a
  2-vector for `c("ll", "ll")` stops rather than silently taking the first value.
* **vary().** Three targets `identical()` to the reduce over single calls;
  `NA` or `character(0)` targets, a population quantity, `by_blocks()`, `of`
  among the targets and duplicates all stop with the right class. With a
  pre-existing mirror (gn on ps), `c("ps", "gn")` and `c("gn", "ps")` give
  the same result. The error aborts the whole call, so no partial
  configuration is returned.
* **use = FALSE, mixed cases.** Fitted fleets agree and the disabled one
  differs: passes. Fitted fleets differ: the message names only the fitted
  fleets. Two disabled fleets that differ from the fitted ones: passes. A
  disabled fleet differing in `distribution` or `min_size`: passes.
* **Item 5.** The map sets `NA` for exactly the off fleets. Groups are
  handled: a fleet with one fitted and one off group keeps the estimate. A
  hand-fixed row gives no message. Under the legacy preset the rows are
  already fixed, so there is no change (invariant 4). Invariant 6 is unaffected:
  the objective is still the sum of the reported weighted terms
  (`R/model.R:390`), and only the map changes. With a
  `share` label between an off and a fitted fleet, the off fleet is mapped
  `NA` and the other keeps the level. That is reasonable.
* **Item 6.** The filled slot is `log(1e-8)`, mapped `NA`, and `fn` and `gr`
  are finite at the start (the worker's test, run with `NOT_CRAN`). With
  three fisheries and a survey, setup fills only the survey. `init_from()` round trip of a list whose `log_init_F_f` includes
  the filled slot: the slot without a row is dropped and the fishery rows
  are kept.
* **CONFIG-SPEC and NEWS** match the behaviour, except S2 (message text), S3
  (the all-disabled case), and nits 2 and 6.
* **Examples** for `weights()` and `vary()` run under R CMD check.

## Design questions (DESIGN §2, 6, 7, 8; not blocking)

* **D1. Should an unnamed vector need an explicit `target`?** Principle 3
  (helpful defaults, misuse gives a message) and the tables' keying by name
  (`move()`: "keyed by names, so reordering ... changes nothing") suggest that
  with `target = NULL` a vector of length > 1 should be named. Row order is
  not something the user chose, so it should not carry meaning. This is
  cheap to settle now and costly after case studies use it.
* **D2. A setup-time override of `estimate` (item 5) is a second place
  that decides estimation.** This is decided and conforms to invariant 10,
  because no setting is reachable only through a wrapper. For §7: when stage
  1b moves the engine to read the tables directly, the rule must move with
  setup, not stay in the adapter. Today one helper drives both the message
  and the map, which is good. Suggest a one-line §9 decision ("a parameter
  whose data are all `use = FALSE` is not estimated; setup says so"), so the
  same rule covers later data-specific parameters (index `cpue_tau`, for
  example, when an index is switched off).
* **D3. The engine's 1e-8 initial F for a fleet without catch rows** is an
  engine value that lives only in the adapter. This is fine for 1a. When
  stage 9 reworks initial states (§8), the configuration may want a
  documented rule ("fleets without catch have no initial F") rather than a
  filled slot. Note it for that stage's brief.
