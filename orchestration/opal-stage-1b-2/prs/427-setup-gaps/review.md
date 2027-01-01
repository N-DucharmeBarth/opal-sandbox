# #427: review of `tmp-427-setup-gaps`

Head f90e2b12, base 2085bf64 (`upstream/dev`). The review began on e3131fae;
every finding below was checked against f90e2b12. "Reproduced" means run on
both `dev` and the branch, unless stated otherwise.

**Verdict: no blocking finding.** The point that mattered most, theta = 1
without a word, is closed on both engines, for the verbs' models and for
imports. Findings 1 to 4 should be fixed before the pull request is opened, 5
and 6 need a decision by the project lead.

## Should fix

**1. Bins of a fleet that is left out: 0.2.0 still warns, without an id, and the
new engine says nothing.** `R/opal-setup.R:2013` and `:2275`. Reproduced.
Input: two fleets, 10 cm grid, fleet b in 5 cm bins, `use = FALSE` for b.
`engine = "0.2.0"`: warning, id NA, "LF scheme 2 has observed bins narrower than
the model grid."; `event_walk`: nothing. The issue asks for the same on both
engines, and `notes.md` and `test-engine-messages.R` say the difference is gone.
Fix: muffle this warning for `opal_setup()` whenever the bins check has run,
said or not: it has then looked at every sample. Add this case to
`test-engine-messages.R`.

**2. Composition or index `timing` rows without a target are now called
duplicates.** `R/opal-structure.R:599`. Reproduced; worse than on `dev`.
Input: `cfg$timing$target[cfg$timing$process == "composition"] <- NA`, two fleets.
`dev`: one kind of problem, "No timing for composition of 'a' in year 2001 (and 9
more observation times); add its `timing` row". Branch: one `setup_duplicate`
per year ("2 rows with the same process, target, year, month and season (first:
(composition, NA, 1, 2001))"), and the real problem is hidden behind the
phase. Following the text (removing the "second" rows) leads nowhere.
Fix: leave rows without a target out of the key check, as is done for
`parameters` (`untargeted`).

**3. A fleet with weight 0 is refused for its theta row.**
`R/opal-setup.R:953`. Reproduced. Input: `lambda = 0` for the length
compositions of b, no theta row for b. `dev` sets up and builds (objective
199.09, 12 parameters); branch: `setup_dispersion_missing`. With weight 0 theta
cannot change the fit. The same holds for an unedited import without `log_wf_tau`
and `lambdas$wf = 0`, which runs on `dev` with `event_walk` (59883.67; 0.2.0
itself fails on it). The advice then adds a parameter that only its prior
informs, or, under the legacy preset, that nothing informs.
Fix: ask only for fleets with `lambda` above 0. If refusal is preferred, say so
in CONFIG-SPEC: "the model fits" does not cover it.

**4. "Such a model did not build before either" is not quite true.**
`pr-draft.md`, `notes.md`, the comment in `test-setup-start-messages.R`.
Reproduced; table under "Open question". Unedited, the claim holds. After any edit
of a parameter (B0 times 1.0001) the import built and ran on `dev` with
0.2.0, with theta = 1 and no message. That is the silent error of the
issue, so refusing is right, but the text should say it: "did not build
unchanged; after an edit of its parameters it ran with theta = 1". The NEWS
entry does not mention imports at all; one sentence is needed.

**5. `length_weight_a = 0` where nothing uses it: a 0.2.0 model that runs is
refused.** `R/opal-setup.R:1354`. Reproduced. `io_yft` with `lw_a = 0` runs in
0.2.0 called directly and through `opal_from_legacy()` on `dev`, objective 14920.57 in
each case, the same as with the real value (catch in numbers, fecundity given).
Branch: `setup_parameter_value`. Also refused: a = 1, b = 0 (weight 1 for every
fish), which ran on both engines. The issue asks for the refusal, and such
inputs are unlikely, so this is a **decision**, not an error: keep it, but list
it under "What could go wrong", which now has nothing on point 4.

