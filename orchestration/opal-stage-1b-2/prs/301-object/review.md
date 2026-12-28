# Review of `301-object` (part B1 of #301)

2026-12-28. Range 7e3bd0b7..78edb413. "Run" means executed with `/opt/lib301base` (base) and
`/opt/lib301head` (head); everything else was read. Scripts and logs:
`/tmp/claude-0/s/001378285473/scratchpad/r301-or/`. Line numbers are of 78edb413.

**Verdict.** The object, its identity, bounds, tape and gate do what the design says. One regression
with the default engine has to be repaired before the pull request (finding 1).

## Blocking

**1. `opal_compare()` fails on 0.2.0 fits when a model is named `f` or `fn`.** `R/opal-compare.R`
(`.opal_gate("opal_compare", ...)`) and `R/opal-gate.R` (`.opal_gate <- function(fn, ...)`).
The names in `...` are the user's labels of the models. `f =` and `fn =` match the gate's own argument
`fn`, so the fit is taken for the function's name.

| Call (`f` is the packaged Opakapaka fit) | Base | Head |
|---|---|---|
| `opal_compare(a = f, b = f)` | works | works |
| `opal_compare(f = f, g = f)` | works | error "attempt to select more than one element in vectorIndex" |
| `opal_compare(fn = f, g = f)` | works | the same error |

Run (`d.R`). *Remedy:* `.opal_gate("opal_compare", list(...))`; the gate already looks into a plain list. A
test with a model named `f`. The other calls of the gate pass their arguments by position and are safe.

## Should fix

**2. A class of error changes with the default engine.** `R/opal-object.R`, `.opal_runtime_start_check()`.
A failed inner optimisation at the start was `simpleError/error/condition`; it is now
`opal_inner_failed/opal_condition/error/condition`, same text. Run on both libraries with a start value
made to fail (`k.R`). The brief says "with it everything behaves as today", and only `opal_read()` of a v7
object needs the class. The author names it (notes, doubt 1; PR text; CONFIG-SPEC 9.4). *Remedy:* give the
class for v7 only, as `.opal_stored_objective()` does, or have it ruled.

**3. Two setup messages that apply to the new engine are not given with `engine = "event_walk"`, and no
note says so.** Both live in the 0.2.0 adapter, which no longer runs.
* `setup_legacy_random_bounds` (`R/opal-legacy.R:1453`). Run: Opakapaka, `recruitment_deviation` random with bounds
  -3 and 3. `"0.2.0"` says "Bounds of ... are not used"; `"event_walk"` says nothing, and
  `.opal_optimiser_bounds()` drops the same bounds.
* `setup_dm_integerization` (`R/composition-schemes.R:521`). The legacy preset keeps the rounding of
  Dirichlet-multinomial samples on the new engine (R56). Read from the code: only the adapter gives the message.
  With the default set to `"event_walk"`, the tests of this message in `test-setup-start-messages.R` that
  use an import find none. For the default preset its absence is right.

Neither is in section 7 of the design, in "Not done, by part" or in CONFIG-SPEC 9.4 / 9.5, whose rows still
read as if they were always given. *Remedy:* give them here or list them for part D, and say in the two rows which
engine they belong to until then.

**4. No test notices that the new tape ignores `makeadfun_args`.** Run: with `x$makeadfun_args` taken out of
`.opal_make_tape_v7()`, all of `object-v7`, `opal-gate` and `spec-301-*` pass, but for the tests of the
printed line that I had removed in the same copy. The code itself is right (`inner.method = "BFGS"` arrives in
the runtime). `test-object-v7.R:142` checks only the identity. *Remedy:* one line that reads
`opal_rtmb(y)$env$inner.method`. The same copy had also lost the call of `.opal_normalize_bounds()` in `.opal_build()` for
v7 ("an error if the bounds are not those of the tape's elements"), which no test noticed either: test
an object whose bounds have another order.

**5. Comments that this branch made false.**
* `R/opal-legacy.R:1089` (`.opal_adapter_limits()`): "Goes with #301, when opal_obj() uses the new engine". It goes
  with #309, as the texts changed elsewhere say.
* `R/engine-inputs.R:14`: "but does not store them before #301".
* `R/engine-walk.R:348` (`.opal_engine_object()`): "For the tests until opal_obj() builds the new engine (#301)";
  `opal_obj()` now uses this function. If #417 makes this file awkward, do it after that merge.
