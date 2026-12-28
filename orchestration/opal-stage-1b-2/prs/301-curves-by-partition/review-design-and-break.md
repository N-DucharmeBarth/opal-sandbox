# Design and breaking review: curves by partition (#301)

Head 5d734b1c against base 96d9bf53. Report only: nothing changed, committed or pushed.
I did not read the other review. Scripts and outputs are in
`/tmp/claude-0/s/001378285473/scratchpad/design-check/rev/` (list at the end).
Library of the head: my own install
(`/tmp/claude-0/s/001378285473/scratchpad/design-check/libp`), base `/opt/lib96d9`.

## Verdict

No blocking finding. The numbers are right for partitions that differ, today's models
are unchanged, and the shape carries sexes x areas x morphs with a fleet per area
without a rewrite. Four things should be fixed, all small, all about tables that the
engine reads without complaint although they are wrong or empty.

## What I checked and how

| Question | Route | Result |
|---|---|---|
| Numbers for partitions that differ | The engine by partition that I wrote for prototype 01 on the code before this change (library `/opt/lib301merge`, 001a894f), on five models written with the verbs: 2, 4 and 12 partitions; growth, M and selectivity at length by sex or morph; versions that change over the steps for some partitions only and never for partition 1 (M of males from step 6, selectivity of the small morph from step 8, its growth in steps 10 and 11); initial F for two fleets | Numbers, spawning output, index, catch, harvest rate: identical. Objective terms within 1.3e-16, expected proportions within 8.3e-17. Gradient against central differences within 1.1e-8 |
| Samples of a sex, weight samples | My own prediction from the numbers of the walk, partition by partition, with my own overlap of each length bin in weight (a = 1e-5, b = 3 for females; a = 2.3e-5, b = 2.9 for males; sample bins 0.3, 1, 2.5, 5, 9 kg, so no edge of one meets the other) | All 48 samples within 1.4e-8 (the constant added to proportions), both `tails` |
| Today's models | Base against head: Opakapaka, io_yft and opal_baseline, both presets: objective, gradient, both again at moved parameters, the report's terms, nine results of the walk, all expected proportions | `identical()` in all 42 comparisons |
| Sexes x areas x morphs | 12 partitions (2 x 2 x 3) written with `partition()`; the engine stops on "several areas", as it should. Then by hand what stage 11b would write: area only in the sets of `selectivity`, fleet a with a row for the north, fleet b with two rows (by sex) for the south | Each fleet takes its catch from its area alone; every partition's numbers follow my own steps (M and its own fleet) within 1e-10; samples within 1.1e-8 of my own route; gradient against differences within 5.5e-9; no parameter with a gradient of 0 |
| Another removal function | One written by partition (loops over the columns), passed as `removal =` | Sees `[age, partition]` and zero columns for partitions not fished; same numbers to 2.2e-16. The package has one catch method, so "both removal methods" is this and prototype 05 |
| Simulation and residuals | 2000 simulated data sets of the sexed model; `.opal_engine_composition_residuals()` | Simulated proportions within 0.021 of the expected ones of each sample's partitions; 228 residuals, all finite |
| Mistakes on purpose | 29 of my own, put into the installed functions one at a time (two more did not apply) | 26 noticed by `test-engine-partitions.R`; the other 3 by one test each in another engine test file. See "should fix" 4 |
| Merge with B1 (643c1c17) | In a throwaway worktree, since removed | Five conflicts in four files (`R/engine-inputs.R`, `R/engine-records.R`, `R/engine-walk.R`, `dev/ENGINE-SPEC.md` twice), all two sides adding text at one place; one of them keeps B1's call of `.opal_engine_one_biology()`, which must go. Resolved by hand it installs and makes a new object |
| Object stored before the change | Made and saved with B1, read with my merge | `opal_read()` warns that the checksum differs and gives the object; `rebuild = TRUE` stops with `opal_engine_inputs_changed` and says how to make a new one. As `notes.md` says |

Timing: tape and gradient times of the three bundled models were the same in base and
head (for example opal_baseline 36.7 against 36.7 to 37.3 ms per gradient), but the other
reviewer was using the machine, so this is rough.

Not run by me: the whole suite; `wcpo_bet`; a weight sample with a relationship that
changes over the steps (the branch has a test for it).

## Should fix

1. **A sample that covers only partitions its fleet does not fish gets equal
   proportions, silently.** `R/engine-likelihood.R`, `.opal_composition_parts()` and what
   follows. Input: four partitions, fleet a without a row for the small morph, one sample
   of fleet a with the set of the small morph. The prediction is 0/0 plus the constant:
   p = 1/9 in each of nine bins, and the objective moves from 912.9 to 917.2 with no
   error. It should stop, like "a composition sample covers no partition". No
   configuration reaches it today; with a fleet per area it is one wrong set away. Ran it.