**6. Fleet and index names that `dev` runs are refused, and the reason given
is not right for them.** `R/opal-structure.R:519`, `:778`. Reproduced.
In a "C" locale session with an unmarked UTF-8 name (what `read.csv()` gives), or a UTF-8 session
with Windows-1252 names, `dev` sets up, builds, fits, saves and reads a model
whose fleets and index are all so named (2, 3 and 4 fleets; objectives
as with ASCII names). It fails for `wcpo_bet` (15 fleets), for pools, and
when all versions are renamed. So the check is useful, but it costs
running models of few fleets, for example `Rscript` on a server with `LANG=C`.
**Decision** for the project lead (the worker lists it as proposed). If kept, the
message should give the way out that keeps the name: read the file with its
encoding (`read.csv(fileEncoding = )`), or run R in a UTF-8 session. "Use
another name" is the more laborious way.

**7. Legacy preset: the printed calls estimate theta with no prior, and the
text does not say so.** `R/opal-setup.R:989`. Reproduced. The calls work. But
`weights()` adds the row with prior "none", so the repaired fleet has a free
theta without a prior beside fleets whose theta is fixed (0.1 in
`opakapaka`) and carry a lognormal prior. A user who had fixed theta gets another
model than before. Fix: "Add the row, estimated from 1 without a prior, with
..."; and "(fix it with estimate = FALSE)" as in the PR text.

**8. Tests that do not notice a mistake** (list below): add a case where 0.2.0's
warning must *not* be muffled or, after finding 1, must be; movement rows of
different steps; the remove call for `weight_comp_theta`; rounding of bin widths.

## Nits

- `R/config-likelihood.R:9-13`: the new constant was put between the comment "The
  components and, for each, ..." and the list it describes. Move it up or down.
- `version = ""` (a hand-made CSV with empty cells) on every row without a version ran on
  `event_walk` on `dev` and failed on 0.2.0; now `setup_reference` on both, one
  problem per parameter. The text shows nothing where "" stands. Say `version
  must be NA, not ""` in that case.
- One row with both a version and no target gives two problems. Acceptable: two
  cells are wrong.
- The calls are joined by " and then " inside one sentence, so the line cannot
  be copied whole. `setup_dm_integerization` prints one call per line; the same
  form here would be easier to use.
- Mixed distributions: with a Dirichlet-multinomial and a Dirichlet the calls
  now keep both, and the second problem (`setup_likelihood`) follows at the next
  run. Right, but two rounds.
- The multinomial call removes every theta row with its start values, bounds
  and priors, also those of fleets that had one. "For every fleet" does not say
  this. Add "(this removes their theta rows)".
- `log_wf_tau` or `log_lf_tau` given in the 0.2.0 *data* list (0.2.0 runs this)
  is dropped by `opal_from_legacy()` without a word. An older fault. The new
  error is a clear improvement; "the parameter list has no log_wf_tau" is true.
- `test-opal-setup-fuzz.R`, `narrow_bins`: the expected id is
  `setup_parameter_value` (biology at length no longer fits the grid), so the
  edit never tests narrow bins on `opakapaka`.
- `test-setup-start-messages.R:1078`: the empty line between two tests is gone.
- "bytes"-encoded names still end in a plain R error, as on `dev`.

## Open question: imports without `log_lf_tau` / `log_wf_tau`

Opakapaka with length and weight compositions, no priors in the data; the
objective at the start, or why there is none. Lengths and weights gave the same
pattern, for switch 2 and switch 3.

| Input | 0.2.0 directly (`opal_model`, `opal_obj(data)`) | Import on `dev`, unedited | Import on `dev`, B0 edited | Branch |
|---|---|---|---|---|
| tau in the parameters | runs | runs, both engines | runs | runs |
| no tau, compositions fitted | "object 'log_lf_tau' (or 'log_wf_tau') not found" | setup passes, build fails on both engines | 0.2.0 **runs with theta = 1**; new engine fails | refused |
| no tau, `removal_switch_f` 1 for all | runs | runs | runs | runs |
| no tau, `wf_switch` 0 | runs | runs | runs | runs |
| no tau, `lambdas$wf` 0 | "not found" | 0.2.0 fails; new engine runs | runs | refused (finding 3) |
| tau in the data list | runs, with that tau | build fails on both engines | 0.2.0 runs with theta = 1, not the given one | refused |

With theta = e in the source, switch 2, the edited import without the length tau
gave 60921.60 where the model with it gives 59859.11.

So 0.2.0 has no default for theta: no such model runs there unless its
compositions are left out, or tau stands in the data. Recommendation: **an
error**, as the branch now does. Silence gave a wrong fit after an edit; a message would describe a
model that cannot be built. Nothing that 0.2.0 runs through an import is lost.
The worker's claim holds for unedited imports, with the two exceptions in
findings 3 and 4.