* `R/opal-legacy.R:1095`: under the legacy preset "on the new engine ... a missing [weight] grid stays the adapter's
  error". With `"event_walk"` no adapter runs: `opal_baseline` without the `weight_bin_*` settings is `opal_setup_bins`
  on `"0.2.0"` and is set up and built on `"event_walk"` (run). The model is probably fine; the text is not, and the
  wider rule should be stated in CONFIG-SPEC.
* `R/engine-inputs.R:277` and `:584`, `R/engine-walk.R:352`, ENGINE-SPEC 3.3 (`.opal_engine_one_biology()`, "from #301 on")
  and R23 (both spawning messages "from #301 on"): not true after B1, true after D. The notes say that D does it;
  the specification should name the part or the pull request, or a reader takes it as done.

## Nits

6. `validate_opal_obj()` on a v7 object whose tables were edited says "Model state was modified directly; use
   opal_update()." (run: `x$config$settings` changed). `opal_update()` refuses exactly that. Likewise the message of a
   start that is not finite names `init_from()`, and `setup_bias_adjustment` names `opal_fit()` and
   `opal_bias_adjust()`, all refused now. Design section 7 leaves such texts to D; these three are not in the notes' list.
7. `read_opal_fit()` of a v7 file says "validate_opal_fit() is only for objects of the engine of opal 0.2.0 ... To use
   validate_opal_fit(), set the model up with engine = "0.2.0"" (run). The user did not call that function, and a
   0.2.0 setup does not help either: these functions want the old class `opal_fit`. For the "never" rows of the
   old class the advice should be `opal_read()`.
8. The refusal of `opal_update(data = )` reads "In the configuration, make the configuration again with opal_config()".
9. `x$configuration$outputs_id` is written and never compared: a changed `x$config$outputs` or `outputs_id` passes
   `validate_opal_obj()` (run). Right for the identity (R5), but say that the check comes with #303.
10. The signature does not cover the flags `counts` and `weighted` of `.opal_composition_likelihoods` (run: changing
    either leaves it the same). They decide simulated data, residuals and warnings, not the objective, so
    ENGINE-SPEC R5 ("the code that the objective uses") holds.
11. `opal_clear_cache()` leaves `.opal_hash_state` with up to four large elements (two `opal_baseline` objects: about
    70 MB by the sizes in the notes).
12. Reading with `rebuild = TRUE` a v7 file from another version of the engine gives the checksum warning three times
    (run). I did not compare with a v6 file.
13. With no argument given, `get_par_table()` now names `obj` as missing instead of `parameters`, and `init_from(1)`
    names `fit` instead of saying that `cfg` is no configuration (run). Harmless; a consequence of the gate being first.

## The points of the brief

1. **Specification.** Every item of row B1 is there. The changed texts of R2, R3, R5, R6, section 2, 3.3 and
   CONFIG-SPEC 5.2, 5.12a, 6 and 9.4 say what the code does, except findings 3 and 5. The help matches the code.
