# Review: opal `337-selectivity-spec` (c17a0c8, base upstream `dev` 64258db)

Scope: `dev/CONFIG-SPEC.md` only (new section 5.12a, lines 1224-1550, and
cross-references at 917, 940, 1093, 1177, 1700, 2221, 2243, 2246, 2370 and
2411). Reviewed against the issue draft (#337), `brief-spec.md`, the worker's
`notes.md` and `spec-check.R`, opal's engine and config code at c17a0c8 and
DESIGN §2, 6, 7. Line numbers are in the head version of CONFIG-SPEC.

Counts: blocking 0, should-fix 7, nit 8, design questions 4.

## Verification

* `spec-check.R` runs as committed (R 4.6.2, `pkgload::load_all()` of
  c17a0c8) and reproduces the notes: maximum round trip 1.33e-15, the curve
  checks hold, the IO yellowfin starts and the Q2/Q4 numbers match the spec's
  tables (lines 1309-1316, 1348-1351, 1431-1433, 1543-1545).
* The script's conversions are written from the spec, so I checked them
  against the engine on my own (`sel_logistic()`, `sel_double_normal()`,
  `sel_double_richards()` in `R/selectivity.R`, the age grid in
  `R/model.R:233-235` and `.opal_selectivity_start()` in
  `R/config-defaults.R:294`):
  * Logistic: `a50 = mu + p1 s`, `w95 = exp(p2) s`; the curve is 0.5 at
    `l50` and 0.95 at `l50 + l95_minus_l50`. Correct.
  * Double normal widths: `upselex = exp(c) s^2`, so the raw Gaussian is 0.5
    at `t = s sqrt(log 2 exp(c))`, and its inverse is `2 log(v / s) - log(log 2)`.
    Correct; the descending width is measured from `peak2` (the engine's `t2`).
  * Plateau: `peak2 = peak + bw + (0.99 xmax - peak - bw) expit(b)`, as
    stated. `start` and `end` are the curve's values at the first and last
    bins (`asc` equals `point1` at `x[1]` and `dsc` equals `point2` at `x[j2]`).
  * Double Richards: `l50_1 = mu + p1 s`; the ascending limb is exactly 0.5
    there for any shape (`(2^g)^(-1/g)`); `w = exp(p2) s = log(19) / slope`;
    the descending limb is 0.5 at `l50_1 + exp(p4) s`. Correct (see nit 2
    on the product curve).
  * Age with `dt < 1`: the engine evaluates the curve on `seq(min_age, by = 1)`
    in steps (`opal_setup()` of the IO yellowfin configuration at `dt` 0.25
    gives engine `min_age` 1 for table `min_age` 0.25), and the start code
    uses `min_age / dt + ages - 1`, as the spec says. With `k = dt`: a logistic
    `l50` of 3 yr and width 1.5 yr gives 0.5 at step 12 and 0.95 at step 18;
    a double normal peak at 4 yr is the argmax at 4 yr. The spec's example
    slot -0.727 is right.
  * Bounds at -7/7 (and -10 for DN `start`, `end`) convert to the stated
    natural values; round trips at the bounds are exact for location, log
    and DN-width slots (see should-fix 6 for logit slots).
  * Priors: the location prior in cm and the engine-slot prior differ by
    exactly `log s` (-4.043 on the IO grid) at every value; the DN width
    prior on `log width` and on the slot differ by exactly `log 2`. So the
    mapping is exact and the only difference is a constant, as line 1340 says.

## Priors (focus 2)

* **The rule meets the requirement.** Every slot's conversion is affine in
  the row's estimation scale (location: `(v - mu) / s`; `log` rows: `log v`
  plus a constant, times 1 or 2; `logit` rows: identity), so the density on
  the engine slot with converted parameters has no parameter-dependent term
  and no Jacobian. There is precedent for evaluating on the engine scale with
  a constant slope: `growth_t50`'s SD in years is converted by `1 / dt`.
* **The default reproduces today's objective**, provided should-fix 2 is
  settled: today `opal_config()` writes `normal(init, 2)` on all six slots of
  every version, including the logistic's unused 3-6 and the fixed DN 5-6,
  and `lambdas$prior_mapped_only` defaults to `FALSE`, so those constants are
  in the objective.
* **Type choices**: lognormal on `log` rows and normal on `none` rows match
  section 5.9 and `.opal_default_prior_rules`. The `logit` rows are new, and
  their type name and the beta prior need a decision (should-fix 3).

## Blocking

None. The transforms are right, and the spec answers all eight of the issue's
questions and covers the brief's four deliverables.

## Should-fix

1. **A double normal `peak` at or above `0.99 xmax - bw` should not be an error
   (lines 1304-1306, 1461, 2243).** Each slot converts independently, so
   `peak` has a slot whatever its value. The engine runs there (a peak of 198 cm
   on the IO grid, limit 195.5 cm: finite curve, maximum 0.99992). Only the
   meaning of `plateau_fraction` breaks, because `peak2` falls below
   `peak + bw`. The default upper bound of `peak` is 506.6 cm (line 1311),
   so an estimate can go past the limit. `init_from()` would then write a
   value that the next `opal_setup()` rejects. Fix: use a message (like
   `setup_selectivity_outside_grid`) saying that `plateau_fraction` has no
   plateau meaning there, and report `peak2` as computed. Keep errors only
   for natural values with no slot (width, offset or shape `<= 0`, a
   probability outside (0, 1)).
2. **Priors on unused and fixed slots contradict each other (line 1296-1297
   vs line 1352).** The first passage says unused slots get "no prior". The
   default-priors table says "as today" and leaves it to step (b). Today's
   rows carry `normal(init, 2)` on every slot (checked in an IO yellowfin
   `opal_config()`: logistic slots 3-6 have `prior "normal"`, `par1 0`,
   `par2 2`), and they count in the objective (`prior_mapped_only` is
   `FALSE` by default). Dropping them changes the objective by a constant,
   which breaks the acceptance test as written. Fix: decide here. My
   recommendation is to keep them: unused slots get `normal(source value, 2)`
   on transform `none`, and DN `start` and `end` get logit-normal SD 2. Then
   delete "and no prior" from line 1297.
3. **The prior types allowed by `setup_prior` (lines 1371-1372) narrow what
   section 5.9 and R11 allow.**
   * Today `none` rows take `"normal"`, `"student"` and `"beta"` (R11 (2);
     `R/opal-setup.R`, around 1088). A Student-t on a location converts by
     the same slope and should stay allowed.
   * R11 (3) reserves `logit` "with a beta or logit-normal prior". The spec
     allows only `"normal"` there. A beta density is not a density on the
     logit scale without a Jacobian, so state that beta is not available on
     `logit` rows and amend R11 (3).
   * The name: on a `logit` row, `"normal"` has `par1` as a probability and
     `par2` on the logit scale. That is the `"lognormal"` pattern (`par1` a
     natural median, `par2` on the transformed scale), not the `"normal"`
     pattern of `none` rows. A user reading `prior "normal", par1 0.018,
     par2 2` will take it as a normal in probability units. I recommend
     naming the type `"logitnormal"`, parallel to `"lognormal"`, and adding
     it as an open question if the user wants a say.
4. **Contract and migration (lines 1484-1503, 2246): the stored-fit sentence
   is wrong, and `opal_config_upgrade()` is scope creep.**
   * "A configuration inside a stored fit is upgraded on read": an
     `opal_obj` stores no `opal_config` tables. Its `configuration` field
     holds the bundled model name and the origins (`R/opal-object.R:422-428`).
     `opal_setup()` passes only the engine lists to `opal_obj()`. So stored
     v6 fits contain nothing that changes. This supports open question 1
     (no model-contract bump; I agree with it), and the sentence should
     say so instead.
   * No released opal has `opal_config()`: `upstream/main` (v0.2.3) exports
     none. So format-1 configurations exist only from `dev` builds, and
     section 5.2 (line 440) assigns migration functions to stage 4. A new
     exported verb for a dev-only format is more than the issue asked for.
     Fix: bump `config_format` to 2, and make format 1 with selectivity rows
     a `setup_config_format` error saying "rebuild the configuration with
     this version of opal (opal_config(), or init_from() a fit)". If the
     user wants a converter, keep it internal and call it from `opal_setup()`
     with a message. Either way, no `opal_config_upgrade()` in 1a. The
     bundled `io_yft_new_interface_cache.rds` is regenerated in step (b)
     anyway.
5. **One slot name, different meanings across forms (table lines 1268-1276;
   verb rules lines 1384-1388).**
   * In the double normal, `ascending_width` and `descending_width` are
     half-widths at half height of the raw Gaussian, measured from `peak`
     and `peak2`.
   * In the double Richards, they are `log(19) / slope`: the 50-to-95%
     distance of the ascending limb and the 50-to-5% distance of the
     descending limb, at shape 1.
   * The verb rule accepts `slot =` across several versions of different
     forms when the name exists in each, so `parameter_values(cfg,
     "selectivity", slot = "ascending_width", init = 20)` writes curves that
     differ by form.

   Fix, either way: give the Richards widths their own names (e.g.
   `ascending_l95_minus_l50`, `descending_l05_minus_l50`, like the logistic),
   or make a call with values `verb_value` when its matched versions have
   different forms. I prefer the rename: it also makes `summary()` read
   unambiguously.
6. **The round-trip claim for logit slots holds only on the values tested
   (lines 1441-1444).**
   * `logit(expit(p))` is exact to 1e-15 for `|p| <= 4`, but the error is
     4.7e-14 at the engine bound 7 (DN `end` sits there in several IO
     yellowfin fleets), 3.6e-8 at 20 and infinite from about 37, where
     `expit()` rounds to 1.
   * `get_priors()` (`R/priors.R:21-25`) still allows sentinel slots
     `<= -100`. On a `log` or `logit` slot those convert to exactly 0, which
     is `setup_selectivity_value`, so the adapter and `init_from()` would
     fail on such a 0.2.0 list.

   Fix: state the claim within the engine bounds, and specify the stable
   forms (`logit(v) = log(v) - log1p(-v)` and an `expit` that does not round
   near 1). Also define the adapter's rule for slots outside the
   representable range: clamp to the bound with a message, or keep the
   engine value through the legacy record and say so.
7. **Natural units for fitted values are not covered.** The spec covers
   `print()` and `summary()` of an `opal_config` (lines 1398-1404). Fit
   outputs still report `par_sel` engine slots: the estimates table and
   summary of a fit, `opal_compare()`, `opal_par_index()` and the
   multistart report. The notes list these as "unchanged (engine side)". A
   user who writes `peak 120 cm` then reads `par_sel[4] 0.22` back. Fix:
   say that fit summaries report selectivity by slot name in natural units,
   with SEs by the delta method (constant slope for locations; `exp` and
   `expit` derivatives otherwise), or defer it explicitly to a named
   follow-up issue.

## Nits

1. `notes.md` cites fork commit 17272c6, which is not on the fork; the
   branch head is c17a0c8.
2. Richards `descending_offset` (line 1275) and the derived `descending L50`
   in `summary()` (lines 1287, 1403) are 50% points of the limbs, not of the
   curve. When the limbs overlap they differ: for `ascending_l50` 62.5,
   widths 20 and 15 cm and offset 10 cm, the curve is 0.44 at
   `ascending_l50`, 0.41 at the descending L50, and its maximum is 0.49.
   Say "of the descending limb" in the table and the summary.
3. Line 1276: "as slot 2, descending limb" should say 50% to 5% (the
   descending limb falls).
4. Line 1270: "selectivity at the smallest bin before rescaling" has no
   rescaling to refer to; drop "before rescaling". Related to line 1268: the
   curve at `peak - ascending_width` is 0.5 only when `start` is near 0. I
   checked 0.500, 0.550 and 0.650 at `start` 1e-4, 0.1 and 0.3. The table
   says "raw Gaussian" correctly; `summary()` should not print it as "50%
   at".
5. Line 1383: "`slot` and `index` together: an error unless they select the
   same rows". Always erroring is simpler, and the issue does not ask for
   the exception.
6. Line 1340: the reported `lp_prior` differs from a density a user computes
   in cm by `log s` (and `log 2` for DN widths). Say this where `lp_prior` is
   documented; `growth_t50` already has the same property.
7. Line 1488: stage 1b's catchability unit also claims `config_format` 2
   (lines 1124-1126). Say that whichever lands first takes 2 and the other
   takes 3.
8. Step (b) list (notes, focus 5): the list is nearly complete. My grep of
   `par_sel` and `"selectivity"` over `R/` also finds:
   * `R/parameters.R:199` (`set_bounds("par_sel", -7, 7)` on the
     `get_parameters()` path);
   * `R/prep-lf.R:110` (docs on rescaling `par_sel` when the grid changes:
     natural units make the stored values grid-independent);
   * `R/composition-schemes.R:161` (the "par_sel is not transferable" message);
   * the prior type check in `R/opal-setup.R` (around 1070-1092: its message
     lists the types per transform, and needs `logit`);
   * the `phases` table (5.14), keyed by `index`, which can stay so;
   * the fit outputs of should-fix 7.

   Add them to the sizing.

## Design questions (non-blocking; DESIGN §2, 6, 7)

1. **Deviations on named slots (§7, varying quantities; DSEM).** Time-varying
   selectivity through versions plus a map will put deviations on these
   slots. The spec should reserve their scale. I suggest the row's
   estimation scale: cm for locations, log for widths, offsets and shapes,
   logit for fractions and probabilities. That differs from engine-slot
   deviations by the constant slope. Without the rule, a deviation SD on a
   location means `s` cm on one grid and something else on another.
2. **The fixed six slots (§7; CONFIG-SPEC around line 815, "never a fixed 6").**
   `unused_3`-`unused_6` keep the 0.2.0 matrix width in the configuration.
   Keeping them now is right for objective identity (should-fix 2). The spec
   should say that a form may later declare fewer slots, and how unused rows
   are dropped then (a `config_format` step).
3. **Independence from the engine's scaling (§2, engine readability; §6).**
   With natural values stored, the configuration no longer depends on the
   engine's `mean`/`sd` scaling of `len_mid`. A stage 5 engine can drop that
   scaling, or change the double normal's internals, without a format change:
   only the registry's conversion changes. This is the main
   forward-compatibility gain and deserves a sentence in the §7 check at
   lines 1516-1519. Partitions are fine: versions per sex or morph share the
   quantity's grid.
4. **Prior type names across transforms (§2, principle 3).** See should-fix 3:
   `"normal"`/`"lognormal"`/`"logitnormal"` with `par1` always in table units
   gives one rule for every family. Settle it before stage 5 forms add more
   `logit` slots (shares, proportions).

## On the open questions

I agree with all five recommendations. For OQ1 the argument is stronger than
stated, since fits hold no configuration (should-fix 4). OQ5's
`l95_minus_l50` also gives the pattern for the Richards renames in
should-fix 5.

# Fix check: `tmp-337-spec-fixes` (23e3ecb; 3b7b413 and 23e3ecb on c17a0c8)

Also read: `spec-check.R` and `notes.md` at sandbox 3291568. Line numbers are
in CONFIG-SPEC at 23e3ecb.

Verdict: **go**, after two short text fixes (A and B below) that need no
re-review.

## Items

| Item | Status |
|---|---|
| S1 peak near the top of the grid | Fixed: `setup_selectivity_plateau` (M), catalogue row added, edge-case text consistent |
| S2 priors on unused and fixed slots | Fixed: kept, they count in the objective; text and default table agree (lines 1296-1303, 1374-1375) |
| S3 prior types | Fixed: `"logitnormal"` in the 5.9 table (773-774), student kept on `none` rows, beta reserved; but see A |
| S4 contract and migration | Fixed: no converter, rebuild error, the stored-fit sentence corrected, catalogue text updated |
| S5 one name, different meanings | Fixed: `ascending_l95_minus_l50`, `descending_l05_minus_l50`; renamed in the starts, defaults and tables |
| S6 round trips and sentinels | Fixed: stable forms, measured errors, clamp rule with `config_selectivity_clamped`; but see B and nit c |
| S7 fit outputs | Fixed: new "Fit outputs" subsection (delta-method SEs correct, including `v/2` for the double normal widths); in the step (b) list |
| Nits 1-8 | Fixed (notes cite c17a0c8 and 23e3ecb; the step (b) list has the additions) |
| Design questions 1-4 | Addressed: "Deviations and fixed slots" subsection, the §7 check's new bullet, prior naming |

## Checks run

* Updated `spec-check.R` runs clean: maximum round trip 8.88e-16, curve
  checks unchanged, logit round trip 4.6e-14 at 7 and 2.2e-10 at 15, the
  sentinel and DN peak-198 lines as stated.
* Independently:
  * a logitnormal prior (centre 0.018, SD 2) evaluated on the slot equals
    the logit-scale normal exactly (difference 0 to 6e-15);
  * the default centre at DN `start` round-trips to exactly -9;
  * the prior constant on a fixed sentinel slot is unchanged when the value
    and the centre are both clamped (-1.612 either way).

## Remaining

A. **R11 (3) contradicts 5.12a (line 822-823).** It still says the
   transform `"logit"` "is reserved and is `setup_transform` in stage 1a",
   while 5.12a enables it in 1a for `plateau_fraction`, `start` and `end`.
   Also, R11 (2) lists the type/transform pairs without `"logitnormal"`
   with `"logit"`. Fix: in (2) add "`"logitnormal"` with `"logit"`"; in (3)
   say "enabled by #337 for the double normal's `plateau_fraction`, `start`
   and `end` (logit-normal prior; beta reserved); reserved elsewhere and
   `setup_transform` in stage 1a".

B. **The clamp rule must cover the prior centre (lines 1483-1499).** 0.2.0's
   `get_priors()` centres a sentinel slot's prior on the sentinel itself.
   If only `init` is clamped, the adapter converts the centre `-999` to
   probability 0 (logit row) or a median of 0 (log row), which
   `setup_prior` rejects. Fix: "the clamp applies to `init`, the bounds and
   the prior centre alike". With both clamped, the prior term on the fixed
   slot keeps its constant.

## Nits (optional)

a. Open question 1 still says "the configuration converts exactly". Since
   there is no converter now, say "rebuilds".
b. Open question 5 still says "`descending L50`"; it should say "L50 of the
   descending limb" (as in line 1430).
c. **The clamp range.**
   * With the stable forms, the negative logit side is exact down to -700
     (checked at -30, -100 and -700: error 0). Clamping at -15 turns a
     0.2.0 `start` of -999 (about 0) into 3e-7 for no numerical reason.
     Suggest -700 to 15 on logit rows.
   * Log rows need an upper limit too: `exp(710)` is `Inf`, so use
     `p <= 700`.
d. Line 1487: "SS3 conversions write `-999`" is not what the code does.
   `convert_ss3_selex_to_rtmb()` maps SS3's -999 to -9 (`R/selectivity.R`
   around 476). The sentinels come from hand-built 0.2.0 lists. Reword.