The #369 tests: they relied on inputs that 0.2.0 cannot run, `opakapaka` with weight
data added but no `log_wf_tau`. They only called `opal_setup()`, or built after the printed calls had
added the row. Giving the source a fixed `log_wf_tau`
(`test-spec-369-dm-rounding.R:307`) repairs the input and leaves every
assertion as it was. In `test-setup-start-messages.R` the refusal and
its text are asserted, then the whole way out as before. Not loosened.

## Checked and found clean

- **Same results.** Own sample at the new head, both engines: 142 runs with
  seasons, `dt` 1, 0.5 and 0.25, year start 1 and 10, monthly catch, pulses,
  movement and continuous catch; 84 of the four bundled imports (also as plain
  data frames, saved and read, through `init_from()`, each distribution and
  switch); 440 of random verbs and shuffled tables. Of these 564 are accepted
  by both, all with identical data, inputs and configuration (without `readr`'s
  attributes). Newly refused: only a catch pulse written twice with shares 0.5 and
  0.5, which no engine runs yet.
- **Printed calls**, run as printed: one, two, all or 13 of 14 fleets missing; a fleet
  not used; shared labels; quotes, backslash, accents; weights; both types at
  once; legacy preset on both engines. Other fleets' theta rows, sizes, weights,
  bounds, priors and start values are unchanged. The call for rows without a
  target removes only those; then the next message's calls set the model up.
- **Narrow bins**: right fleets for lengths and weights, one narrow bin among
  wide ones, 9.95 of 10 cm; silent for wider bins and for weight bins that are the
  converted grid. Text the same on both engines. Direct calls of
  `prep_lf_data()` and `prep_wf_data()` are untouched and warn as before.
- **Duplicated timing**: index, composition and catch at once give one problem
  each; pulses at different fractions, split rows and steps pass.
