# Pre-PR review: #296, `dev/ENGINE-SPEC.md`

Reviewed: 8e859753 against `upstream/dev` b69f483b. R checks: opal installed from the
checkout into a temporary library, on the bundled Opakapaka (quickstart), IO yellowfin
and `opal_baseline` models at their start or stored values. "Verified" means run, or read
in the code named; "plausible" means reasoned from the texts only.

Pass 1 was written before `notes.md` and `pr-draft.md` were read.

## Blocking

### B1. R26, R49: the cap is not exactly 1 whenever the catch can be taken (verified)

`hbar = sum(F * smax)` adds each fleet's maximum, wherever in age it is. It bounds the
largest rate at age but is not that rate. Fleets that fish different ages can have `hbar`
above 1 with every rate at age well below 1. Two fleets, two age classes each, 100 fish per
class, 120 fish caught by each (every fish is available, 60% are taken):

```
F 0.6 0.6   max rate at age 0.6   hbar 1.2   factor 0.833   catch taken 199.9 of 240
```

So these are false: "Where the catch can be taken the factor is exactly 1 ... and fitted
models are unchanged" (R26), "changes only a point where the catch cannot be taken" (R49)
and the #351 row of section 12 as a general statement. #351's NPO blue shark O2 (`sum(F)`
1.001, largest rate at age 0.12) is this case unless its `smax` values are small, and the
#351 comment says it was not run. The prototype states the limit ("a bound, not the
maximum"); the specification lost it. Where the cap binds, catch is silently below the data:
no rule asks for it to be reported, although DESIGN 5.6 does for `"pope"`.

On the three bundled models the factor is exactly 1 in every step (run).

Suggested wording for R26: "The factor is 1 (to double precision) while `hbar` is below
about 0.96. `hbar` is never below the largest harvest rate at age, but can exceed it when
fleets with large rates fish different ages; the cap can then bind although the catch could
be taken. The numeric pass reports, per removal event, the factor and the catch not taken,
and a fit with a factor below 1 at its estimates says so." Change R49 to "changes only
points where `hbar` exceeds about 0.96". If legacy models in that range must stay exact
(invariant 4), the bound needs another form: see design question D1.

### B2. Section 6, R31, R32: the constant on the observed side is missing (verified)

0.2.0 adds `add_to_comp` to the observed proportions as well, before scaling to n
(`.opal_prepare_compositions()`: `p <- p + add; p / sum(p) * n`), and a second time for the
Dirichlet's proportions. The specification gives the constant for the prediction only and
calls the multinomial data "counts, unrounded". Consequences:

| Model | Multinomial NLL, 0.2.0 | With the counts as section 6 reads | Difference | Cells equal to 0 in `*_obs_flat` | Cells with zero raw count |
|---|---|---|---|---|---|
| Opakapaka, length | 2166.484312 | 2166.484264 | -4.9e-05 | 0 of 1394 | 10 |
| IO yellowfin, length | 14502.483701 | 14502.483650 | -5.1e-05 | 0 of 43446 | 33392 |
| `opal_baseline`, length | 1013.633663 | 1013.632134 | -1.5e-03 | 0 of 53960 | 37358 |
| `opal_baseline`, weight | 3078.116151 | 3078.105984 | -1.0e-02 | 0 of 238800 | 103482 |

* An implementer who follows section 6 fails the golden test (invariant 4).
* With 0.2.0's data, R31 skips no multinomial cell in any bundled model: every cell is
  above 0. (It works for the integer counts of the Dirichlet-multinomial: 36403 of 43446
  cells on IO yellowfin.) #364's tape reduction then does not happen for the multinomial, or
  is had by changing the objective, which R49 does not list.
* The Dirichlet needs the constant on the data: without it `log(0)`. "The Dirichlet has no
  such cells" is true only because of it.