2. **`selectivity` rows with a wrong set are read as "not fished".**
   `R/engine-checks.R`, `.opal_engine_check_sets()`. Inputs, all on a four-partition
   model: a set that names partition 5, or 0; a row whose `partition_set` is NA; an empty
   set. Each gives a number (916.0, 916.0, 920.6, 920.6 against 912.9) and no error. A set
   number that does not exist does stop, but with "subscript out of bounds". The check
   should stop on partitions outside 1..n, NA and empty sets, for both tables. This matters
   because of the rule in the ruling below: a missing row is legal, so nothing else catches
   a row that is there but points nowhere. Ran it.

3. **A removal or sample that names a number with no row at all stops with an R
   error, not an internal one** ("values must be length 1", "subscript out of bounds",
   "argument is not a matrix"). Input: all rows of selectivity 2 removed; a record with
   `biology` 3; an event with `biology` 2. It stops, so no wrong number, but
   `.opal_engine_check()` should say which table names what. Ran it.

4. **The partition tests change versions over time only where partition 1 changes
   too.** `tests/testthat/test-engine-partitions.R` ("a biology that changes for some
   partitions"). Mistake: in `.opal_engine_number_of()` and
   `.opal_engine_combinations()`, read the versions of partition 1 only to find the
   number of a step. The partition file does not notice either; one test elsewhere does.
   My model K4 (changes for males and the small morph, never for partition 1) is the
   direct case; one more variant of `late` would do it. Ran it.

## Notes

5. `biology$fraction` is not read by the curves: rows of one number with different
   fractions gave the same objective (ran it). It is reserved for stage 5, and "biology
   at the time of the event" is in `not_run`, so nothing is wrong today. When stage 5
   fills it, the keys of the store in `R/engine-curves.R` (lines 192, 223, 241 and
   `same_growth`) must take the fraction; this change added two keys of that kind.

6. A record has one `partition_set`. The joint female and male composition of stage 11a
   (proportions that sum to 1 over both) needs several sets in one record. The parts by
   partition are already there in `.opal_composition_parts()`, so this is an addition to
   the record, not a rewrite. It is listed in `not_run` and stops (ran it).

7. The cap is one factor per removal event: with fleet a's catch too large for the
   north, fleet b in the south took 0.9, 0.15 and 0.11 t of its 100 t (ran it, hand-made
   tables). ENGINE-SPEC lists it as open with "one removal event per area"; with that the
   interface holds, since fleets of different areas share no fish.

8. R44 (ENGINE-SPEC 10.1) lists `sex` and `area` as common columns, and the new rule
   says "the columns of the partition". Morph is missing from R44. See the ruling.

9. `opal_setup()` on a model with sexes reports "Several versions over time (maturity)"
   for versions that differ by sex, not over time. Setup stops before on `stage_sex` in
   most cases; wording only.

10. With one partition, a fleet without a row is not fished and its catch cannot be
    taken: the objective goes to 2e7 through the penalty, with no error (ran it). It
    follows from the rule; see the ruling.

## The decisions and additions

| Decision | Built | Written |
|---|---|---|
| Curves by partition now | Yes: matrices `[age, partition]`, tables by number and set; checked above | DESIGN (invariant and decision row), ENGINE-SPEC R59 |
| A fishery fishes in one area | The rule "no row, not fished" carries it; the engine stops on several areas until 11b; checked by hand with 12 partitions | DESIGN, R59, 13.2 (cap, initial deviations) |
| One curve at length per fishery by default, others on request with a message | One row for set "all" by default, rows by set after `vary()`; the message is text only (CONFIG-SPEC 5.6, 9.4), because setup refuses partitions until 11a | DESIGN, CONFIG-SPEC, R59 |
| Selectivity at age may differ by partition | Yes (`at_age` by set); a fleet at length for some partitions and at age for others stops (ran it, by table) | DESIGN, CONFIG-SPEC 5.6 |
| A sample names its partitions | Yes, from `sex`; unknown sex and joint female and male samples are in `not_run` and stop (ran both) | R60, CONFIG-SPEC |
| Weight samples by each partition's relationship | Yes; right by my own route with bins that do not meet | ENGINE-SPEC section 6 |

Left out in silence: nothing that a configuration can ask for. Catchability by sex,
likelihood rows of a group, fleets with an area, joint samples stop at the engine;
stock-recruit, dispersion and deviations by partition are refused by `vary()`; `sex` in
`indices` or `catch` is refused by setup. What is silent is in "should fix" 1 and 2, and
only hand-made tables reach it.

## Rulings

**"A partition without a row is not fished" (R59):** right as the way to say that a
fleet fishes in one area, and it works for 12 partitions. But it makes a missing row and
a mistake look the same, and NA in both columns means selectivity 1 while no row means
0. So: keep the rule, and bound it. From stage 11b the check should allow a gap only for
partitions outside the fleet's area; until then, since the specification says "the
builder gives every partition a row", the builder (not the engine, whose tests write
gaps by hand) should assert that it did. And fix "should fix" 1 and 2 now.

