# Notes: #298, part 2 (time and data)

Branch `tmp-298-records-rebase` (fork; later `298-engine-records`), head 3069dc76 (then `tmp-298-records-gemini`, fef96747: see "After the Gemini review"; now `tmp-298-records-final`, 098d8a11), on part 1 at fe93a767 (`tmp-298-part1-final`, on `dev` abd9c282). Before: `298-engine-records` (9d7311a5) on fb360819. Design: `../298-engine-inputs/design.md` sections 9 and 12, and `part-2-brief.md` there. Head and checks: `pr-draft.md`.

## For the user

1. **n under `"truncate"`.** Built as n of the fish inside = n times the share inside, before `n_cap` and `var_adjust`. 0.2.0 counts all fish, also those outside.
2. **The size range on samples with other bins than the model's.** `CONFIG-SPEC.md` 5.2 says it applies to every sample; 0.2.0 ignores it there. Built as the specification says, for the default preset. It changes such models with #301. No bundled model has a size range on such samples.
3. **Predicted fish above the weight grid**, default preset, `weight_bin_*` settings given: in the last bin (`CONFIG-SPEC.md` 3.4 and 5.2), 0.2.0: in none. Changes with #301.
4. **Imported index with creep, rows out of time order** (design, section 11, question 3): decided on 2026-12-23: creep follows time for imported models too, with a message on import (#301). The tables do so already.

## Settled while building, by the specification

* The third rule of `schemes$tails` is `"truncate_predicted"`: only predicted fish are dropped. Under the legacy preset `"truncate"` always has this name, also when no fish lie outside.
* **No message of its own for `"truncate"` under the legacy preset.** I had written one (`setup_tails_legacy`). After the rebase it said the same as the warning `setup_truncate_tails` of PR 386, and also when no fish lie outside, where nothing is wrong. It is gone; the warning, unchanged, is the "setup message" of the decision.
* A sample bin that lies partly inside the size range is kept whole. A range without any bin of the sample: no record under `"truncate"`; all fish in the nearest bin under `"accumulate"`.
* Weight samples of a model without a weight grid: `max_size` is the lower edge of the last bin of the sample that is kept.
* **Weight compositions without `weight_bin_*`** are an adapter limit: the specification uses the settings only for the legacy two-stage mapping, and with a grid that holds all fish both routes give the same matrix. It is a third reason in `.opal_adapter_limits()`.
* For the Dirichlet, `cells` has every bin and `log_norm` is NA.
* Under the legacy preset the `form` of a likelihood row is not read, as in 0.2.0 (R18).
* `setup_catch_interval`: `opal_setup()` makes the first check only. The second ("no fraction_end") is made by the builder, so that a user of `"continuous"` reads that the method is not there yet, and not first that an interval is missing.
* `setup_composition_snapshot` can be reached from `opal_setup()`, other than the design says: `stage_composition_form` stops only models with other catch or observation times. The message is not true of the 0.2.0 engine, so setup leaves it out while `inputs` exists.
* Spawning and settlement are at fraction 1; setup refuses other times until stage 7. The times of `"pope"` come with that method (stage 6).
* `min_size` above `max_size` is now an error for weight compositions without a weight grid too.

## After the review (`review.md`, `fix-brief.md`)

* **Incomplete model years** (`config_years_incomplete`). The brief says "all months" of the year. Built a little narrower: a month counts when at least half of the model years with catch have catch in it. Read literally, a fishery that is open from April to September would get the warning in every model. Rows with value 0 cover their months.
  * The remedy names the nearest model year inside that has catch in its own outer month. If there is no such pair, the text says to add the catch or give the years.
  * A last model year that only an index or a composition reaches gives the warning too ("0 of the 12 months").
  * **Who gets it now:** no bundled data set (`io_yft_obs`, and the data of Opakapaka, `opal_baseline` and WCPO bigeye given to `opal_config()`), no article and no help example. Imports never do. Of the two sandbox models, albacore M3 would, for 1954, if its data were given to `opal_config()` without `first_year` (3 of 8 fishing months); its script gives the years. Swordfish B7 would not.
* **After the fix check** (`review.md`): the warning asks only for the outer fishing month at each end, and the suggested years pass the same test. The reviewer proposed to suggest complete years only; the coordinator chose the same test for both, because "complete" would skip good years of monthly data with one empty month. One fleet's data that stop early while another's go on give no warning (accepted, in the code comment).
* **`creep_step`** is in order of the rows' midpoints. Rows with the same midpoint are ordered by month, then season.
* **`"pope"`:** `ENGINE-SPEC.md` R12 and `CONFIG-SPEC.md` 5.4 now say that the builder follows it from stage 6 on.
* **Spec tests** (replaced, see the rebase below): four tests of `tmp-298-spec-tests` are in `test-spec-298-records.R`, unchanged, with the helpers they need. The creep test has a second one beside it, with the reviewer's two examples. It fails without the fix.
* **Decided by the user on 2026-12-24:** incomplete model years stay in by default, with the warning and without an option (CONFIG-SPEC 4.2).

## Rebase on part 1 with Gemini's fixes (2026-12-24)

Branch `tmp-298-records-rebase`, first on 4b5f6589, then on fe93a767 (one more commit, only in `test-spec-298-tables.R`; no conflicts); `298-engine-records` (9d7311a5) did not move. Conflicts only in tables of CONFIG-SPEC 9.4 and 9.5 and ENGINE-SPEC section 3: part 1's rows, with part 2's additions.

* **Now used from part 1:** `.opal_key()`; `.opal_data_frame()` with its check of lengths. `.opal_bias_engine_inputs()` reads the bias adjustment from `settlement`, no longer from `cfg$parameters`.
* **Not changed:** `.opal_setup_composition_fleets()` makes the samples by step itself. It runs only for a model without length bins, so the shared copy would save nothing in an ordinary setup.
* **Found by the wider suite:** `.opal_setup_message_composition_n()` needed `samples`, but a test on `dev` calls it with `cfg` only. It now has the same default as the samples check (b6dc0dab). `opal_setup()` passes them, so users saw nothing.
* **Found on the way:** in tables without rows, `accumulators$form`, `composition_records$log_norm` and `$dispersion` were logical (the `ifelse()` of Gemini's finding 11). One of these hid a key of length 1. Fixed, with a test of the types of every table. No model result reads them.

Captures: 9,963 of 9,966 the same as `dev`. With one thread for linear algebra five more differ, by 1e-15 or less, in standard errors only; the captures of `dev` were made with the default threads.

### Tests by the separate author

All of `test-spec-298-records.R` of `tmp-298-spec-tests` is in, as the author's three commits. A commit of ours then takes out: the two `"pope"` expectations (stage 6), and "the steps are the calendar", which `test-spec-298-tables.R` has. The message on one sample may be singular or plural. (Changed after the Gemini review: the deleted test is back and the singular text is exact.) The PR text lists every expectation that differs from the author's file (0b5e99f3). The author's own commits change one expected value (the constant of `add_to_comp`, R54 and R32) and remove none. The second creep test is now in `test-engine-records.R`.

### Mutations

121 changes of the code and 71 of a column (its last element made wrong), one at a time. First against `test-spec-298-records.R` without its comparison with 0.2.0: 133 fail there. The other 59 were run against `test-engine-records.R` with its comparison with the adapter switched off, so that only values worked out by hand count: all fail. 44 of them fail in a test named "by hand: ...", which are new. Run at cffc0989 (first pass), 22d67ea9 and ed2ca341; the R code is the same in all three. These are hashes from before the last rebase.

| Change of the code | First failing spec test | Else, in `test-engine-records.R` |
|---|---|---|
| time key: month left out | R14: October model years with annual catch, index and composition rows |  |
| time key: target left out | none | by hand: samples of two fleets on one date keep their own times |
| in weight: named units are numbers | R3: events and records are made with no RTMB call |  |
| in weight: all | ENGINE-SPEC 3.2: catch in numbers and in another mass unit |  |
| catch: continuous ends at 0.5 | R12: a removal that owns an interval applies its mortality itself |  |
| catch: edited fraction not seen | R12: an edited continuous row without fraction_end is an error |  |
| catch: edited origin not seen | none | catch over an interval: the default timing follows the catch method |
| catch: preset origin counts as edited | R12: a removal that owns an interval applies its mortality itself |  |
| catch: mass units not converted | ENGINE-SPEC 3.2: catch in numbers and in another mass unit |  |
| catch: count units not converted | none | catch: units, first_catch_step and rows without catch |
| catch: units of the first fleet | ENGINE-SPEC 3.2: catch in numbers and in another mass unit |  |
| catch: fraction_end lost | R12: a removal that owns an interval applies its mortality itself |  |
| catch: fleet order reversed | none | by hand: removals by fleet, and the selectivity of their step |
| first_catch_step ignored | R12: no removal before first_catch_step |  |
| first_catch_step one late | R10, R13: the full event table of a three-step model (ENGINE-SPEC 3.1) |  |
| fished: only catch the walk takes | none | by hand: a legacy sample of a fleet whose catch is all before the firs |
| index: rows not in the calendar kept | none | by hand: index records of several indices, versions and times |
| index: use ignored | none | by hand: index records of several indices, versions and times |
| index: order by row | none | 3.4: creep_step follows time within a step |
| index: name after time | none | by hand: index records of several indices, versions and times |
| index: lambda of the table order | invariant 8: shuffled rows give the same events and records |  |
| index: sd as variance | R17, ENGINE-SPEC 3.4: an index record rebuilds its data row |  |
| index: selectivity of the index name | R17, ENGINE-SPEC 3.4: an index record rebuilds its data row |  |
| index: selectivity at step 1 | none | by hand: index records of several indices, versions and times |
| index: catchability at step 1 | none | by hand: index records of several indices, versions and times |
| index: creep_step from 1 | R17, ENGINE-SPEC 3.4: an index record rebuilds its data row |  |
| index: creep_step over all series | R17, ENGINE-SPEC 3.4: an index record rebuilds its data row |  |
| index: creep for hyperstability | none | by hand: index records of several indices, versions and times |
| index: positions by row | R17, ENGINE-SPEC 3.4: an index record rebuilds its data row |  |
| index_obs: natural scale | R17, ENGINE-SPEC 3.4: an index record rebuilds its data row |  |
| index: in weight of the fleet's catch | none | by hand: index records of several indices, versions and times |
| grid: weight a and b swapped | none | weight compositions map the length bins onto their own bins |
| grid: weight count one short | none | weight compositions: the size range and fish above the weight grid |
| grid: length tolerance ignored | none | by hand: bin edges within the tolerance are those of the model |
| grid: units of length for weight | none | weight compositions map the length bins onto their own bins |
| scheme: min_size one bin early | #380: accumulate puts fish outside the range in the end bins, n unchan |  |
| scheme: max_size one bin early | #380: accumulate puts fish outside the range in the end bins, n unchan |  |
| scheme: max_size is the upper edge | #380: accumulate puts fish outside the range in the end bins, n unchan |  |
| scheme: range only on native bins | none | by hand: the order of the records and the schemes they share |
| scheme: legacy range on all bins | none | the size range applies to samples with other bins than the model's |
| scheme: empty truncate kept | none | the size range applies to samples with other bins than the model's |
| scheme: edges not put on the grid | none | by hand: bin edges within the tolerance are those of the model |
| scheme: accumulate only above | #380: accumulate puts fish outside the range in the end bins, n unchan |  |
| scheme: accumulate only below | #380: accumulate puts fish outside the range in the end bins, n unchan |  |
| scheme: accumulate never | #380: accumulate puts fish outside the range in the end bins, n unchan |  |
| scheme: predicted accumulated always | #380: truncate drops fish outside the range and n is that of the fish |  |
| scheme: legacy grid ends as default | none | weight compositions: the size range and fish above the weight grid |
| scheme: edges are the outer ones | design section 12: weight compositions need no weight grid settings |  |
| observed: truncate pools | #380: truncate drops fish outside the range and n is that of the fish |  |
| observed: empty sample kept | #380: under truncate a sample with no fish inside has no record |  |
| observed: cap after adjustment | #380: the share inside is taken before n_cap and var_adjust |  |
| observed: cap ignored | #380: the share inside is taken before n_cap and var_adjust |  |
| observed: adjustment multiplies | R17, R31: effective n scales the counts, and cells skip zeros |  |
| observed: constant not normalised | R17: composition records rebuild every sample from the flat vector |  |
| observed: constant on default DM | none | by hand: the observations of every distribution |
| observed: legacy DM not rounded | none | by hand: the observations of every distribution |
| observed: rounded to 0 kept | none | the records equal the adapter's for small models and every distributio |
| observed: multinomial without constant | R17: composition records rebuild every sample from the flat vector |  |
| observed: multinomial as proportions | R17: composition records rebuild every sample from the flat vector |  |
| observed: legacy Dirichlet once | none | by hand: the observations of every distribution |
| compositions: use ignored | none | data left out of the likelihood have no records |
| compositions: type before fleet | none | by hand: the order of the records and the schemes they share |
| compositions: bins unsorted | R3: events and records are made with no RTMB call |  |
| compositions: bin units ignored | none | weight compositions map the length bins onto their own bins |
| compositions: legacy truncate as default | #380: schemes$tails has a value for each of the three rules |  |
| compositions: scheme key without edges | none | by hand: the order of the records and the schemes they share |
| compositions: scheme key without range | none | by hand: the order of the records and the schemes they share |
| compositions: schemes never shared | none | by hand: the order of the records and the schemes they share |
| compositions: log_norm of n only | none | by hand: the keys and constants of composition records |
| compositions: log_norm kept for Dirichlet | none | by hand: the keys and constants of composition records |
| compositions: dispersion kept for multinomial | none | by hand: the keys and constants of composition records |
| compositions: dispersion of length for weight | none | by hand: the dispersion, weight in the likelihood and biology of a rec |
| compositions: obs_start one early | R17: composition records rebuild every sample from the flat vector |  |
| compositions: cells of all bins | R17, R31: effective n scales the counts, and cells skip zeros |  |
| compositions: cells of Dirichlet above 0 | none | by hand: the keys and constants of composition records |
| compositions: constant_form always proportions | none | by hand: the keys and constants of composition records |
| compositions: biology of step 1 | none | by hand: the dispersion, weight in the likelihood and biology of a rec |
| compositions: lambda 1 | none | by hand: the dispersion, weight in the likelihood and biology of a rec |
| accumulators: legacy by the preset only | R10, R13: the full event table of a three-step model (ENGINE-SPEC 3.1) |  |
| accumulators: one per record | R17: length and weight samples of one fleet and time share an accumula |  |
| accumulators: fractions not told apart | none | by hand: snapshots at two times of a step, and their events |
| accumulators: order by row | none | by hand: the order of the records and the schemes they share |
| form: one pulse is catch-weighted | R18: default preset, a sample in a step without catch is a snapshot |  |
| form: interval is a snapshot | none | catch over an interval: the default timing follows the catch method |
| form: asked snapshot ignored | none | by hand: snapshots at two times of a step, and their events |
| form: refused stays catch-weighted | R18: asking for catch_weighted in a step without catch gives a message |  |
| order: snapshot before index | R10, R13: the full event table of a three-step model (ENGINE-SPEC 3.1) |  |
| order: removal before index | R10, R13: the full event table of a three-step model (ENGINE-SPEC 3.1) |  |
| order: settlement before spawning | R10, R13: the full event table of a three-step model (ENGINE-SPEC 3.1) |  |
| order: ageing last | R10, R13: the full event table of a three-step model (ENGINE-SPEC 3.1) |  |
| events: removal per fleet | R10, R13: the full event table of a three-step model (ENGINE-SPEC 3.1) |  |
| events: removals of all times together | R10-R12: two pulses in a step split its survival and share its catch |  |
| events: no initial spawning record | R10, R13: the full event table of a three-step model (ENGINE-SPEC 3.1) |  |
| events: spawning ref from 0 | R10, R13: the full event table of a three-step model (ENGINE-SPEC 3.1) |  |
| events: biology of step 1 | none | by hand: the dispersion, weight in the likelihood and biology of a rec |
| events: biology on every event | R10, R13: the full event table of a three-step model (ENGINE-SPEC 3.1) |  |
| events: owned survival fished | R12: a removal that owns an interval applies its mortality itself |  |
| survival: end always 1 | R10-R12: two pulses in a step split its survival and share its catch |  |
| survival: fraction_end not a time | R12: a removal that owns an interval applies its mortality itself |  |
| survival: only where something happens | none | a table without rows has the columns and types of one with rows |
| intervals: not checked | R12: an event inside an owned interval is an error |  |
| intervals: edge counts as inside | none | catch over an interval: the default timing follows the catch method |
| intervals: ends may differ | R12: the removals of one event have the same fraction_end |  |
| intervals: compositions not checked | none | by hand: samples of two fleets on one date keep their own times |
| removals: selectivity at step 1 | none | by hand: removals by fleet, and the selectivity of their step |
| removals: event of the step only | R10-R12: two pulses in a step split its survival and share its catch |  |
| removals: accumulator by fleet only | ENGINE-SPEC 3.2: removals by fleet, with selectivity and accumulator |  |
| accumulators: close is open | R10-R12: two pulses in a step split its survival and share its catch |  |
| accumulators: open is close | R10-R12: two pulses in a step split its survival and share its catch |  |
| accumulators: snapshots not added | R10, R13: the full event table of a three-step model (ENGINE-SPEC 3.1) |  |
| settlement: bias by row | none | by hand: settlement and the deviation map name the right rows |
| settlement: absent bias 0 | none | by hand: settlement and the deviation map name the right rows |
| settlement: share 1 | none | by hand: settlement and the deviation map name the right rows |
| settlement: pool number always 1 | none | by hand: settlement and the deviation map name the right rows |
| settlement: partition set always 1 | none | by hand: settlement and the deviation map name the right rows |
| settlement: event of the step before | R33, R34: settlement by spawning step and the identity deviation map |  |
| map: column by row | R33, R34: settlement by spawning step and the identity deviation map |  |
| map: weight 0 | R33, R34: settlement by spawning step and the identity deviation map |  |
| biology_at: always the first | none | by hand: the dispersion, weight in the likelihood and biology of a rec |
| records: accumulator is the record | R17: length and weight samples of one fleet and time share an accumula |  |
| index: fraction 0 | R10, R11: a record inside a step splits its survival |  |

Test names are cut at 70 characters. Of the columns, the spec tests miss `log_norm`, `constant_form`, `season`, `sex` of `composition_records`; "by hand: the keys and constants of composition records" has them.

## After the check of the rebase (2026-12-24, 3069dc76)

* **Times equal but for rounding:** `.opal_engine_times()` gives them one value in `cfg$timing`, before anything is read from it. It looks at all steps together, not at each step, because a catch row without a step holds for every step. So a time also moves, by 1e-9 at most, when its near neighbour is in another step. The times that opal derives from the calendar did not differ in their last digits (the review), so they stay.
* **After that rule** the checks of times (`setup_fraction`) run again, now in `.opal_check_event_times()`, shared with setup: 1 - 1e-12 for a sample is 1, which is no time for a sample.
* **Mutations:** the reviewer's nine and eight on the new rule. All 17 fail a "by hand" test.
* **`group` ignored** in likelihood rows, thetas and bias adjustments: ENGINE-SPEC 13.2, stage 11a.
* **Memory:** `opaka_setup` 15.78 MB, 1.081 times the baseline.

## After the Gemini review (2026-12-24)

Branch `tmp-298-records-gemini` from 3069dc76, head fef96747. `298-engine-records` did not move. Rulings: `gemini-triage-parent.md`. "Before" is 3069dc76.

| Finding | Input | Before | After |
|---|---|---|---|
| B1, lengths | grid 10 to 50 by 10, tolerance 0.5, sample edges 10.3 to 50.3, `min_size` 19.7, `max_size` 30, legacy | observations 10, 20, 70; edges 10, 20, 30, 40 | 30, 70; edges 20, 30, 40, as 0.2.0 |
| B1, weights | grid 0 to 10 by 2, tolerance 0.05, edges from 2.04, legacy | `rebin` differs from 0.2.0's by up to 0.044 | equal |
| B2 | weight samples that are not used, no length bins | warning "no non-missing arguments to min; returning Inf" | none |
| B2 | `weight_bin_*` without `length_weight` | R's error "invalid 'ncol' value (< 0)" | `opal_setup_no_version`, which names `length_weight` |
| B3 | `weight_edge_tol` 0, bins of 2 kg, range 2 to 4, `"truncate"` | n 10, the last bin lost; a range of one bin: no record | n 25; n 10 |
| B4 | two samples, one edge 4e-8 apart, tolerance 1e-8 | both get the scheme of the first; other results with the years swapped | each has its own, in either order |
| S1 | October start: February and November | February first | November first, as the index records |
| S2 | `min_size` -5, Inf or NaN for weights without `weight_bin_*` | accepted | `opal_setup_likelihood` |
| S2 | a range without any fish of the fleet | nothing said | message `opal_setup_composition_outside` with fleet, type, `min_size` and `max_size` |
| N1 | one fishing month | "1 fishing months" | "1 fishing month" |
| D1 | index events | by position in the sorted table | by reference |
| D3 | February 2001 to 2005, June 2002 to 2004, January 2003 and 2004 | suggests 2004 as last year, then warns about 2001 | suggests 2003 to 2004; no second warning |

N2 (help of the limits in CONFIG-SPEC), N3 (comment) and D2 (ENGINE-SPEC 13.2, stage 8) are texts only.

* **The message on a range without fish** is left out while the 0.2.0 engine runs the model, like `setup_composition_snapshot`: 0.2.0 treats these fish in another way. #301 removes that handler.
* **What still differs from 0.2.0 under the legacy preset:** two samples whose edges are *not* the grid's and agree within the tolerance share the first one's scheme in 0.2.0. The new tables keep them apart. The difference is of the size of the tolerance, and 0.2.0's result depends on the order of the samples.
* **Not changed:** `min_size` above `max_size` by less than the tolerance (20.04 and 20) is an error in setup, although both mean the same edge.

### Settings that the new code reads

"At 3069dc76" and "now": is there a test with a value other than the default? Tests of the separate author are marked (a). No gap is left for the author.

| Setting | Where read | At 3069dc76 | Now |
|---|---|---|---|
| `preset` | records, schemes, observations | yes | yes |
| `catch_method` | catch times | yes | yes |
| `first_year` | calendar | yes | yes |
| `year_start_month` | times of samples | yes (7, 10) | yes |
| `dt` | catch, options, ages | 1/4; 1/12 not for the records | 1/12 (a, M27) |
| `first_catch_step` | removals, bias adjustment | yes | yes |
| `mass_units` | catch, weight bins | bins no | lb (a), and against 0.2.0 |
| `count_units` | catch in numbers | catch only | n (a), and against 0.2.0 |
| `length_units` | length bins | **no** | mm (a), and against 0.2.0 |
| `length_bin_start`, `_width`, `_count` | grids | yes | yes, also a width of 0.1 |
| `length_edge_tol` | schemes | once, default preset | 1e-9 to 0.5, both presets, also (a) |
| `weight_bin_start`, `_width`, `_count` | grids | yes, start always 0 | start 1 too |
| `weight_edge_tol` | schemes | **no** | 0 to 0.5, both presets, also (a, M11) |
| `n_age`, `min_age` | options | yes | yes |
| `growth_plus_group`, `prior_mapped_only` | options | yes | yes |
| `initial_state` | options | no (setup refuses others) | yes, builder only |
| `min_size` | likelihood rows | yes | yes, also near an edge |
| `max_size` | likelihood rows | only with `min_size` | alone too (a, M23) |
| `tails`, `form`, `n_cap`, `var_adjust`, `add_to_comp`, `lambda`, `distribution`, `use` | likelihood rows | yes | yes |
| `bin_units` | composition rows | weights only | lengths too (a, M13) |

`composition_require_aligned` is read by setup's checks, not by the new code.

### Mutations again

The whole list again on the new code, one error at a time: 171 changes of the code (our 121 and 17, some adapted to the new `.opal_engine_scheme()`; new ones on the snapping, the keys and the message; Gemini's 19, M29 and M30 by hand in `opal-config.R`) and 71 of a column. The separate author's two files, without the comparison with 0.2.0, find 183 (115 and 68). The other 59 (56 and 3) are found by `test-engine-records.R` with its comparison with the adapter switched off. None survives.

* Two on the snapping were found by no test at first: weight samples keep their own edges under the default preset, and the end of the last bin where start + k × width is not exact (width 0.1 from 0.3). Each now has a test by hand.
* The table above is of the first round; its test names still hold, but the author's new file finds more of them.

## After the check of the Gemini fixes (2026-12-24)

Points of `review.md`, "Check after the Gemini fixes". Commits on `tmp-298-records-gemini`: f56237cd (points 1 to 3), 0dcf7d04 (memory). Then the whole stack, both parts, rebased from `dev` abd9c282 onto c4926d37 as **`tmp-298-records-final`, head 098d8a11**; the rebased part 1 ends at 44965c60 (was fe93a767). No conflicts; `git range-diff` shows all 68 commits unchanged. `298-engine-records` did not move.

* **One bin too many at tolerance 0** (bins from 0 by 0.3, `max_size` 1.5, `"truncate"`): 7 before, 6 after, for lengths and weights. The end of the last bin is the next edge of the grid, as the reviewer proposed.
* **Mutations:** the reviewer's three now fail a test by hand. Of the two others, limits put on the sample's edges first has no test. The message for samples without any fish has a check, but the error itself still passes: since the memory change the message is not reached unless another sample of the model is outside its range. `opal_data()` drops such samples.
* **Remaining difference from 0.2.0** (off-grid edges within the tolerance): now in the PR text and in ENGINE-SPEC, #298 row of the acceptance table.
* **Memory of `opaka_setup`**, by the memory case, baseline 14.60 MB, gate 1.10:

| | MB | Ratio |
|---|---|---|
| `dev` c4926d37 | 15.51 | 1.062 |
| part 1 (44965c60) | 15.77 | 1.080 |
| part 2 before the savings | 15.89 | 1.089 |
| part 2 after them (098d8a11) | 15.77 | 1.080 |

  So part 2 adds nothing over part 1, and 0.29 MB is left. The savings: the counts of a sample are taken once, fish inside are not summed again when all bins are kept, the message is made only when a sample is outside, and events are found by row number. The captures stay as they were: 9,963 of 9,966 as `dev`, the same three messages as before.

## The warning `setup_truncate_tails` (PR 386)

* **Does its text still fit?** Yes, until #301. Setup builds the new tables too, but `opal_obj()` runs on 0.2.0's inputs, where `"truncate"` treats data and prediction differently under both presets.
* **With #301** the text is wrong for the default preset, which then drops the fish on both sides. The warning should be given only for schemes with the rule `"truncate_predicted"`. It should be made from the new tables, as it comes from the 0.2.0 data preparation, which goes. The help of `weights()` ("Use it only when the data hold no fish outside the range") and the `tails` row of `CONFIG-SPEC.md` 5.10 change with it.
* **A model whose `inputs` is `NULL`** (brief, item 7) gets no warning today.
  * Default preset: it needs none. Only the new engine will run it, and there both sides are treated alike. The warning would be wrong.
  * Legacy preset: the warning would be right. It is missing until #301, when the change above adds it. No fit is affected before that, as `opal_obj()` stops for such a model.
  * Possible later, not needed: under the default preset, a message with the share of fish left out, because n becomes smaller.

## Allocation

`opaka_setup` had 0.67 MB left. The new tables cost about 1.7 MB. The largest single cost in setup was `.opal_config_check()`, 1.5 MB, which ran twice on the same configuration: once in setup's structure phase and again at the start of the adapter. The adapter's call is gone (nothing else calls the adapter). Result at 16e32a2c, by the memory case: 15.91 MB, 1.090 times the baseline. After the review the composition samples by step are made once: **15.73 MB, 1.077 times the baseline** (part 1: 15.65 MB, `dev` 59bd47ab: 15.48 MB). The gate is 16.06 MB, so 0.33 MB is left. #301 gives much back: the 0.2.0 inputs go.

At b6dc0dab, on part 1 with Gemini's fixes: **15.77 MB, 1.080 times the baseline** (part 1 alone: 15.77 MB). 0.29 MB is left.

## For other issues

* **#299:** `removals$ref` of an event is the first row; the rows of one event are together. An accumulator that nothing adds to has `open` and `close` NA and stays 0 (69 of `io_yft`, legacy).
* **#300:** `index_records$creep`, `hyperstability` and `extra_sd` are NA when the model has no such row; creep then means 0. `n` and `comp_obs` already follow the tails rule.
* **#301:** the warning about `"truncate"` (above); remove the handler around `.opal_engine_inputs()` in `opal_setup()` that leaves out `setup_composition_snapshot` and `setup_composition_outside`, and `.opal_adapter_limits()`.
* **#361:** `.opal_engine_settlement()` and `.opal_engine_deviation_map()` are called by `.opal_engine_map_constants()`, so they are made again when the map changes.
* **ENGINE-SPEC (item 6 of the brief):** the orchestrator's text for #377, #380 and #384 is in the branch (44f28dc9).

## Outside the package tests

Swordfish B7 (468 events, 106 compositions) and albacore M3 (793 events, 346 compositions), converted with their case-study scripts: every table of both parts equals the 0.2.0 inputs to 1e-12, by the functions the tests use.