Suggested: a paragraph after R32: "Observed side. Legacy preset: as 0.2.0, the constant is
added to the observed proportions of each sample, which are renormalised and multiplied by n
(a second time for the Dirichlet). Default preset: [the project lead decides: the same, or
no constant for the two multinomials, which is a numerical change and a row of R49]." State
in R31 that the rule finds no cells under the first.

## Should-fix

**S1. Section 6, weight compositions (verified).** "Weight compositions replace the key by
the weight mapping" is wrong as a formula. 0.2.0 keeps the key and replaces the *rebinning*:
`rebin_w[scheme] %*% (key %*% A)`, equal to `get_weight_like()` to 4e-16. As written, a 200 x
95 mapping meets a vector of 40 ages: "non-conformable arguments". Suggested: "Weight
compositions use the same key; `rebin[scheme]` maps length bins to the sample's weight bins
(under the legacy preset through the model's weight grid)."

**S2. Section 1, table: two stage messages are missing (verified).** Pulses at season
fractions also trigger `stage_composition_form` and `stage_biology_timing`. Opakapaka with
two pulses at 0 and 0.5 gives three errors today, not one. "All other stage messages are
unchanged" would keep rejecting every seasonal model that R42 says runs. Add both rows
(lifted for season fractions, #308), and say what `biology_timing` `"auto"` and `"exact"` and
`length_time = "pulse"` do there: CONFIG-SPEC 4.5 promises one biology version per distinct
fraction, section 3.3 gives start-of-step biology.

**S3. R41: "For one estimated q per index the two units are the same model" (verified).**
Only without a prior or active bound on q. The centre moves with the other parameters, so a
prior on `log_cpue_q` and the "shifted" prior on `log q` differ away from the start; the
default preset writes such a prior (SD 1.5). Opakapaka, B0 raised by half a log unit, same
fitted values: prior term 2.649 centred, 2.792 migrated. The #302 row ("the same fit before
and after migration") then fails by a little for default-preset models. Suggested: "the same
likelihood; the same fit when q has no prior and no active bound. With a prior the objective
differs by the movement of the centre, and the message says so"; test the objective at the
start, and the fit with the prior removed.

**S4. R37, R41: the centre's rows (verified in CONFIG-SPEC 8.3 and the adapter).** "Over the
rows of the index" is wrong for an index with several catchability versions (IO yellowfin's
quarterly q, valid today): 0.2.0 runs one series, hence one centre, per (index, version).
Suggested: "over the rows of the index that use the same catchability version".

**S5. R41: "The two changes of R49 that have no setting" (verified by reading R49).** There
are more: the deviation map (fixed deviations leave the penalty, tied ones count once), the
bias adjustment by mode and the cap have none either. They apply to a migrated configuration
as well, and only one is announced. List them all and say which are named in the message.

**S6. R12, 3.1: records or pulses inside an owned interval (plausible).** An owning removal at
0 with `fraction_end` 1 applies the whole interval's M and F when it runs. An index at 0.5, or
a pulse of another fleet at 0.5, then sees end-of-interval numbers. `fraction_end` is also per
event, so two fleets with different intervals cannot share one. Add: "No event lies strictly
inside an owned interval: setup splits the interval at every event in it [or rejects it in
stage 1b]; all removals of one event have the same `fraction_end`."

**S7. R18: which pulses a sample covers (plausible).** With four pulses and one sample per
season, `"auto"` is catch-weighted "over several pulses": all four, including later ones? R42
says the whole year for imports; for models built with the verbs it is open.
`removals.accumulator` holds one accumulator, so a pulse cannot feed both a seasonal and an
annual sample of one fleet. State the coverage (e.g. "every pulse of the fleet in the step in
stage 1b, whatever the sample's fraction"), or make the link many-to-many.

**S8. R18, R32: explicit `"catch_weighted"` without catch (verified).** `"auto"` gives a
snapshot, but `form = "catch_weighted"` is a legal value. Under the default preset
`b / sum(b)` is then 0/0: NaN in every cell. Say that setup makes it a snapshot with a
message, or rejects it.

**S9. R35, R36: a fixed deviation in a legacy fit with random effects (verified by reading).**
Three answers: 0 (R35, "0 for one fixed"), 1 (`diag(M M')` with R36's identity M) and the ramp
value (R36, "keeps ... its ramp value"). Say which. Also say whether the mode is decided per
vector, as `rdev` can be random while the initial-age deviations are penalised.

**S10. 3.4: the record tables are not enough to compute section 6 (verified by reading).**
`composition_records` has no biology version (which key) and no reference to theta;
`index_records` has no `lambda` and no reference to creep, omega and extra SD (keyed by index,
not by q version). With partitions, `A` has a partition axis and each partition its own key;
section 6 has one `key %*% A`. Add the columns, and `at_length = sum over p of key[b(p)] %*%
A[, p]`. The `settlement` table's `share` is likewise not used by the pseudocode, and #299's
two-partition test needs it.

**S11. R44: `get_f()` for several pulses (verified).** "`-log(1 - H) / dt`, H the total harvest
rate at age, summed over the removals of a step" can be read as summing H: two pulses of 0.6
give `-log(1 - 1.2)`, NaN; the right value is 1.83. Suggested: "for each removal,
`-log(1 - H)` with H its total harvest rate at age; summed over the removals of a step,
divided by `dt`, and averaged over the steps of a year".

**S12. R44: the time of recruitment (plausible).** `get_ssb()` states its label,
`get_recruitment()` does not: the spawning step (R34) or the step of entry, a year apart in
annual models and in the year sum of a quarterly one. State it, and whether age class 1 of the
initial state is a row.

**S13. R23, R42: `initial_f` in seasonal models built with the verbs (plausible).** The
seasonal power is given for the legacy preset only, yet "models built with the verbs at the
same fractions run too". The two rules give different initial states. Say which applies.

**S14. R28 against the #299 row (verified by reading).** The cap may add 5% to the tape and
lands with #299 (#351 comment), whose test is "tape and time no worse than 0.2.0". Suggested:
"no worse than 0.2.0 beyond the cap's allowance (R28)".

**S15. Section 12: tolerances (verified by reading).** #296 item 10 asks for them. "Equal to
the reference" (#299, #301, #306-#310) has none, and #298's "same numbers as the adapter's
data list for every bundled model" leaves out CONFIG-SPEC 8.5's exceptions, which it cannot
meet (e.g. `lf_var_adjust` of `opal_baseline`). Add to R50: identical where the operations are
the same, else a stated relative tolerance, with 8.5's exceptions.

**S16. #296 scope items without text (verified by search).** Item 5: the internal tape builder
and bare optimiser fit used before #301 (#299 and #300 need them). Item 7a: which stage 2-4
items move into 1b. Item 8: a message and example for each new setting. Item 11: fishery-term
selectivity, split catch parts and analytic q are not in 13.2.

**S17. Two specifications that disagree (verified).** R16 replaces a sentence of CONFIG-SPEC
5.9 and R34 re-reads one of 5.7, but those sentences stay, and the new line in Appendix A gives
precedence over that appendix only. Section 1 should have a precedence sentence and a list of
the superseded CONFIG-SPEC sentences: 5.7 deviations, 5.9 `share`, 5.12 "removes centring from
the engine", 9.5 stages.

**S18. R48: what cannot be imported (verified in CONFIG-SPEC 9.6).** `opal_from_legacy()`
still refuses some 0.2.0 models (a prior type with no table form, a non-uniform length grid).
After #309 no engine is left for them. Say what `opal_read()` does: the error, with the stored
fit still readable as data, and the 0.2.x release named.

## Nits

* N1. R43: the list of what shifts omits age-based selectivity (`opal_model()` evaluates it on
  ages from `min_age`), `growth_t50`, `growth_age_offset` and the K-multiplier ages.
* N2. Section 6: the name `floor()` reads as rounding down; use `add_constant()`.
* N3. Section 5: `eps` of the cap has no value (0.001 in the prototype), nor why the factor 2.
* N4. R13: "one more spawning records" -> "one more spawning record".
* N5. R33: `z` is a poor name in a parameter list; and say whether it is also the name under
  the legacy preset, where `random = "rdev_y"` is used today.
* N6. Section 6 says "integer counts" but not how they are made: name `.opal_integerize_composition()` (largest
  remainders) for the Dirichlet-multinomial, and that a sample whose n rounds to 0 is skipped.
* N7. 3.2 `bound`: "data multiplier on the selectivity" is used before R27 explains it.
* N8. 6,718 words; the brief asked for about 6,000.

## Pass 2: `notes.md` and `pr-draft.md`

Claims re-run and confirmed: the 69 samples (fleets 10, 12, 13: 24, 29, 16) of 1,114; the
equality of the pseudocode (exact here); the two test files that read CONFIG-SPEC; the
merges; R14's timing; `config_format` 3 (CONFIG-SPEC 5.12a says so); `.Rbuildignore`.

* P1 (should-fix, `pr-draft.md`). The draft must change with B1, B2 and S1: "the likelihood
  formulas were checked by reading only" can now cite this review, and "please check" should
  name the observed-side constant and the cap.
* P2 (nit, `notes.md`). "`opal_model()` gives NaN on the first two" with log B0 lowered by 3: it
  gives NaN on all three here (`opal_baseline` too). The walk's side is confirmed: numbers
  positive on all three.
* P3 (nit). `.Rbuildignore`: the two other specifications are excluded by name, so the new
  file would ship in the package. One line, `^dev/ENGINE-SPEC\.md$`, belongs in this PR; the
  brief allowed nothing else, so the project lead or orchestrator decides.

The 14 decisions:

| # | Verdict |
|---|---|
| 1, 2, 9, 10, 13, 14 | Sound; follow the texts or the code. No one needed |
| 3 `share` across versions | Sound; evidence confirmed. **Project lead**: it reverses a sentence of CONFIG-SPEC 5.9 |
| 4 samples without catch | Sound. **Project lead**: a numerical change of the default preset, and whether 0.2.x warns. See S8 |
| 5 `"renormalise"` on migration | Sound; #304 should record it |
| 6 fixed and tied deviations | Sound for penalised fits. **Project lead**: a numerical change of the default preset, applied to migrated configurations without a message (S5) |
| 7 offset `r0` | Sound |
| 8 b = 1 for MCMC after a penalised fit | Follows the 2026-12-20 decision; legacy fixed deviations are unclear (S9) |
| 11 `get_f()` | **Project lead**, as a public table shape; fix the wording first (S11, S12) |
| 12 constant in proportion units | The formula sums to 1 and does not depend on `count_units`. **Project lead**, together with the observed side (B2); compare with #352's text, which was not read here either |

B1 and B2 also need the project lead: what the cap may do to a feasible catch, and whether the
default preset keeps the constant on the data.

## Design questions (not blocking)

* D1 (DESIGN 6, invariant 4). Is a cap that can bind on a feasible catch acceptable for the
  legacy preset, or should it use the largest rate at age (the per-age form, 3-57% of tape), or
  bind on `hbar` only under the default preset?
* D2 (DESIGN 6, invariant 7). A seasonal model that runs in 1b with start-of-step biology
  changes when stages 5-6 bring biology at the event's fraction. Should setup record the
  choice in the configuration (`biology_timing`), so that it does not change silently?
* D3 (DESIGN 7). `z` is one vector with one density. Deviations by pool or settlement group
  (R3 of CONFIG-SPEC) will need several blocks; `deviation_map` has no column for one.

## Checked and found clean

* The pseudocode of 4.2 and 5, written in plain R from the text, equals `opal_model()` exactly
  (difference 0) on the three bundled models and on a two-season Opakapaka: spawning biomass,
  unfished trajectory, catch at age; also numbers at age and penalty on the three.
* Index, centred, with creep, omega and extra SD: equal to `get_cpue_like()` to 3e-13. The
  uncentred form is the same expression without the centre; 0.2.0 has nothing to compare it to.
* Multinomial, Dirichlet and Dirichlet-multinomial, length and weight, with 0.2.0's prepared
  data: equal to 6e-14 or better. Skipping zero cells: equal to 5e-15.
* 69 IO yellowfin samples in steps without catch, with a uniform expectation (R18). Its two
  groups of fleets sharing selectivity levels, with a prior on each row (R16).
* R14: an October-start configuration gives the stated steps, fractions and month shares.
* Projections use b = 1 (`project_dynamics()` passes no bias adjustment). `config_format` is 2.
* The functions, ids and columns named as existing exist; those marked new do not.
* The eight rules of report-part2 section 3 and its section 4 resolutions are present.
* Rule cross-references resolve. `git merge-tree` is clean against `337-followup` and
  `347-setup-start-messages`; `git diff --check` is clean.

Not checked: the cap's tape cost, Laplace or MCMC behaviour, the swordfish B7 and albacore M3
configurations, and any timing.

# Fix check (21ced34a)

Verdict: the review fixes are sound; four small wording changes (F1-F4) before the PR opens. No
blocking finding. S19 = P1, N9 = P2 and N10 = P3 above.

## Findings of the first review: 32 fixed, 1 partly, 1 not

| Finding | Result | Where, or what is left |
|---|---|---|
| B1 cap can bind on a feasible catch | fixed | R26, R27, R49, R53, 13.2. The example (1.1, 0.55, 0.91) is right |
| B2 constant on the observed side | fixed | R54, R32, R31, R49. New wording gap: F4 |
| S1 weight compositions | fixed | section 6 |
| S2 two stage messages | fixed | section 1, two rows |
| S3 "the same model" | fixed | after the R41 table; #302 row |
| S4 rows of the centre | fixed | R37 |
| S5 changes without a setting | fixed | 9.2, five listed |
| S6 events inside an owned interval | fixed | R12. New nit: F7 |
| S7 pulses a sample covers | fixed | R18 |
| S8 `"catch_weighted"` without catch | fixed | R18 |
| S9 fixed deviation, legacy random effects | fixed | R35 (0, both presets), R36; mode per vector |
| S10 record tables incomplete | fixed | 3.4, section 6, `share` in 4.2. New nit: F6 |
| S11, S12 `get_f()`, recruitment time | fixed | R44 |
| S13 `initial_f` with pulses | fixed | R23 |
| S14 cap allowance | fixed | #299 row |
| S15 tolerances | fixed | R50, #298 row |
| S16 scope items without text | fixed | R7, section 1, 9.1, 13.2. Selectivity in fishery terms is not named, but #337 answered it |
| S17 precedence | fixed | section 1. New: F1 |
| S18 what cannot be imported | fixed | R48 |
| S19 `pr-draft.md` | fixed | cap, constant and formula checks are in. New: F1 |
| N1-N7 | fixed | R43, section 6, R26, R13, R33, section 6, 3.2 |
| N8 length | **not** | 8,432 words, from 6,718. The growth is mostly answers to this review and the proposed marks; not worth another round |
| N9 NaN claim in `notes.md` | fixed | all three models |
| N10 `.Rbuildignore` | fixed | one line |
| D1 | fixed | open in 13.2, with the project lead |
| D2 | **partly** | open in 13.2, before #308; `"exact"` and `"interpolated"` are rejected meanwhile |
| D3 | fixed | open in 13.2, stage 7 |

## New findings

Blocking: none.

Should-fix:

* **F1. Proposed rules that read as decided: section 1, precedence table, and `pr-draft.md`.** "These
  sentences there are superseded" covers 5.9 (`share`, R16) and 5.2 (`config_format`, R40, R41),
  which are only proposed; `share` is question 4 for the project lead. `pr-draft.md` says the PR
  "also settles" `share`. Suggested: "*(proposed, #296)*" and "*(proposed, #302)*" in those two
  rows, "superseded once the rule is agreed", and "proposes" in the draft.
* **F2. The reverse: decided text marked proposed, R33, R35 and the first row of R49.** DESIGN 9
  decides that the deviations are set by a map; 13.1 lists this against R34 and R35, but the map is
  in R33, marked proposed as a whole. DESIGN 5.4 and 5.6 also state without a mark that b comes from
  the map, is 0 for a deviation fixed at 0, follows the same rule for the initial ages, and that a
  ramp is for penalised fits only; R35 marks all of it. Suggested: open R33 with "A map from the
  configuration says which deviation each settlement event uses." unmarked, and put the mark before
  the linear form, the density on z and the counting; in R35 mark only the formula `diag(M M')`,
  the value for a deviation fixed at another value and what the new text adds; cite R33 in 13.1.
* **F3. R53: "a factor below 1" needs a threshold (verified).** The factor falls below 1 gradually:
  1 - factor is 2e-16 at `hbar` 0.97, 4e-12 at 0.98, 9e-8 at 0.99. Read literally, a fit that takes
  its catch to 12 digits is reported as not taking it. Suggested: "when more than a stated share of
  a fleet's catch is not taken (for example 1e-6)".
* **F4. R54: the Dirichlet under the default preset.** Legacy adds the constant to the data twice
  for the Dirichlet; default says only "both sides". Once or twice changes the objective, and R49
  has no row for it. Suggested: "once on each side", or "as 0.2.0 on the data".

Nits:

* F5. R52 promises a test on every bundled model. Section 12 has every distribution (#300) and one
  model with random deviations (#363); #309 does not say which models. Add "every bundled model".
* F6. 3.1, 3.4: `biology` has a row per partition group, but an event and a composition record hold
  one biology version while section 6 uses `key[g]`. One sentence: the value for each partition
  comes from `version_index`, or the column is for one group in stage 1b.
* F7. R12: a pulse and an owning removal at the same fraction are two events; their order is not
  given (R10 has one removal per fraction). It can go with the stage 10 row of 13.2.
* F8. 13.1 names no source for the unmarked parts of R23 (0.2.0's initial state) and R46 (0.2.0's
  scope of projections; stage 1b row of DESIGN 8.1).
* F9. #351 row: "finite and positive when it cannot" has lost its subject ("when the catch cannot
  be taken"). R31's title lacks its full stop.

## Checked

* R51-R54 and the changed R26-R31, read against each other, DESIGN d080cdc8 and
  `lead-decisions.md`: consistent, apart from the above. R26: the factor is exactly 1 up to
  `hbar` 0.965, and the capped rate stays below 0.9993. R54: 0.2.0's integer counts with and
  without the constant differ by 1 in 11 of 1,114 `io_yft` samples and in none of the other three
  sets of samples (run here). R27's percentages agree with `cap-form/tape.csv`.
* 13.1's proposed list agrees with the marks in the text, issue by issue; its decided dates agree
  with DESIGN 9; every "section 11" in 13.2 has its question there.
* R1-R54 are each defined once and every cited rule exists. Section references and those to
  CONFIG-SPEC 4.2-4.4, 4.6, 5.2, 5.6, 5.7, 5.9, 5.12, 8.5, 9.5, 10 (question 9) and Appendix A
  resolve, and the sentences called superseded are there.
* `git diff --check` clean; merges clean with `337-followup`, `347-setup-start-messages` and
  `design-wave-3` (d080cdc8 and efd2d07d). `test-opal-setup-catalogue.R` (12) and
  `test-spec-338-rename.R` (99): no failures.
* `design-wave-3` has since moved to efd2d07d, which settles the three known differences
  (cap per event, `data.frame`, percentages) in this document's favour; marks unchanged.

Not run: any fit, the cap's tape cost, Laplace or MCMC. The full R walk was not repeated; the
pseudocode's arithmetic for one partition has not changed since 8e859753.
