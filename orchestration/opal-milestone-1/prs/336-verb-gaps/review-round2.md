# #336 verb gaps: external-review round 2 (PR 341)

Reviewer session, 2026-12-18, standing in for the second external (Gemini)
round. Fork branch `336-verb-gaps` at a8692ca against `upstream/dev`. R 4.6.2
(`/opt/renv46`), branch installed to a temporary library, every claim below
reproduced with `Rscript --no-init-file` on the `gap_config()` fixture of
`tests/testthat/test-verb-gaps.R` (plus `gn = TRUE`) or the four bundled
legacy sources. The earlier review files were read only after the findings
were written; each finding is marked **new** or **repeat**.

Counts: **0 blocking, 3 should-fix, 7 nits, 3 design questions.**

## Blocking

None.

## Should-fix

### S1. A new composition row can take the distribution of a `use = FALSE` row (new)

`R/opal-verbs.R:826-830` (`others <- lk$distribution[...]`, `dist_t <- others[1]`).
The new row copies the distribution of the component's first row, whether
or not that row is fitted. Setup compares distributions across `use = TRUE`
rows only, so a disabled row can hold a different distribution.

Failing input (verified):

```r
cfg <- gap_config()
c1 <- weights(cfg, "length_composition", "ll", use = FALSE, distribution = "multinomial")
c1 <- weights(c1, "length_composition", var_adjust = c(survey = 0.5))
# survey row: multinomial (from ll); ps: dirichlet_multinomial
opal_setup(c1)
# setup_likelihood: "Likelihood for length_composition of 'ps' and 'survey':
#   distribution take one value per composition component ..."
```

Fix: take the distribution from the fitted rows first
(`others[use %in% TRUE]`), then any row, then the preset default. Add the
case to the S1 test.

### S2. A new composition row does not inherit `add_to_comp`, `n_cap` or `tails` (new)

Same place. On this engine `n_cap`, `add_to_comp` and `tails` must also be
equal across the fitted rows of a component, but only the distribution is
copied. A new row gets the preset defaults, so a component that was set as a
whole no longer sets up.

Failing input (verified):

```r
cfg <- gap_config()
c1 <- weights(cfg, "length_composition", add_to_comp = 0.001, n_cap = 50)
c1 <- weights(c1, "length_composition", var_adjust = c(survey = 0.5))
# survey row: add_to_comp 1e-08, n_cap NA
opal_setup(c1)
# setup_likelihood: "... 'll', 'ps' and 'survey': n_cap and add_to_comp take one
#   value per composition component on this engine ..."
```

The explicit per-target call (`weights(c1, "length_composition", "survey",
var_adjust = 0.5)`) gives the same row, so this is the S1 rule from round 1
applied to the distribution only. Fix: a new composition row takes all four
component-wide columns (`distribution`, `n_cap`, `add_to_comp`, `tails`) from
the component's fitted rows, unless they are given in the call. Document this
in the roxygen and CONFIG-SPEC sentence ("takes the distribution (and
dispersion row) of the component's other rows").

### S3. A named subset combined with `use` (or another scalar) changes every row (repeat: review.md listed it as behaviour checked, not as a finding)

`R/opal-verbs.R:817-850`. With `target = NULL` and a named vector, the loop
runs over every target of the component, and scalar arguments (`use`,
`add_to_comp`, `tails`, ...) are written to all of them. CONFIG-SPEC
(`weights()` row) says "a subset: other targets are unchanged", and the
roxygen says a named vector "sets those targets only and leaves the others as
they are".

Failing input (verified):

```r
cfg <- gap_config(gn = TRUE)
c2 <- weights(cfg, "length_composition", var_adjust = c(ps = 0.5), use = FALSE)
# use is FALSE for ll, ps and gn: every length composition is dropped
identical(c2, weights(cfg, "length_composition", "ps", var_adjust = 0.5, use = FALSE))
# FALSE
```

A user who reads the call as "down-weight and drop ps" silently removes all
length compositions from the fit (and, through setup, all their dispersion
parameters). Fix, one of:
* with `target = NULL` and any named vector, apply the scalar arguments to
  the named targets only (the reading the docs suggest); or
* stop with `verb_value` asking for `target` when a named vector is combined
  with other arguments; or at least
* state in the roxygen and CONFIG-SPEC that scalar arguments still apply to
  every row of the component.

I rate it should-fix because the documentation promises the opposite and the
effect (all data off) is large and silent.

## Nits

### N1. Bounds and finite-start checks still use the table's `estimate` (repeat of fix check 2's nit)

`R/opal-setup.R:939, 944`. Verified: `ps` set to `use = FALSE`, its
`length_comp_theta` init set to 81031.8 (upper 8103.1): setup stops with
"outside its bounds", although setup does not estimate the row. Use
`.opal_setup_effective_estimate()` there too.

### N2. The `setup_dispersion_unused` text is wrong under `prior_mapped_only = TRUE` (new)

`R/opal-setup.R:1255-1265` and CONFIG-SPEC §9. The message says the prior
"still adds a constant to the objective". With
`setting(cfg, "prior_mapped_only", TRUE)` the prior of the mapped-off row is
removed. Verified with `gn = TRUE`, `ps` `use = FALSE`: moving the `ps` theta
init from 1 to 5 changes the objective from 55.464 to 55.788 by default, and
leaves it at 30.988 with `prior_mapped_only = TRUE`. Fix: drop the clause
when `prior_mapped_only` is TRUE, or say "unless prior_mapped_only is set".

### N3. `summary(cfg)` still counts the mapped-off dispersion (new)