- Tibbles pass; accents marked as UTF-8 or Latin-1 pass, also in "C".
- **Merge** with 103bd2cf: no conflict. On the merge, eleven files (gaps, setup,
  structure, legacy, start messages, engine messages, informing checks,
  catalogue, gate, #369, fuzz) pass without a failure.
- CONFIG-SPEC's rows and texts match the code, apart from finding 3.

## Mistakes on purpose

31 changes, one at a time, each installed and run. The first 22 were made on
e3131fae in code that has not changed since (except the import exemption and
the choice of `target`); they were run with the gap tests and, if not noticed, with
`test-opal-setup.R`, `-structure`, `-engine-messages` and `-informing-checks`. The last 9 are
in the new advice at f90e2b12, run with the gap tests, then the
start messages. The fuzz file was not run on them.

Noticed, 20: index terms without target ignored; index key without month and season;
import exemption for all; positive check for a only; rows with a version still
"sound"; catch key without fraction, without step; weight widths from the length edges; use and
calendar filter dropped; versions' names unchecked; fleets left out
still named; Dirichlet left out; name reported once per column; theta rows matched by
any parameter; source sentence for every import; import exemption back; legacy
call dropped; legacy call without target; target omitted when all of one
distribution; wrong name of the weight source.

Not noticed, 11:
- 0.2.0's narrow warning muffled always, also when nothing was said; and
  muffled for lengths only (finding 1).
- Movement key without the step: rows for steps 2 and 4 would be duplicates.
- Narrow compared with the narrowest instead of the widest overlapped model bin
  (matters for weights only).
- No tolerance for rounding of bin widths.
- `target` left out when the missing fleets are all those *used*: the call would
  then also write a fleet with `use = FALSE` (one mistake each in the old and the new form
  of the code).
- The remove call for a row without a target, for `weight_comp_theta`.
- The legacy call printed under the default preset too (harmless, but wordy).
- Two that change nothing that can be seen: catch key without the year (the step
  differs anyway), and widths looked up for split bins only (a narrow bin is
  always split).

## Second round (f90e2b12..2650f01)

**Verdict: no blocking finding; not ready for Gemini yet.** Findings 1, 2 and 4
to 8 are solved as ruled. Finding 3 (weight 0) is accepted as ruled, but its reason,
"theta cannot matter at weight 0", does not hold in two places (A and B). Fix those
two and the tests of C first; they are small. All below is reproduced at 2650f01.

### Should fix

**A. New engine: a model with a weight-0 fleet and no theta row cannot be
simulated from, and setup says nothing.** `R/engine-likelihood.R:314`
(`.opal_composition_theta()` gives NULL when `dispersion` is NA) and `:302` (only the
fit skips records of weight 0). Input: `engine_config()`, `lambda = 0` for fleet b, its
`length_comp_theta` row removed, `opal_setup(cfg, "event_walk")`,
`opal_rtmb(opal_build(opal_obj(setup)))$simulate()`: "no positive probabilities"
for each of 12 seeds. With the row there (estimated or fixed) it simulates. With the
Dirichlet and weights: "replacement has length zero". The import of B stops too.
ENGINE-SPEC (R52 and the 2026-12-24 decision) says every model can be simulated,
and that data of weight 0 are simulated with a warning. `dev` stops the same way;
f90e2b12 refused the configuration.
On 0.2.0 the simulation runs, with theta = 1 for that fleet: the drawn lengths differ
from those with theta 50. So "That does not matter at weight 0" is not right
there either.
Fix, one of (a decision by the project lead):
(a) ask for the theta row at weight 0 too, as at f90e2b12, with the reason in
the text ("not used in the fit at weight 0, but simulated data need it"). This is
the simplest: it also solves B, and the message `setup_dispersion_weight_zero`
is not needed;
(b) keep accepting, use theta = 1 for such records in `.opal_composition_theta()`,
give the message on both engines and name simulation in it.

**B. 0.2.0: an unedited import with weight 0 and no `log_wf_tau` passes setup,
is told that theta is held at 1, and then does not build.**
`R/opal-setup.R:958` and `:997`. Input: `dm_legacy(weight = TRUE)`,
`data$lambdas <- list(wf = rep(0, n_fishery))`, `log_wf_tau` removed from parameters
and map, `opal_from_legacy()`, `opal_setup()`: accepted, with
`setup_dispersion_weight_zero`; `opal_build()`: "object 'log_wf_tau' not found". The same
with an edited composition count; with B0 edited it runs. Without `log_lf_tau`:
"Prior name and parameter index disagree in prior 3" (that source has a prior on it).
`dev` fails the same way, but this is the unclear error that #427 removes, now
after a message that says all is well; f90e2b12 refused it clearly. The PR text ("a fleet
with weight 0 needs no theta row") is wrong for it.
Fix: with (a) above nothing more. With (b), on 0.2.0 keep refusing when the
import's list lacks the parameter (`.opal_setup_source_lacks()` is not ""); the
printed `weights()` call makes the model build.

**C. Four mistakes in the new weight-0 code pass the gap tests**
(`test-opal-setup-gaps.R`, "a fleet with weight 0 needs no theta row"; only
this file was run on them). The first would open the gap of #427 again:
- one fleet of weight 0 excuses all fleets of the component, also a fleet
  of weight 1 without a row;
- the message is given although the theta row is there;
- the message looks at lengths only;
- weight compositions of weight 0 are still refused.

Fix: in that test add a case with b at 0 and both rows removed (refused, naming only
'a'), one with b at 0 and its row kept (nothing said), and one with weight
compositions. With (a) most of this falls away.

### Nits

- "which removes every theta row" (`R/opal-setup.R:971`) is not always true:
  `weights()` keeps rows of fleets without a likelihood row (the three-fleet import
  keeps 'fleet_2'). The model sets up all the same. "removes their theta rows" is right.
- NEWS does not name `setup_dispersion_weight_zero`, nor that weight 0 is excused.
- A catch timing row without a target: putting it back into the key check is not
  noticed by a test (index and composition are).

### The six questions

1. **Findings 1 to 8**, run again with the inputs of the first round:
   1 neither engine speaks of a fleet with `use = FALSE`, and both still speak for the
   other fleet and at weight 0; 2 one `setup_timing_missing`, no duplicate; 3 accepted,
   see A and B; 4 PR text and NEWS corrected; 5 and 6 still refused, listed in the PR
   text, and the name message says what to do; 7 said; 8 see 5 below.
2. **The message** names the right fleets, never a false or missing one, in 15
   settings: kept rows, one, two or all fleets at 0, mixed weights, `use = FALSE`
   (alone and beside another), multinomial, Dirichlet, -0, 1e-300 and NA (both
   refused), weight type, both types. A fleet without samples was not run
   (the check goes through the same function as the refusal).
   **Raising the weight on `event_walk`** is refused every way tried:
   `opal_update(lambdas = )` (also NULL) and `(data = )`; `opal_grid()` does not
   work on such objects; an object whose `config` was changed by hand is refused at
   build; changing `config` inside the setup object has no effect. Only replacing
   `engine_inputs` by those of another model gets through, which is a different model.
   On 0.2.0 `opal_update()` (lambdas or data) and `opal_grid()` do raise it, as the
   message says. A new `opal_setup()` with the weight above 0 stops with
   `setup_dispersion_missing` on both engines.
3. **Printed calls** run as printed on both presets (one, several, all, 13 of 14
   fleets, one left out, accents, weights, both types, shared labels): each
   sets the model up and changes no other row. Where fleets have different
   distributions, 0.2.0 then stops for that reason, as before. "Estimated from 1 without
   a prior" is printed under the legacy preset only, and true each time there (init 1,
   estimated, prior "none"); under the default preset the row has its lognormal prior.
4. **Muffling**: nothing fitted goes unsaid. Whenever 0.2.0's preparation gave the raw
   warning for a fitted fleet, `setup_bins_narrow` came too: four bundled imports,
   also with edited length-weight values or counts; weight bins inside, across and
   beyond the grid; weight-at-age models; split length bins. Weight samples are
   skipped by the check only when no single length-weight version applies, and setup
   stops for those cases anyway.
5. **Mistakes**: the nine with an effect that went unnoticed: six were made again as
   they were, two (of the choice of `target`) as the one form the code now
   has, and "muffle always" is now the ruling, so its opposite was made. All
   are noticed now. Of eight more, three are noticed (unfitted fleets named in the
   narrow-bin message; the weight-0 message on both engines; unfitted fleets named
   in it) and five are not (the four of C and the catch timing row).
6. **PR text and NEWS** match the code apart from B and the NEWS nit. CONFIG-SPEC
   has the new id and texts; its "which does not matter at that weight" falls under A.

Not repeated: whole suite, `R CMD check`, comparison of base and branch, merge.

## Third look (16c495c2..946fb70c)

**Verdict: ready for Gemini.** A, B and C are solved as ruled; only nits are left.

- **A and B** now stop at setup with `setup_dispersion_missing`, on both engines
  (B for `log_wf_tau` and for `log_lf_tau`). The message names the fleets of weight 0
  and says why they need theta.
- **Printed calls**, run as printed, 80 runs: both presets and engines, lengths
  and weights, Dirichlet (made-up lengths only) and Dirichlet-multinomial; weight 0
  only, weight 1 only, 1 and 0, 0 and 0.5, each with one or both rows missing; the
  unedited imports of B. Every repaired model sets up without a warning, builds and
  simulates. All weights and all other parameter rows stay as they were. Rows of weight 0
  are fixed, the others estimated. The multinomial call sets every model up too.
- **No unidentified estimate comes from weight 0.** Two zero gradients of an estimated theta were seen,
  neither from the new code: under the default preset, a weight-0 fleet's row that was
  there already and that the user left estimated (the calls do not touch it; it
  keeps its prior); and 'fleet_3' of the `dm_legacy()` test import at weight 1,
  whose samples round to about one fish, which says nothing about theta
  (`setup_dm_integerization` names the fleet).
- **Mistakes on purpose**, six, gap tests only. Noticed, five: one weight-0
  fleet excuses all; weight-0 fleets excused; weight-0 text for a fleet that has its
  row; weights matched by position; weight-0 rows estimated under the legacy preset.
  Not noticed: weight-0 fleets excused for weight compositions only.
- **Texts and PR draft** are true, apart from the first two nits.

### Nits (none need hold up Gemini)

- PR draft, "What could go wrong", second point: an import without `log_lf_tau` or
  `log_wf_tau` failed at `opal_build()`, not at `opal_obj()` (run on `dev`, `log_wf_tau`).
- Several fleets of weight 0: "'a' and 'b' are of weight 0: ... so the row is added
  fixed. It can be estimated once the fleet has a weight" should be plural.
- CONFIG-SPEC's text of `setup_dispersion_missing` lacks the form "that of 'a'
  estimated from 1 ..." that the legacy preset prints for mixed weights.
- One case with weight compositions of weight 0 in the gap tests would catch the
  mistake above.

## Fourth look: the fixes after Gemini (946fb70c..a8783979)

**Verdict: no blocking finding; four small should-fix points before the pull request.**
Three of them come from the fixes themselves (F1, F2, F4: findings 6 and 1). All is
reproduced at a8783979; "dev" is e0d3c1b2.

### Gemini's findings

| | State |
| --- | --- |
| 1 names and encodings | Fixed for one mark throughout; new fault F2 |
| 2 weight 0, 3 orphan theta rows, 4 tolerance | Fixed; 3 has an effect to state (F3) |
| 5 reported twice | Fixed |
| 6 pooled bins | Fixed for the new engine; wrong on 0.2.0 (F1), false at open ends (nit), an extra report (F4) |
| 7a, 9, 10, 11, 12, design 3 | Fixed |
| 8, 7b, design 1 and 2 | Not done, as ruled |

### Should fix

**F1. 0.2.0, default preset: narrow bins that are fitted now go unsaid.**
`R/opal-setup.R`, `.opal_setup_bins_are_narrow()`, last argument of
`.opal_engine_scheme()`. 0.2.0 ignores `min_size` and `max_size` for samples that are
not on the model's own bins, under every preset; the new code assumes that only for the
legacy preset. Input: bins 0-5-10-20-...-60 on a 10 cm grid, `min_size = 10`,
`engine = "0.2.0"`: nothing is said, but the engine's data keep 7 bins, 0-5 and
5-10 among them, and the objective is the same with and without `min_size`
(294.08195). 0.2.0's own warning is given and muffled; `dev` passed it on. The new
engine does pool (291.30 against 108.24). The gap test "bins are narrow as the
model fits them" asserts the wrong result for 0.2.0.
Fix: pass the engine to the check and use the legacy rule when it is "0.2.0" or the
preset is legacy; in the test, expect TRUE on 0.2.0 for those cases.

**F2. "C" locale: a sound configuration whose names are marked Latin-1 in one table
and UTF-8 in another is newly refused.** `R/opal-structure.R`, `.opal_mark_utf8()`,
`if (.opal_session_ascii_only()) return(x)`. Input: `engine_config()`, fleet 'a' renamed
"café", UTF-8 everywhere but Latin-1 in one table, `Sys.setlocale("LC_ALL", "C")`:
Latin-1 in `parameters`: `setup_reference`, "row (..., caf<e9>, ...) refers to ..."; in `timing` or `data`:
`setup_timing_missing`; in `likelihood`: a plain R error, "missing value where
TRUE/FALSE needed". `dev` and 946fb70c run all four on both engines, since the marking
made them one. One mark throughout still works, as does everything in a UTF-8 session.
Not run on Windows, where the same code is used.
Fix: in such a session leave only the *unmarked* text alone, and convert text marked
Latin-1 as before. Add the mixed case to the test.

**F3. `weights(cfg, <component>, distribution = "multinomial")` on an import now
changes the objective; the PR text says no output changes.** `R/opal-verbs.R`,
the removal of orphan rows. Under the legacy preset the prior of each theta row counts, fixed
or not, so each removed row takes its constant with it: io_yft 14886.447 on `dev`,
14875.073 now (5 rows); opakapaka 67660.923, now 67658.648 (1 row). Estimates cannot
move, but the objective no longer compares with an earlier run. The change is right
(the fitted fleets' rows already went the same way). Fix: say it in NEWS and under
"Numerical impact".

**F4. A `max_size` at or beyond the end of the grid is reported twice, the second time as
an unclear error.** Input: `max_size = 100` or 1e6 on the grid 10-100; also weights
with weight-bin settings. After the right `setup_likelihood` comes "A later check of this
phase could not run (NA/NaN argument); fix the problems above first." `dev` gives
only the first. Same cause as the crash with `tails = NA`: the check runs on options
already found invalid. Fix: skip the narrow-bin check when the options check of this phase
found a problem; the filter on `tails` is then not needed either.

### Nits

- `tails = "accumulate"` (the default): an end bin that does not reach the end of the
  grid is called narrow although the engine extends it: last bin 50-55 on a grid to 100
  is fitted as 50-100, first bin 25-30 as 0-30. `lower[1L] <- min(lower[1L], model[1L])`, and
  the same at the top. (3 of 70 random models; the other 67 agree with the engine's own
  bins. `dev`'s warning on 0.2.0 did the same.)
- An extra `timing` row that names an unknown fleet or index ('zz', or "") beside
  sound rows is still accepted without a word, as on `dev`; the NA row is now refused.
- `fuzz_max_problems`: the comment on fecundity and maturity above `narrow_bins = 1L` is out of date.
- Text marked "bytes" or invalid in an option column (`timing$origin`,
  a sex group) still ends in a plain R error, as on `dev`.

### Can the new code be simpler?

Yes, in four places; none changes a result:
- `.opal_check_names_text()`: base R's `validEnc()` covers unmarked and UTF-8 text, so
  `bad` is `enc == "bytes" | !validEnc(x) | (enc == "unknown" & wide & ascii_only)`,
  without `iconv()` (whose result differs by platform) and `unread`. Same names
  found for eight kinds of text in the "C" locale and in UTF-8.
- `.opal_setup_bins_are_narrow()` calls `.opal_engine_scheme()` for `first`, `last` and
  `none` only, and builds a rebinning matrix that it throws away. Those lines of the
  engine function as one small function of their own, used by both, would read better.
- `.opal_row_key()`: `[seq_along(extra)]` does nothing.
- `weights()`: `.opal_likelihood_components[[component]]$parameters` gives the parameter
  that is put together there with `paste0(sub(...))`.

### Tests with the fixes reverted

22 changes, one at a time (mostly one fix undone each), run with the gap tests; the
three that passed also with `test-informing-checks.R` and `test-opal-structure.R`.
Noticed, 19. The guard against `tails = NA` is noticed by the fuzz file.
Not noticed, 2 (the fuzz file was not run on them):
- the early return for a sample with no bin in the size range under
  `"truncate"` (`isTRUE(kept$none)`), without which the check cannot run;
- orphan theta rows removed whatever their `group`.

No test was loosened. The fuzz file is stricter: ids by model and edit, and it still
checks that every edit applies to some model. One test expects the wrong thing (F1).

### What was run

- 666 configurations on `dev` and here, both engines (seasons, imports, saved and
  read, data frames, `init_from()`, random verbs and shuffled tables). No sound one is newly
  refused; the one refused with another id is a catch pulse written twice, as ruled. All data
  equal except after `weights(..., distribution = "multinomial")` for a whole component
  (F3; 16 runs). New messages: only `setup_bins_narrow`.
- 23 values of `min_size`, `max_size`, `tails` for lengths (both presets) and weights (with
  and without the weight-bin settings), and wrong grid settings, against `dev`.
- 70 random bins, limits and tails: message against the engine's own scheme.
- Names: seven marks, as fleet, index, pool and version, on two- and three-fleet
  models, in UTF-8 and in "C", against `dev` and (in "C") 946fb70c. No Windows.
- The printed theta calls again: 80 runs of the third look, and those of the first
  round; all set up, build and simulate.
- Cost of the new checks: 0.15 s of 7.7 s of setup for opal_baseline, 0.03 s of 1.3 s for io_yft.
- `test-opal-setup-fuzz.R`, `-gaps`, `test-informing-checks.R`, `test-opal-structure.R`: pass.
- Not repeated: whole suite, `R CMD check`.

## Fifth look (69b6ead4..eeb3c4e0)

**Verdict: ready; no finding.** Only this difference was checked, on Linux.

- **F1** 0.2.0 now names the narrow bins that it fits in spite of `min_size` (both
  presets); the new engine, which pools them under the default preset, says nothing there.
- **F2** The four Latin-1/UTF-8 mixtures set up and build in "C" on both engines, with
  the objectives of a UTF-8 session. **F4** One report, and all option values of the fourth look and
  the wrong grid settings answer as on `dev`.
- **Narrow bins** 70 random models, both engines and presets (280 setups): the message
  agrees with the engine's own rebinning matrix each time (208 narrow, 72 not), end bins
  included. The same comparison finds disagreements at a8783979.
- **`.opal_engine_scheme()`** 20,000 random inputs: identical results before and after.
- **`validEnc()`** 20,000 random names with four marks: the same reports in UTF-8 and "C".
- `test-opal-setup-gaps.R` passes (476 checks). No other test file was run.