2. **Correctness.** Run and held:
   * Bounds, start and gradient at the start equal 0.2.0's by parameter, for Opakapaka with random deviations (52
     values), `io_yft` (310) and `opal_baseline` (294); objectives equal to 2e-15, for `wcpo_bet` to 7e-16.
   * A model with random effects is built, saved, read and rebuilt; another signature is a warning.
   * A model with nothing estimated can be built.
   * The signature is the same in the C locale and with `keep.source`.
   * Changed tables are found by the identity; `legacy`, `outputs` and phases are outside it.
   * `phases` with an unknown name is refused; `do.call()` and abbreviated argument names do not pass the
     refusals of `opal_update()`.
   * R9: the tape takes the stored constants whatever its map (read; the author's test derives the prior by hand).
   * Opal at the base refuses a v7 file: "Invalid or unsupported opal_obj schema."
3. **Gate.** All exports outside the table were called with a v7 object: each asks for another kind of argument, and
   none reads the object as a model. The table and the calls agree. Grid functions given the object itself say
   "Supply an opal_grid", as they should.
4. **Default engine.** Identical on both libraries for Opakapaka and `io_yft`: messages with classes, setup, object,
   `print()` of the setup. For Opakapaka also objective, gradient, report, a whole fit, its identity and that of an
   update, and the saved built object without its `provenance`; the base reads head's file. Of 34 deliberate wrong calls 31
   give the same class, text and call; two of the other three are in nit 13, and `get_bounds()` without an argument
   differs only in R's own class of the missing argument. Different: findings 1 and 2, the texts the PR names, and nit 13.
5. **Tests.** The files from the specification are unchanged but for tests left out, which the notes list. Expected values
   are arithmetic or come from RTMB. The three changed texts in `test-engine-inputs.R` are justified: the design asks
   for them, and the test now follows the advice they give. Gap: finding 4.
   With the default switched to `"event_walk"` in a copy, `opal-setup`, `opal-setup-fuzz`, `setup-start-messages`,
   `config-*`, `spec-348`, `spec-379` and `bias-adjustment-config` fail only where they read 0.2.0's inputs, call a refused
   function, or miss a message of the adapter (finding 3). In these tests no error for a wrong configuration was lost.
6. **Readability.** Good: short functions, one table for the gate, one reader of `$data`, shared construction and build.
   `.opal_code_names()` is the hardest piece; its test against codetools makes up for it.
7. **Notes and PR text.** True where checked, except: "Four things a user can see differ" (finding 1 is a fifth; nit 13),
   and "Not done, by part" lacks finding 3. Notes: "23 other files" are 24, with two more where only a comment changed.

## Extended tests (`OPAL_EXTENDED_TESTS=true`, head)

| File | Checks | Failed | Errors | Skipped |
|---|---|---|---|---|
| `engine-equality` | 130 | 0 | 0 | 0 |
| `engine-objective` | 271 | 0 | 0 | 0 |
| `opal-config` | 247 | 0 | 0 | 0 |
| `opal-legacy` | 975 | 0 | 0 | 0 |
| `opal-setup` | 795 | 0 | 0 | 0 |

Also run without failure: `object-v7`, `opal-gate`, `spec-301-*`, `engine-inputs` (4,118 checks, 1 skipped, as the notes say).
`roxygen2` leaves `man/` unchanged.

## Not checked

The whole suite, R 4.5, `R CMD check`, the times and sizes in the notes, the author's list of deliberate errors, the
table of readers line by line, real failures of an inner optimisation (only made ones), Windows, and
conflicts with #417.

## Check of the fixes (2a8dac7d)

My own reproductions were run again on a library built from 2a8dac7d, beside 7e3bd0b7 (base) and 78edb413. Nothing blocks.

### Findings

* **V1. A change of the input builder alone is not noticed (should be settled before part B2; not blocking).**
  `.opal_check_engine_inputs()` compares only when the signature differs, and the signature covers what is reached from
  `.opal_engine_objective()`, the forms and the densities. `.opal_engine_inputs()`, `.opal_engine_composition_records()`,
  `.opal_engine_scheme()`, `.opal_engine_observed()`, `.opal_engine_events()`, `.opal_composition_constants()` and
  `.opal_optimiser_bounds()` are not in it. Reproduction: save an Opakapaka v7 object, let `.opal_engine_inputs()` give
  `comp_obs * 1.1`, make the signature again, `opal_read(rebuild = TRUE)`: no error and no warning. The object runs on its
  stored inputs, which this version would not make. A changed *layout* that the engine reads is caught, because the engine's
  code then changes too. So the comment "Only an object whose signature differs can be concerned" (`R/opal-object-v7.R`),
  ENGINE-SPEC section 11 and `?opal_read` say more than the code does. Way out: add `.opal_engine_inputs` to the roots in
  `.opal_engine_signature_now()` (more warnings), or say in the three places that numbers changed by the builder alone are not seen.
* **V2 (nit). Nit 10 of the first review is open and not named in the notes.** Changing `counts` or `weighted` in
  `.opal_composition_likelihoods` changes the objective but not the signature, so F1's check does not run either.
* **V3 (nit). Order of the two new messages.** When both apply, `"0.2.0"` gives `setup_legacy_random_bounds` first,
  `"event_walk"` gives `setup_dm_integerization` first (Opakapaka, `opal_baseline`, `io_yft`). Texts are identical.

### The U points

| Point | Result | How checked |
|---|---|---|
| U1 | fixed | `opal_compare(f = , g = )`, `fn = ` and others work; every gate passes one list (57 functions) |
| U2 | fixed | failed inner optimisation: the class and text of base and 2a8dac7d are the same on the default engine |
| U3 | fixed | see "The two messages" |
| U4 | fixed | `makeadfun_args` dropped from the tape, and `.opal_normalize_bounds()` dropped from the v7 branch, in two separate libraries: `object-v7` fails once for each, in the test meant for it |
| U5 | fixed | comments and spec read; no "from #301 on" left in `R/`, `dev/ENGINE-SPEC.md` |
| Nits | 7, 9, 11, 13 fixed; 6 in part (`setup_bias_adjustment` still names `opal_fit()` and `opal_bias_adjust()`, which part B2 brings); 8 reworded; 12 left, with a reason; 10 open (V2) | `e.R`, `h.R`, `g.R` |

### Default engine

* Opakapaka and `io_yft`: setup, messages and their order, object, names, print; Opakapaka also objective, gradient, report, a whole
  fit, update, saved object: identical to base. The wrong calls of `b.R` are now all identical (3 of 34 differed before). Only `print(summary())` differs
  (the line "Engine:").
* 72 random configurations (60 Opakapaka, 12 `opal_baseline`): classes, texts and order of all conditions, inputs, data,
  parameters, map, bounds and identity are identical to base.

### The two messages with `engine = "event_walk"`

* Rounding: 210 random configurations of three models (caps, `var_adjust`, `lambda`, `use`, `add_to_comp`, size ranges, tails, merged
  bins, empty samples, scaled counts, theta fixed, free or shared, tables in another order). Among those with the legacy preset
  every text and its presence agree with `"0.2.0"` (28 configurations stop on both engines). The 21 that differ all have the default preset, which does not
  round on the new engine, as ruled. The same comparison at every `opal_setup()` call in `test-setup-start-messages.R` and `test-opal-setup.R`:
  54 calls with a message and all others under the legacy preset agree. Also without the import record, without theta rows, with all samples rounded away.
* It never failed, and it changes nothing: engine inputs, errors and all other messages of the 210 configurations are identical to 78edb413.
* Bounds of random effects: 7 cases on each of three models (default, one element, infinite, missing, fixed rows): text or error as `"0.2.0"`.

### `opal_engine_inputs_changed`

Six models (four bundled, random effects, default preset), with another signature: an object with the same inputs is rebuilt with the
same objective; an added element or a changed bound is the error; a plain read works.

### Tests and what was left out

* No check is weaker than before. Removed lines were moved or replaced by stricter ones (the contract error now has to name both contracts; "B0" became
  "B0.*660"). The label test of `opal_compare()` compares only `dim` and class, which is enough for the mistake found.
* `object-v7`, `opal-gate`, `spec-301-*`, `informing-checks`: 2,690 checks, `opal-setup`: 792, 0 failures. The whole suite was not run again.
* What the notes leave for later (part D's set-up errors, repeated checksum warning) does not block: the default engine is not concerned.

## Last check before the freeze (643c1c17)

Library `/opt/lib301final2`; my own scripts again. Nothing blocks.

* **V1, V2, V3 fixed.** A builder changed alone (`comp_obs * 1.1`) is now `opal_engine_inputs_changed`. `counts` and `weighted` of all three
  likelihoods change the signature. Both messages come in the order of 0.2.0 on three models.
* **Signature.** 234 functions and 17 tables or constants; no environment is reached. Of the functions in or named by the tables, only those for start
  values, checks, derived values and residuals are left out; none of them makes the inputs or the objective. The same value in new sessions with other `digits`,
  `OutDec`, `scipen`, `width`, `keep.source`, without JIT, with `LC_ALL=C`, after a fit, and when asked twice.
* **`.opal_same_values()`: right for the case it was changed for.** With every `lgamma()` changed at random by one unit in the last place, `log_norm`
  of the four models still passes, also with multinomial counts of up to 56,698 fish. In the inputs of the four models under both presets, what a change
  can hide in the smallest numbers is without effect (maturity of 1e-13 to 2e-9 at the youngest ages, `log_norm` of 1e-8, catch to 1e-5 of its smallest value).
  - W1 (small): the tolerance has no floor, so a vector whose values are *all* rounding of 0 is refused: `2e-16` against `0`, `c(1e-17, -3e-17)`
    against `c(0, 0)`. None of the four models has one, but a model with one prior, or a parameter of length 1 that is 0 on the log scale, can.
    `max(0.01, abs(a)[finite], abs(b)[finite])` would allow 1e-14 and cover it; a length-weight coefficient of 1e-8 would still be compared to 1e-6 of itself.
* **Default engine.** The comparisons with 7e3bd0b7 and 60 random configurations are identical, but for `print(summary())`.
  50 new random configurations: under the legacy preset the rounding text is the same on both engines, and the common messages have one order.
* **Merge with #417.** Files of 2a8dac7d, written before `length_within_age` existed, read plainly, are refused for a rebuild, and can be made again from
  `x$config`. The one text of #417 that B1 outdated (ENGINE-SPEC, "from #301 on") was corrected in e8f50b43. Nit: comments
  "until #301" remain in six test files (`test-engine-walk.R:609`, `test-engine-inputs.R:316`, `helper-spec-300.R:777`, `test-spec-300-likelihoods.R:2447`,
  `test-engine-objective.R:391`, `test-spec-299-engine.R:529`).

# Check of the fixes after Gemini

`git diff 643c1c17 680575d5`, run with the installed library of cc06414a. "Ran" unless it says "read".
The whole suite is the coordinator's. **Nothing blocks. Two small "should fix" (X1, X2), one point to
decide (X3), notes.**

## Findings

**X1, should fix. The gate can take minutes to say no.** `R/opal-gate.R`, `.opal_gate_text()`. It
tries 0.2.0's adapter on every new object in the list, and does not stop at the first one that
0.2.0 cannot run. Input: `opal_baseline` with a changed `n_cap`. `opal_fit(x)` takes 2.2 s to stop,
`opal_compare()` of five such objects 17 s, so about 3 minutes for a grid of 50. Stop at the first
refusal, and try only the first few, or each distinct configuration once.

**X2, should fix. For the runtime of a model that only the new engine runs, the advice does not work.**
Input: a model without length bins, `get_bounds(opal_rtmb(x))`. The text says to use
`engine = "0.2.0"`, which cannot run it; `opal_fit(x)` on the object itself is right. A runtime has no
configuration to try. Say "if that engine can run the model" there, or keep the answer in the runtime's mark.

**X3, to decide. Tables of another class give another identity.** `.opal_identity_config()`. With all
tables but the calendar as tibbles, or as from readr, the new engine's inputs, objective and messages are
the same as with base tables, but the identity is not. Tibble and readr agree with each other. With
0.2.0 all three have one identity. The class changes no model, unlike the order of rows (D1),
which was kept on purpose. Taking the class off for the hash is one line. Latest in B2, where identities
decide what can be compared.

**Notes**
* A new object in a list column of a data frame or tibble is not found, by design. `opal_compare()` then
  says "`m` is not an opal_obj", so no result comes out. The sentence "somewhere in a list" in the
  draft is a little wide.
* Lists nested about 4,300 deep stop with R's stack error, also with only 0.2.0 objects in them; 300 deep
  works. No real case.
* An object whose `config` is no list gives "$ operator is invalid" instead of the gate's error. Damaged
  objects only.
* `config_format` Inf is reported as "format NA", as before. Harmless.

## By point

1. **The two warnings.** 500 random models under the legacy preset: 2 to 4 fleets, annual and quarterly
   steps, length samples, and weight samples on the model's bins (120 models) or their own, catch missing or 0, size
   limits by fleet, `use`, lambda 0, small samples under the multinomial and the Dirichlet-multinomial.
   Ids and texts of both engines are identical in all, so samples, fleets, counts and shares are too;
   none came twice with either engine (truncation once for lengths and once for weights).
   `test-engine-messages.R` notices a lost, changed or doubled warning, a wrong total or count, one
   given under the default preset too, and a lost message on rounding, empty bins or the size range (10
   of 12 mistakes made on purpose). It misses samples with lambda 0 in the truncation text, which
   `test-object-v7.R` checks (read), and a message lost from both engines, which it cannot see.
2. **The gate.** Finds new objects in classed lists, `tibble::lst()`, nested lists and as a later
   argument; `read_opal_fit()` names itself. Environments are not entered. Search: 0.1 s for 10,000 fits
   of 0.2.0, 0.8 s for 5 million numbers, 2.9 s for 200,000 small nested lists. Advice: right but for X2.
3. **`.opal_drop_readr()`.** Leaves an import and odd values (dates, versions, functions, NULL) exactly
   as they are. A setup and its object hold the same configuration, and it can be saved and read. The
   same object as from base tables: numbers yes, identity no (X3).
4. **`.opal_same_values()`.** The floor means that differences up to 1e-14 count as rounding. In the
   inputs of the four bundled models, vectors with values below 1e-10 have a largest value of 1 or more,
   so the floor hides nothing there.
5. **Default engine.** 18 models under both presets against `dev` 96d9bf53: messages, inputs and
   configuration are identical, but for the known text that names the new engine. For six of them also
   the objective, gradient, report and identity. So are the diagnosis of a start that is not finite and
   the error of `read_opal_fit()`.
6. **`pr-draft.md`.** True where I checked it, and the list of what a user can see is complete. Not checked:
   the counts of the suite and of the deliberate mistakes, and R 4.5.3. After X1 and X2 no text has to change.

Changed tests: nothing is checked less. The limits in `test-spec-301-settings.R` are now absolute, and what
its old title claimed is noted for part B2.