**Which fish a sample covers (R60):** right. Sex from the sample, area from the fleet's
rows, morphs summed. Joint samples refused rather than split is the right call.

**One set of weight bins for all partitions of a sample:** right. The observed weights
do not say whose they are, so bins, pooling, size range and counts belong to the sample
and only the map from length differs. The numbers agree with my own route for both
`tails`.

**`partition` in public tables:** the rule is right, but name the columns. I would make
them `partition` (the name), `sex`, `area` and `morph`, NA where a model has none, and
add `morph` to R44, so that a model with morphs adds rows and no column either.

## Files

In `/tmp/claude-0/s/001378285473/scratchpad/design-check/rev/`:
`cases.R` (models K1 to K5), `old.R` and `new.R` (prototype engine against the head),
`same.R` (base against head), `break1.R` (samples, weight samples, a fleet on some
partitions, wrong tables), `break2.R` (12 partitions, fleet per area), `break3.R` (what
a configuration can ask), `mut.R`, `mut2.R`, `mut3.R` with `mut.out`, `mut2.out`
(mistakes on purpose), `stored.R` (object stored by B1). My worktree of the head,
`/tmp/claude-0/s/001378285473/scratchpad/design-check/wt-p`, is still registered in the
repository of `/home/user/opal-301p`; the tests of `mut*.R` are read from it.

## Check of the fixes

Head 12973921 against 5d734b1c, for F1, F2, F3, F4 and F8 of `triage.md`. My own install
(`/tmp/claude-0/s/001378285473/scratchpad/design-check/libf`). Report only. All of the
following ran; scripts `break1f.R`, `break2f.R`, `same2.R`, `mutf.R` beside the others.

**All five are fixed, and I found no way past the new checks and no sound model that
they refuse.**

| Fix | What I ran | Result |
|---|---|---|
| F1 | Fleet a on the big morph, a sample of the small morph, also through a copy of the set under another name, through the object builder and through the residuals; in the 12-partition model a sample of the southern fleet that covers the north | Stops each time: "a composition sample covers the partitions ..., none of which its fleet ... fishes" |
| F1, sound | A sample of females where the fleet takes the big morph only; in the 12-partition model samples of one sex of which the fleet's area holds half | Run; within 1.1e-8 of my own prediction |
| F2 | A set with partition 5, 0, -1, 4.5, NA, one partition twice, an empty set; `partition_set` NA or 99 in `selectivity`, `biology`, `composition_records`, `settlement`; no `partition_sets`; the same with one partition | Stops each time with an internal error that names the table |
| F3 | A removal, index record, snapshot accumulator, composition record or event that names a number with no row, or NA; no table `selectivity`; no table `biology`; with one partition, a fleet with no row | Stops each time: "`removals` names `selectivity` 2, which has no row" and the like. The last one gave an objective of 2e7 before |
| F4 | The builder made to drop a row (one function replaced); the five models K1 to K5 and the 12-partition model built as they are | The first stops ("partition 1 has no row of `selectivity` 1"); the others build. The engine still takes hand-made gaps. R59 says that from 11b a gap is right only outside the fleet's area |
| F8 | The three mistakes that the partition tests missed | All three now fail a test of `test-engine-partitions.R` |

Further:

* **Sound models.** Recruits of a step to one morph only; rows of the tables in another
  order and other numbers; samples of a fleet in years without its catch, with one, four
  and twelve partitions, default preset (snapshots) and legacy preset (24 catch-weighted
  accumulators, three of them without a removal, a fleet per area): all run, the catch
  is the data.
* **As ruled, not a finding:** under the legacy preset a sample in a year without the
  fleet's catch runs whatever set it names (R18: the accumulator stays 0), so a wrong set
  there is not seen. The same sample in a year with catch stops.
* **Numbers.** K1 to K5 against my prototype engine as before: identical, terms within
  1.3e-16. Samples of a sex and weight samples within 1.4e-8, both `tails`.
* **Today's models against the base 96d9bf53:** Opakapaka, io_yft, opal_baseline and
  wcpo_bet, both presets: `identical()` in all 56 comparisons (objective, gradient, both at
  moved parameters, terms, walk, expected proportions). wcpo_bet at its bundled
  parameters has too small a stock for its catch (objective 3.8e25 and 1.3e56, penalties);
  equal in both, but a weak comparison. Times equal within the noise of a shared machine.
* **Mistakes on purpose in the new checks:** nine more (any for all in the sample check;
  the checks of empty and NA sets, of index records, initial removals, settlement, the
  builder's cover and the engine's cover of `biology` taken out): each fails a test. One
  did not apply.

Small things, none to hold the change:

* For a set without a name the message of F1 says `the partitions ""`; the partition
  numbers would say more. Hand-made tables only.
* A set written as text (`"2"`, `"4"`) and records without the column `partition_set`
  stop with an R error, not an internal one.

My worktrees are removed from the repository of `/home/user/opal-301p`, which is at
12973921 and clean.