## Open questions

All five are stated with a recommendation and the trade-off, so the user can
decide from the text alone. Only nits a and b remain.

# Fix check 2: Gemini items (`tmp-337-spec-gemini` e372edb on a23162f; sandbox 8041677)

Verdict: **go**, after two text fixes (A and B below) that need no
re-review. Line numbers are in CONFIG-SPEC at e372edb.

## Items against the triage

* All implemented as decided:
  * blocking B1-B5 (B5 but see B);
  * should-fix S1-S7 (S2 but see A);
  * nits N1-N4 (N1 partly, nit a);
  * DQ1-4 (in §10 items 7-9, and in the verbs for DQ4).
* The §9.4 rows carry the "not raised yet" marker, and the catalogue
  exemption applies.

## Checks run

* **Tests.** `spec-check.R` (8041677) at e372edb: rc 0, maximum round trip
  8.9e-16, every B3/B4/S2 line as stated. The three tests that read
  CONFIG-SPEC pass at e372edb:
  * `test-opal-setup-catalogue.R`: 4 tests, 0 failed;
  * `test-opal-units.R`: 16, 0;
  * `test-opal-data.R`: 59, 0.
* **B3, checked independently.** -Inf/Inf map to -Inf/Inf on `none` rows,
  0/Inf on `log` rows (including the double normal width form) and 0/1 on
  `logit` rows, with the stable forms (`log(1) - log1p(-1) = Inf`), and back
  again. Only finite bounds are clamped (line 1546).
