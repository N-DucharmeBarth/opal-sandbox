# Stage 1b issue set: independent review

Reviewed: `issue-draft-01` to `-14`, `post-stage-1b.sh`, `proposal.md`, `spec-outline.md`
(branch `claude/opal-stage-1b-orchestrator` @ 5a1fce2, drafts unchanged since 4a6ddf1).
Checked against upstream `dev` 549945f (`dev/DESIGN.md`, `dev/CONFIG-SPEC.md`), the
open #243 branch (`fork/243-setup`: `R/opal-forms.R`, `R/opal-setup*.R`, its CONFIG-SPEC),
#242/#246 code on `dev`, milestone 1's records, and the project-board scripts.
Nothing was written outside this file.

Counts: 2 blocking, 15 should-fix (S-1 to S-15; S-15 is under Script), 14 nits (N-1 to N-14), 7 design questions.

References to #243's spec text are to `fork/243-setup:dev/CONFIG-SPEC.md` (open PR); `dev`'s
copy lacks `stage_vector_basis`, `setup_catchability_centred` and the `share` sentence's
position, but those rows will land with #243 before 1b starts.

---

## Blocking

**B-1. B2 and E6 contradict each other for the legacy preset: what unit does the table hold when `index_centring = TRUE`?**
`issue-draft-02:17` (option 1), `issue-draft-10:9-11,17`.
Option 1 keeps centring in the engine under the legacy preset. E6 then bumps `config_format` to 2
and says "reading or setting up a format 1 configuration converts each estimated catchability row
at its start values (`log q = log_cpue_q - centre`)". A legacy-preset configuration is format 1,
so setup would convert its q to the uncentred unit while the engine (centring on) applies
`- centre` again: a different model, and the golden test (invariant 4, "Legacy preset unchanged"
in `issue-draft-10:18`) fails. The draft never says what the stored unit means under
`index_centring = TRUE`, so as written the migration and the legacy setting cannot both hold.
Fix: in B2 and E6 define the stored unit per setting: with `index_centring = TRUE` the table keeps
the centred unit (CONFIG-SPEC §5.12 stage 1a text still applies); with `FALSE` it is the uncentred
q. The 1 -> 2 migration then (a) for a legacy-preset configuration sets `index_centring = TRUE` and
leaves q unchanged (bit-exact, no message beyond the setting), (b) for the default preset converts
q at the start values. Add to the E6 acceptance: "a format 1 legacy configuration migrated to
format 2 gives an identical setup input (golden)". Put the same rule in the spec-outline §6/§9.

**B-2. B3 option 1 and E5 cannot be met together: the consumers read the 0.2.0 data list, not just the report, and E5 deletes the adapter.**
`issue-draft-03:9,17,20`, `issue-draft-09:10,12,18,21`, `proposal.md:118`.
B3 and E5 promise "projections, plots, MSY and validation keep working unchanged" through a
"0.2.0-shaped report". But `project_dynamics(data, object, ...)` and the plots read `data$n_season`,
`data$n_fishery`, ... (grep: `data$` appears 50 times in `R/plots.R`, 22 in `R/projections.R`,
4 each in `R/opal-validation.R` and `R/opal-catchability.R`). A new-engine object has no 0.2.0
data list once `.opal_adapter()` goes, and rebuilding that list from the tables is the adapter by
another name (E2's own acceptance compares against "the adapter's data list"). E5's acceptance
"no reference to the adapter" and "every exported function ... results equal to the 0.2.0
object's" are therefore not both attainable as written.
Fix: B3 must ask the real question: where does `x$data` come from for the downstream functions?
Options: (1a) a retained, internal "0.2.0 view" of the setup (data list built from `setup$engine`,
named as such, deleted with stages 2-3); (1b) port the consumers. Record the field list for data
as well as the report. Reword E5's last scope/acceptance bullets to match, and make clear the
0.2.0-shaped data builder is not "the adapter" (or relax "no reference to the adapter").

---

## Should-fix

**S-1. `stage_vector_basis` (stage 1b) is not covered and not moved out.**
`proposal.md:19-21`, `issue-draft-04:9`. #243's CONFIG-SPEC §9.5 adds `stage_vector_basis`
("biology vectors at length while the grid has as many bins as age classes (0.2.0 tells them apart
by length)", stage 1b). The proposal says only `stage_outputs`, `stage_year_start` and #281 are
lifted. The new engine has `basis` per version (registry), so it is naturally lifted in E2/E3, but
someone has to own it. Fix: add to E2's scope and acceptance (a configuration with a length-basis
vector on a grid of `n_age` bins runs and equals the explicit basis), and to S0's list of lifted
messages and proposal §1.

