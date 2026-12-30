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