`R/opal-config-summary.R:112-113` count `p$estimate`. Verified: with `ps`
`use = FALSE`, `print(opal_setup(cfg))` reports 12 estimated parameters and
`summary(cfg)$n_estimated` is 13. Use the helper, or say in `summary()` that it
counts the table's flag.

### N4. The `initial_f` docs still say "no catch rows" (partial repeat: fix check 2 flagged the NEWS draft only)

The roxygen of `initial_state()` (`R/opal-verbs.R:1163-1165`), the adapter
comment (`R/opal-legacy.R:1106-1108`) and the first sentence of the CONFIG-SPEC
`initial_state()` row say a fleet with no catch *rows* needs no row and a
fleet with catch rows is reported. The rule (`.opal_setup_fished_fleets()`)
is positive catch inside the calendar: in the S5 test, `ps` with three
zero-catch rows sets up without an `initial_f` row. The CONFIG-SPEC row
states both rules. Fix: "a fleet with no positive catch in the model years".

### N5. `init_from()` rejects an empty element that the configuration also lacks (new)

`R/opal-legacy.R:1172-1174`. `expected == 0` is reported whatever `n` is.
Verified: `init_from(gap_config(), list(log_k_mult = numeric(0)))` stops with
"`log_k_mult` has 0 but the configuration has no multiplier ages". The
wording also lacks "values" ("has 0"). The four bundled legacy lists and the
adapter's own lists (with and without indices) round-trip cleanly, so this
only bites a hand-built or older list that carries empty elements. Fix: skip
when `n == 0 && expected == 0`. Use `dims()` plus a noun in the message.

### N6. `init_from()`: non-numeric elements give an unclassed error; NA values are written silently (new; probably on `dev` already)

Verified: `log_lf_tau = list(0, 0, 0)` or `c("a", "b", "c")` stops with base
R's "non-numeric argument to mathematical function". `log_lf_tau = c(NA, 0, 0)`
writes `init = NA` for `ll` and leaves its `origin` as `"default"`: the `!=`
comparison is NA, so the row is not marked `"user"`. Setup reports the NA
later. Fix: a `legacy_argument` check (numeric, no NA) beside the shape check.

### N7. CONFIG-SPEC `weights()` row contradicts itself on new rows (new)

It says first "a target with no row gets one with the defaults", then "a new
composition row takes the distribution (and dispersion row) of the
component's other rows". Merge the two sentences into one, with S2's rule.

Also (repeat of review.md item 6, another test): the verb-gaps run still
prints the `setup_bins_grid_short` and `setup_defaults` texts once (after
about 32 expectations), so one `expect_message()` or `opal_setup()` call
lets other messages through.

## Design questions

* **DQ1. `n_cap` per target cannot run on this engine.** The roxygen example
  and the headline test give `n_cap = c(ll = 100, ps = 200)`, but setup then
  stops: "n_cap take one value per composition component on this engine"
  (verified). Only equal values, or values for `use = FALSE` fleets, set up.
  This is consistent with "verbs write tables, setup checks the engine"
  (§2 principle 1). Still, an `n_cap` example with equal values, or a sentence
  at `@param n_cap`, would stop users from writing per-fleet caps that only
  stage 1b runs.
* **DQ2. Partitions and new rows.** Distribution inheritance (and S2's
  columns) looks only at rows of the same `group`. Once partitions exist, a
  first row in a new group takes the preset default, while the component's
  `"all"` rows use another distribution. On this engine the distribution is
  one per component across groups. Decide whether inheritance should look
  across groups of the component.
* **DQ3. Several composition components per fleet (stage 1b).** The unused
  rule keys dispersion rows by (target, group) per hard-coded type
  (`length`, `weight`). When a fleet has two length-composition components
  (e.g. retained and discarded), the key needs the component id. This is the
  same as round 1's DQ3 registry point, which is already routed to 1b.

## Checked and found clean

* `.opal_setup_effective_estimate()` callers: phase checks, free phases,
  random-hyperparameter schedule, defaults message, `print.opal_setup()` and
  the adapter's map and phases. The stage check in `opal-setup-stage.R:232`
  still reads the raw flag, but it selects random rows, and dispersion rows
  are never random.
* Share labels: two fleets sharing a theta label, both `use = FALSE`, give map
  `NA NA 1 NA` and one plural message. With one of the two disabled, the label
  stays estimated (`1 1 2 NA`).
* `initial_f = 0` (one fleet or all): setup passes, `log_init_F_f` is `-Inf`,
  `fn` and `gr` are finite, and `fn` equals the value at 1e-8 (45.1007).
  Estimating a 0 start is stopped by the bounds check. The index fleet's slot
  is filled and fixed. A quarterly calendar uses the same year units as the
  catch rows.
* `init_from()`: the four bundled legacy lists (opal_baseline, opakapaka,
  wcpo_bet, io_yft) round-trip with `identical()` parameters. The adapter's
  own list round-trips with and without indices. A transposed (6 x 3) or
  1 x 1 `par_sel` stops; a length-18 vector and a 3 x 1 `log_lf_tau` matrix
  are accepted. An `rdev_y` column matrix is accepted.
* `vary()` with several targets: `of` among the targets, an NA target and a
  circular chain all stop with classed errors before anything is written.
* `weights()`: S1-S3 of round 1 behave as fixed for their cases (no rows yet,
  empty vectors, duplicated targets).
* Tests: verb-gaps and catalogue run in about 8 s after load. The one
  failure in my run is my harness: `test_dir(load_package = "none")` cannot
  see the internal `.opal_setup_unused_dispersion()`. Fix check 3 ran the
  file under `load_all` (98 pass).