**S-2. `share` (parameters) after stage 1b is unaddressed.**
CONFIG-SPEC §5.9: "From stage 1b, `share` is only for elements within one version; mirrors between
targets go through `version_map` (`by_mirror()`)". No draft mentions it. Imported 0.2.0 models keep
cross-target `share` labels (spec §8.2: io_yft fleets 15-16 sharing fleet 14's selectivity levels),
and E2 builds the RTMB map "from parameters rows". Either 1b keeps honouring cross-version `share`
(then say the spec sentence is wrong and fix it in S0) or it rejects/converts it (then io-yft in V1
needs `by_mirror()` rewriting, a migration with a message, and a stage message). Fix: S0/E2 decide
and write it down; V1 case-study replication depends on it.

**S-3. The lift of `stage_year_start` is assigned to two different issues and its content is undefined.**
`proposal.md:118` puts it in E5; `issue-draft-06:19` puts it in E2; `proposal.md:36` (row j) names
neither; `issue-draft-09` does not mention it. Also, #243's check
(`R/opal-setup-stage.R:79-86`) rejects only *annual* data rows (month and season NA) in an
`year_start_month != 1` model, because they fall in two model years; the E2 acceptance ("gives the
right steps and events") does not say what happens to an annual index or composition row that
spans two model years (the spec §4.3 rule for catch is a split by `share`; there is no such rule
for observations). Fix: one owner (E2), and a stated rule in S0 for index and composition rows
(placement at the midpoint, as `config_year_start` says moved rows), with a test on a
MULTIFAN-CL-style calendar that includes an annual index row.

**S-4. E1's start date precedes milestone 1's own planned dates for its dependencies.**
`post-stage-1b.sh:44` (E1 2027-01-18 to 01-29) vs the board (`finish-board.sh`): #243 target
2027-02-16, #245 2027-02-22, #248 2027-02-26. E1 "depends on #243 and #245 merged". Even the
stretch aim (milestone 1 done 2027-01-18 to 01-29, board STATUS 2026-12-10) leaves no gap. Because
the board shows dates, E1 would appear to start a month before its dependencies. Fix: either
state in E1 (and the board) that E1 starts as soon as #243 and #245 are merged (dates
provisional), or move E1 to follow #245's target, or give #243/#245 earlier dates. E1 also
touches `R/opal-verbs-form.R` and `R/config-defaults.R`, where the cleanup PR's items
(`?form` wording, `verb_form_reset` text, #246 stale roxygen) also sit: sequence the cleanup PR
before E1.

**S-5. V1 has no slack and starts before its dependencies end; the milestone due date equals V1's target.**
`post-stage-1b.sh:53` (V1 2027-03-08 to 03-15; E5 target 03-10, E7 target 03-12; due 03-15). V1
must run the timing comparison, four case-study replications on the new engine, articles, DESIGN
and NEWS, `R CMD check` and pkgdown, in the three days after E7. §8.3 puts stages 5-7 after 1b
("March to early April"), and any slip in 1b eats the April freeze. Fix: split V1 into
"timing and case-study replication" (starts when E5 lands, can overlap E6-E9) and "docs and NEWS
release prep" (after E7), or move the due date to 03-19 and say so; give #281 dates too (see N-9).

**S-6. Missing dependency edges (E6, E9, E4 vs E5).**
`issue-draft-10:17,24`, `issue-draft-13:20-21,25`, `issue-draft-08:16`.
E6's acceptance ("same MLE fit", "`opal_catchability(fit)` on new-engine objects") and E9's
("a converted SS3 model ... fits with the form") need `opal_obj(setup)`, `opal_fit()` on the new
engine, which E5 builds; E6 and E9 list only E4 (and E1/B2) and are dated to start with E5
(03-01). Likewise E4's golden acceptance ("fitted estimates identical to 0.2.0") needs a fit, but
the object workflow is E5's scope. Fix: add "internal tape builder and a bare `nlminb` fit" to E3/E4
scope (state it in S0) and keep the `opal_obj`/`opal_fit` integration in E5; add E5 as a dependency
of E6's and E9's fit-level acceptance (or split those into a code part after E4 and a fit part
after E5), and update `proposal.md:104-120` and the dates.

**S-7. Proposal misstates #243's stage message for splines; E9 changes a stage in three documents and lists none of them.**
`proposal.md:33,88` ("#243 stage message names 1b / the new engine"). The registry
(`R/opal-forms.R`: `stage = "5"`) and spec §9.5 (`stage_selectivity_form` ... 5) name stage 5, as
`issue-draft-13:9` correctly says. E9 moves the forms to 1b, which changes CONFIG-SPEC §9.5, the
registry, and DESIGN §8.2 ("Cubic-spline selectivity ... After April") and §8.3 ("September to
November ... cubic-spline selectivity"); V1 mentions "DESIGN.md progress" only generically. Fix:
correct the proposal wording; add to E9's scope and acceptance "CONFIG-SPEC §9.5 row and DESIGN
§8.2/§8.3 updated by this PR (project lead owns DESIGN §12: draft the change in the PR)".

**S-8. E7 does not cover the other `outputs` rows #243 rejects.**
`issue-draft-11:9-12`. `.opal_stage_check_outputs` (`R/opal-setup-stage.R:277-286`) accepts only the
exact default table: `adreport` TRUE for the first four rows only, `by_partition` FALSE, `target`
and age columns NA. So switching `adreport` on for `recruitment` or `numbers` (the main use of the
table, DESIGN §5.7 "per-partition recruitment and numbers are opt-in"), `adreport = FALSE` on a
default row, age ranges on `numbers`, and `by_partition = TRUE` (length-one axis in 1b) are all
`stage_outputs` today. E7's scope lists `target`, age range and `vulnerable_biomass` only. Fix: add
`adreport` toggles on all six quantities, `age_lower/age_upper` on `numbers`/`recruitment`, and a
decision for `by_partition = TRUE` (accept, trivially, or keep rejected until 11a) to scope and
acceptance.

**S-9. E6's migration claim is wrong for fixed and shared q, and "same MLE" holds only for estimated q.**
`issue-draft-10:10,17`. "Fixed and shared q rows are converted the same way" is not defined: a q
shared by several indices has one centred value but one centre per index (`centre` depends on
each index's predictions, spec §5.12), so no single uncentred q reproduces it; and a fixed centred q
is not a fixed uncentred q (the centre moves with the parameters), so those fits are a different
model, not "the same MLE". The #243 message `setup_catchability_centred` exists exactly for this.
Fix: say that estimated rows convert (same model), fixed rows convert at the start values with a
message that the model changes, shared rows are split per index (one version per index) or rejected
with a message; restrict "same MLE" in the acceptance to estimated q and add a test for the fixed
and shared cases.

**S-10. The benchmark harness and baselines are not covered, so CI would not measure the new engine.**
`issue-draft-14:9`, `issue-draft-07:18`. `benchmark.yaml` runs `dev/run-benchmark-ab.R` and the
`tests/testthat/helper-*.R` harness from the HEAD checkout, which (as of `dev`) builds models from
0.2.0 data lists through `opal_obj(data, ...)`. After B1 option 2 that path stays the frozen
engine, so the standing smoke timing A/B would compare 0.2.0 with 0.2.0. Draft 14 only says "timing
against 0.2.0". Fix: add to E4 (golden) or E5 an item: harness builds through
`opal_setup()` -> new engine, with the old-engine path kept as a reference; add to V1 the baseline
refresh (`update_baseline`), a `Performance rationale:` line and the `performance-accepted` label if
a timing change is deliberate (CLAUDE.md "Fork workflow").

**S-11. Event order at the step boundary is misstated.**
`issue-draft-01:25`, `issue-draft-06:9`, `spec-outline.md:31-32`. They order events "by fraction and
kind (settlement < record < catch < end-of-step)". CONFIG-SPEC §4.4 and DESIGN §5.2 give that order
only for fractions in [0, 1); at the boundary (`f = 1`, which is where the legacy preset puts
spawning and settlement) the order is movement, ageing, spawning record, then settlement. Taken
literally the draft puts settlement before ageing and the golden test fails. Fix: state both rules
in B1's input description and S0 (end-of-step transitions precede f = 1 records and inflow), and add
a unit test of the event table for the legacy preset (ageing, then spawning at f = 1, then
settlement).

**S-12. `setup$engine` collides with #243's field.**
`issue-draft-06:13`, `spec-outline.md:25`. #243's `opal_setup()` object already has `engine`
(`"0.2.0"` in this version, `R/opal-setup.R` doc) and `inputs` (the 0.2.0 lists). Fix: name the new
engine's inputs something else (e.g. `setup$engine_inputs`) and say what `setup$engine` holds after
E5 (a label, `"event_walk"`), so `opal_obj(setup)` dispatches on it; S0 to record it.

**S-13. B1 links to a report that does not exist yet.**
`issue-draft-01:12`. `orchestration/opal-stage-1b/prototypes/engine-loop/report.md` is not on the
branch (only `engine-loop.R`; the P1 files are uncommitted), and `post-stage-1b.sh` posts from the
branch. Decision B1 also asks "P1 decides ..." (line 30). Fix: post B1 after P1's report is
pushed, or drop the link and say P1 is pending; fill in what P1 measured before the user is asked
to decide.

**S-14. "Golden ... identical for every bundled model" overstates what table-derived inputs can give.**
`issue-draft-07:17`, `issue-draft-08:16`, `issue-draft-09:18`. CONFIG-SPEC §8.5: when the engine
inputs come from the tables (no `cfg$legacy` record, which E5 deletes) `opal_baseline` compositions
differ at mean relative 1.4e-6 to 2.6e-6, and `io_yft` Dirichlet-multinomial integer counts differ
by 1 in 15 of 1114 samples. Invariant 4 names the golden Opakapaka test (identical) as the check.
Fix: say "identical for Opakapaka (the golden test) and `wcpo_bet`; for `opal_baseline` and
`io_yft` identical except the listed spec §8.5 exceptions, with a stated tolerance", and decide
whether the record-guarded entries (`values`, `derived`, `weights` in §8.4) must be derived exactly
from tables by E2 (they are hash-guarded today precisely because they were not all derivable).

---

## Nits

* N-1. `proposal.md:103`: "13 new, plus #281" but the table lists 14 (B1-B3, S0, E1-E9, V1); STATUS already notes the miscount; fix the heading and README text.
* N-2. `proposal.md:128` "Critical path ... six sequential PRs, about one a week from February": the dates run S0 from 01-04 to E5 on 03-10 (about 1.6 weeks per PR).
* N-3. Overlapping starts: E3 starts 02-08 before E2's target 02-10, E4 02-17 before E3's 02-19, E7 03-08 before E5's 03-10 (`post-stage-1b.sh:46-53`). Fine if stacked; say so in the issues ("branch from E2's branch").
* N-4. `post-stage-1b.sh:39-53`: issues are created in list order (E8, E9 before E7), so numbers are not in key order; list in key order and give dates by field.
* N-5. #281 gets no dates (consistent with the user's 12-14 request) yet E5 depends on it (`issue-draft-09:25`) and `proposal.md:121` says "parallel from the start"; put its expected window in a comment on #281 or the dependency in its body (needs #243 merged, since #243 owns the `stage_random_effects` message it lifts).
* N-6. E5 omits the 0.2.1-0.2.2 behaviours milestone 1 asked to preserve (`handoff-milestone-1.md`): random-effect start check only for unfitted objects, refits start from configured random effects, `makeadfun_args` restrictions, and the runtime cache (`R/opal-cache.R`, `opal_clear_cache()`, #270). Add as acceptance bullets.
* N-7. E4's list (`issue-draft-08:11`) omits the initial-recruitment term (`lp_init_rec_w`; `opal_data_weights()` sums seven terms including it).
* N-8. #232's "inner state independent of evaluation history" is a property of the engine tape, yet the acceptance is in E5 (`issue-draft-09:19`) while proposal row l says "acceptance criterion of the engine"; put the test in E3's acceptance too.
* N-9. `issue-draft-06:27` "two partition rows built but rejected by setup": setup cannot build them; say "internal builder called directly". E3 has no p > 1 test (see DQ-5).
* N-10. Weak acceptance wording: E6 "within a factor of the fitted q stated in the PR" (`issue-draft-10:19`), E9 "within tolerance" (`issue-draft-13:19`), E12 needs an SS3 reference only present in the sandbox (`issue-draft-12:18`; opal's CI cannot run it: store a vector in `tests/`). E9: no reference for `cubic_spline_monotone` (not an SS3 pattern 27 form); name the algorithm (e.g. monotone cubic Hermite) and test monotonicity.
* N-11. E6/E8 change default-preset numbers, so #248's IO yellowfin vignette and #246's recorded acceptance values (Opakapaka A 1839.63, io_yft A 12240.72) move; list "regenerate vignette caches that show q or default-preset fits" in E6/E8/V1.
* N-12. Spec §5.2 says "stage 4 upgrades a lower `config_format` with a migration function"; E6 introduces a 1b migration. State in E6/S0 that it is a q-specific migration inside 1b and reword §5.2. V1 should also update the sandbox's `check_opal_contract()` (CLAUDE.md) for the development contract label and the `OPAL_REF`/`renv.lock`/`tests.yaml` pins.

### Script (`post-stage-1b.sh`)

Nothing here would fail or post wrongly on a first run in Git Bash: the Stage option `1b` and Kind options `decision`/`work`/`docs` exist (`create-project.sh`); `Todo` exists; labels `decision` and `stage: 1a` come from `create-milestone-1.sh`, and `documentation`/`enhancement` are GitHub defaults. Points to fix:

* S-15 (should-fix). Re-run safety is overstated (`post-stage-1b.sh:9,69-77,80-85`). On a reused issue the script still resets Status to Todo, overwrites Start/Target and `gh issue edit`s the body from the draft, so a re-run after the user has moved cards or edited a decision issue clobbers both. Fix: only set Status, and only edit the body, when the issue was created in this run (or when the body still contains `{{`); keep dates idempotent.
* N-13. `read` loop reads the here-string while `gh` runs inside it; add `< /dev/null` to the `gh` calls in the loop so nothing can consume the list (the same pattern worked in `create-milestone-1.sh`, so low risk).
* N-14. `n=$(gh issue list ...)`/`fid`/`oid` could carry a trailing `\r` under Windows `gh.exe` in Git Bash (the board scripts add `tr -d '\r'` for item ids); an `n` with `\r` would be written into the `sed` replacement and into issue bodies. Add `| tr -d '\r'` to the `n=` assignment.

---

## Design questions (non-blocking; against §2, §5, §6, §7, §8)

* DQ-1 (invariant 5, §8.1 stage 4). B1 option 2 gives new-engine objects a "development contract label" and E5 makes `opal_save()`/`opal_read()` work on them. Stage 4's rebuild path covers v6 fits; what happens to fits saved on the development label when v7 lands (rebuild from the stored configuration, which is what DESIGN §5.7 says a saved model is, or refuse)? Worth one sentence in B1 so 1b-3 fits are not silently stranded.
* DQ-2 (§5.1/D1, App. A "Time", principle 2). B3 option 1 stores a year-season history on the tape for the 0.2.0-shaped report. App. A and §5.7 say history is rebuilt in plain R after the fit ("report large arrays only when asked"). A third option: build the 0.2.0-shaped report fields in one plain-R replay of the stored state at the fitted parameters (the 0.05-0.44 s pass of the milestone 1 prototype), leaving the tape history-free. Compare it with option 1 in B3, and make P1 measure both.
* DQ-3 (§8.2, §8.3, B5). DESIGN places cubic-spline selectivity after April (September-November), though §8.2 lists blue shark, an April-path driver, as needing it. If the blue shark comparison needs splines before the freeze, the DESIGN row, not just E9, is what is wrong; if it does not, E9 spends 1b time on a form only for testing variable slot counts. A toy form in the registry test (E1 already plans a two-slot toy) exercises the slot-count path without the spline maths; confirm the trade.
* DQ-4 (invariants 4, 5, §11). Both new defaults (`index_centring = FALSE`, `length_grid_tails = "accumulate"`) change default-preset numerics before the v7 contract bump. Reasonable while the default preset is unreleased, but invariant 5 also names the numerical-change protocol (CONTRIBUTING.md). State in S0 which steps of the protocol are deferred to stage 4 and that the legacy preset is exact.
* DQ-5 (§7 population structure). E3's acceptance never runs `p > 1`. A cheap guard: a test with two identical partitions (duplicate the group, half the recruitment each) must reproduce the one-partition result, run on the internal builder, so the flat axis is exercised before stage 11.
* DQ-6 (principle 3, invariant 9). `index_centring` is a logical in model-builder terms ("centring" is not fishery vocabulary); consider `index_scale = "mean_prediction" | "vulnerable_biomass"` (strings, self-explaining) per invariant 9's spirit. Also say whether it is per index (`target`) or global.
* DQ-7 (§8.3, §2). E1 depends on S0, but the registry refactor does not need the engine spec; letting E1 run in parallel with S0 (and starting E2 from the S0 draft) would recover two weeks of the January slack, at the cost of S0 landing after E1 starts.

---

## What was checked and found clean

* Coverage against DESIGN §8.1 (event-walk loop E3; partition axis E3; likelihoods by observation event E4; adapter removed E5; golden key test E4), §8.3 (February to mid-March; the dates fit inside it), §9, §11 (Q: plus group E8; spawning fraction carried to stage 7; fishery-term selectivity stage 5), CONFIG-SPEC §9.5 rows `stage_outputs` (E7), `stage_random_effects` for #281, `stage_year_start` (E2, see S-3), §5.12 (uncentred q E6, analytic q moved to stage 8 with a reason that agrees with §5.12 and §8.1 stage 8), §10 Q1-Q6 (Q6 E8; others carried or later), App. A (state, time, transitions, ALK, sdreport cost, biology versions; MCMC logistic slopes is a §11 open question, not 1b).
* Milestone 1's reservations for 1b: form registry (E1), slot counts and per-version vectors (E1, E2, E9), R6 splines (E9), R8 outputs (E7), #281 (existing issue, spec text R1), table-keyed `init_from()` (E5), #232 note (E5), length-grid plus group (E8), the #243 message about fixed or shared q (E6, see S-9), saturating Dirichlet-multinomial (moved out, name reserved), F output options (stage 3), cleanup-backlog items (stay milestone 1; kept dispersion rows noted).
* No overlap with milestone 1's open work beyond the file-level adjacency noted in S-4 and N-11: #243 (setup, registry), #245 (names), #248 (vignette), #288 (touches `R/opal-lifecycle.R`, `opal-mcmc.R`, `opal-object.R`; E5 comes after), cleanup PR (docs and nits), and the post-milestone case-study replication (V1 repeats it on the new engine; V1 should name it as a dependency).
* Dependency graph: no cycles; "Depends on" sections in drafts 04-14 agree with `proposal.md` §5 and the script's dates apart from the edges and overlaps in S-4, S-5, S-6, N-3.
* Factual spot checks that hold: `get_cpue_like()` centring formula (`R/likelihoods.R:89-90`), `get_pla()` renormalises over the grid (`R/selectivity.R:259`), 0.2.0 ADREPORT of four series (`R/dynamics.R:329-332`), `setup_bins_grid_short` exists on #243, `.opal_adapter` at `R/opal-legacy.R:832`, `.opal_legacy_sel_forms`, `.opal_selectivity_forms`, `.opal_form_parameters`, `.opal_quantities` exist where the drafts say, `R/opal-phases.R` and `opal_globals()` exist, the exported functions E5 lists exist, `setup_legacy_recomputed` and the `cfg$legacy` removal are as in spec §8.4, "about nine files read the report" is about right (11 files reference the fields), start rule and bounds in E6 match §5.12, the `{{KEY}}` placeholders used in the drafts are all keys in the script.
* Names are consistent across drafts for `index_centring`, `length_grid_tails`, `config_format`, `stage_outputs`, `stage_year_start`, `opal_obj(setup)`, `opal_from_legacy()`; the one inconsistency is the setup field (S-12).
* Script: `bash` syntax and `gh` usage (label create `--force`; milestone lookup by title and PATCH `due_on`; `gh project field-list` lookups by name with the right option names; `item-add --format json --jq .id`; `--date`; `gh issue create --label "a,b: c"`); `declare -A` and `sed -i` fine in Git Bash; `{{KEY}}` replacement safe under GNU sed BRE; second pass idempotent; reuse by title works; the user's `gh` login has write access to upstream.