* **B4, checked independently.** Every default engine bound (-7 and 7 on
  location, width, double normal width and shape slots; -10, -7 and 7 on
  logit slots) round-trips with error 0, except logit 7 at 4.6e-14. That
  holds on the IO grid, a 2 cm grid, a mm grid and an age grid in years
  (worst elsewhere 8.9e-16). So a 1e-12 tolerance detects every default bound
  with a margin of about 20x. The init clamp is sound: an `init` at the
  natural bound converts to 7 + 4.6e-14 and is clamped to 7.
* **S2, checked independently.**
  * The double normal limb is NaN when `1 - exp(-d^2 / upselex)` rounds to
    0. Here `d` is the distance from the peak to the first grid value (or
    from `peak2` to the last), so the condition is `d / width` below about
    1.3e-8, at any width. For example, on the IO grid it is NaN at `d/w` 1e-9
    and finite at 1e-8, for widths 1, 10 and 100 cm.
  * The guard at `1e-6 width` therefore sits about 80x above the singularity
    and catches it.

## Remaining (text only)

A. **S2: the remedy is backwards, and the upper-clamp justification depends
   on the peak (lines 1335-1350 and the `setup_selectivity_value` row).**
   * Remedy: "move the peak off the grid edge or **widen** the limb". The
     singularity is a small `d / width`, so a wider limb makes it worse. It
     should read "or narrow the limb".
   * Clamp justification: "finite to `p` = 37" holds for the interior peak
     that `spec-check.R` uses. I find NaN at `p` = 30 with the peak 0.01 s
     from `xmin` (0.57 cm on the IO grid, 5.7 mm on the mm grid), and at
     `p` = 34 with the peak 10 cm from `xmin`.
   * The 30 is still a reasonable clamp. What keeps the engine finite is
     the guard, not the clamp: at `p` = 30 a width is about 1.5e8 cm, so
     the guard fires for any peak within 150 cm of `xmin`. Say so: "the
     engine is finite wherever the guard passes (`d / width >= 1e-6`); the
     clamp 30 only keeps `exp()` finite". Also note that an import clamped
     to 30 on a double normal width will then get the guard error, which is
     right for a sentinel.
B. **R11 (2) (lines 819-822) still pairs `"normal"`, `"student"` and
   `"beta"` with `"none"` without the B5 exception.** Add "(selectivity rows:
   `"normal"` only in stage 1a; Student-t and beta reserved until stage 1b,
   #337)". 5.12a and `setup_prior` already say this.

## Nits (optional)

a. N1: the §6.2 paragraph on `summary.opal_config()` (line 1899) does not yet
   mention the per-slot readout that 5.12a gives it. Add "per selectivity
   version, its slots by name in natural units with their priors (section
   5.12a)".
b. Line 1565 cites "sections 5.9, 5.12 and 8.5" for the about-5e-14 wording.
   §5.9 has no bit-for-bit claim. The claims are in §5.12 (line 1219) and
   §8.5 (lines 2265 and 2272), and both are updated.
c. R11 (3) says "with a beta or logit-normal prior" and then "beta reserved".
   Dropping "beta or" from the first clause reads more cleanly.
