# #301 B1 (`301-object`): second review, design and breaking

Reviewed: `git diff 7e3bd0b7 78edb413` in `/home/user/opal-301b` (head frozen, not touched). Installed
libraries `/opt/lib301base` and `/opt/lib301head`; R 4.6.2, and R 4.5.3 with the head installed into my
own folder. Scripts and their output: `/tmp/claude-0/s/001378285473/scratchpad/r301-fr/` (named below
as `r301-fr/<file>`). Nothing was changed in the branch, pushed or committed.

## Summary

No blocking finding: I found no input for which B1 gives a wrong number, a stale fit or a stale identity
without a message, and the default engine gives the same objects as `upstream/dev`.

Five things should be fixed or ruled on, all ran:

1. An object whose stored `engine_inputs` have another layout builds with only the checksum warning, and
   can give another objective.
2. The mark of a v7 runtime is an attribute and is lost by `c()` or `[`; the gate then lets it through,
   and `opal_fit(data, obj, opt)` returns an object labelled contract v6 around a v7 tape.
3. The class `opal_inner_failed` changes the class of an existing error of the 0.2.0 engine.
4. A v7-shaped object of another contract (v8) stops with "Invalid or unsupported opal_obj schema", not
   with the contract message, also with `strict = FALSE`.
5. Seventeen deliberate mistakes out of 64 pass the B1 test files; eleven of them matter.

## Should fix

### S1. Stored engine inputs have no layout version; a signature that differs is only a warning

* Place: `R/opal-object-v7.R` (`.opal_engine_inputs_at()`, signature), `.opal_obj_compatible()`.
* Input: `r301-fr/n1.R`. Opakapaka set up for `"event_walk"`; one element of `x$engine_inputs` removed,
  as in a file written before an element existed; `model$signature` set to another value; sealed; built.
* What happens: 48 cases. 42 stop with an error. 6 build with only "The model implementation checksum
  differs from the saved object". Two of the six give another objective: without `priors` 67611.29988,
  without `options$catchability_unit` 97117.20848, against 67665.47223.
* Why it matters: `engine_inputs` is internal and "may change between versions" (help of
  `opal_setup()`), and #302, #361 and #303 will add options. The engine reads a missing option as NULL.
  A fitted object is protected by the comparison of the stored objective; an unfitted one is not. The
  signature warning will also be routine in stage 1b (see N7), so it cannot carry this.
* What should happen: one of
  (a) on a v7 object whose signature differs, make the inputs again from the stored configuration and
  compare. It is cheap and exact today: `r301-fr/n2.R` shows that
  `opal_setup(x[["config"]], engine = "event_walk")$engine_inputs` is `identical()` to the stored one
  for Opakapaka (0.11 s) and for a model with random deviations, and the object made again has the same
  identity;
  (b) stop, and say `opal_obj(opal_setup(x[["config"]], engine = "event_walk"))`;
  (c) a layout number in `engine_inputs` that the engine checks.
* This is also the design question "one place per fact": `config` and `engine_inputs` are stored both,
  and nothing checks that they agree except that the user cannot change either.

### S2. The runtime's mark can be lost

* Place: `R/opal-gate.R`, `.opal_mark_new_runtime()`, `.opal_is_new_runtime()`.
* Input: `r301-fr/k1.R`. `r <- opal_rtmb(x7)`; `r2 <- r[names(r)]` (or `c(r)`).
* What happens: `get_par_table(r2, x7$parameters, x7$map)` returns a table; `check_estimability(r2)`
  gets past the gate; `opal_fit(x6$data, r2, nlminb(...))` returns an `opal_fit` with
  `scientific_version = "opal_model_contract_v6"` and `opal_model()`'s signature, built on the tape of
  the new engine. With the mark, all three stop at the gate.
* What should happen: the gate stops them. Put the mark into `runtime$env` (the environment that all of
  RTMB's functions of one tape share): it survives copies, `c()`, subsetting and `modifyList()`.
* Contrived for a user, but it is the brief's first class of error (a v7 thing taken for v6), and the fix
  is two lines.

### S3. `opal_inner_failed` on the default engine

* Place: `R/opal-object.R` 709 to 726.
* Input: `r301-fr/g2.R`. A 0.2.0 object with random deviations and `log_B0 = 1e200`; `opal_build()`,
  and `opal_read(rebuild = TRUE)`.
* What happens: same text; class `simpleError, error, condition` on the base,
  `opal_inner_failed, opal_condition, error, condition` on the head.
* The author names it (notes, doubt 1). The brief says the default engine behaves "to the last bit".
  Either the user accepts the class (then it belongs in NEWS and in the help), or it is limited to v7.
  I would limit it: `.opal_read_rebuild_v7()` is its only reader.

### S4. Another contract on a v7-shaped object

* Place: `validate_opal_obj()`, `opal_read()`, `.opal_obj_compatible()`.
* Input: `r301-fr/i1.R` and `c1.R` (10c). A v7 object with
  `model$scientific_version = "opal_model_contract_v8"`, in a valid file.
* What happens: `opal_read()` stops with "Invalid or unsupported opal_obj schema.", because
  `.opal_is_v7()` is FALSE and the object then lacks `data`. `strict = FALSE` does not turn it into a
  warning. The message "This object uses a different scientific model contract" of
  `.opal_obj_compatible()` cannot be reached for such an object; the author's test of it calls the
  internal function.
* What should happen: the contract message (R5: "a different contract an error"). Validation should take
  the kind of content from the model's `name` (`"opal_engine"`) or accept either content, and leave the
  contract to `.opal_obj_compatible()`. It will be met the day contract v8 exists.

### S5. Mistakes that the tests of B1 miss

`r301-fr/mut.R`, `mutations.R`, logs in `r301-fr/mut/`. Each mistake was put into the loaded namespace of
the head, and `object-v7`, `opal-gate` and `spec-301-*` were run (control: 631 checks, 0 failed).
64 mistakes, 47 noticed, 17 not. Two of the 17 changed nothing on v7 (`av`, `bc`) and four are of
little weight (`ad`, `as`, `bb`, `s23`). The eleven that count:

| Mistake | What no test asks |
|---|---|
| `.opal_engine_inputs_at()` uses `x$parameters`, not the parameters given (`j`) | a tape with other values of held elements: the path of every profile and of a fitted object |
| the same for `random` (`j2`) | a tape with `random = character()` on an object with random effects |
| `.opal_make_tape_v7()` drops `x$makeadfun_args` (`k`) | that the arguments reach `MakeADFun()` |
| `opal_obj(setup, makeadfun_args = )` dropped (`o2`), `control` (`n`), `metadata` (`o`) | the three arguments of the constructor on v7 |
| `opal_save()` does not validate a v7 object (`aw`) | saving an object changed by hand |
| `opal_build()` does not compare the bounds with the tape (`w`) | bounds of another layout |
| `validate_opal_obj()` skips the phases on v7 (`s24`) | `opal_update(x, phases = <wrong>)` on v7 |
| every error of `opal_read(rebuild = TRUE)` becomes `opal_read_inner_failed` (`s15`) | that a changed file has no such class (ruling 10) |
| `b0_init` is NA (`ay`) | the value in the message of a start that is not finite |

The head is right in all of them (`r301-fr/p1.R`, `c1.R`). `j`, `j2` and `k` are the ones B2 and C lean
on.

## Nits

* **N1. The gate names the inner function.** `read_opal_fit(<file of a v7 object>)` says
  "validate_opal_fit() is only for ... To use validate_opal_fit(), ..."; `opal_save(<v7 runtime>)` says
  `opal_from_fit()` (`i1.R`, `a2.R`). The user called neither.
* **N2. Advice in a circle.** For a model that 0.2.0 cannot build (no length bins), `opal_fit()` says
  "set the model up with opal_setup(cfg, engine = "0.2.0")", and that says "Set it up for the new
  engine" (`p1.R`). Until B2 the text should say that the function comes with a later part.
* **N3. The identity depends on the row names of `cfg$parameters`.** The same rows in the same order
  give target `c5f78082` with the row names left by `[`, and `22e16f42` after `rownames(x) <- NULL`
  (`d1.R`). Ruling 12 covers order and labels, not this.
* **N4.** An element `data` added to a v7 object passes `validate_opal_obj()` and is saved and read
  (`c1.R`, 13). Harmless today, since `.opal_data_of()` stops.
* **N5. `$` on a v7 object.** `x$engine` gives `engine_inputs` by partial matching (`k1.R`); `x$data` is
  NULL without a word for a user who is used to it. The help of `opal_obj()` could say so.
* **N6.** `opal_clear_cache()` does not empty the four kept hashes, which hold `config` and
  `engine_inputs` of the last objects (up to 29 MB each for `opal_baseline`, by the sizes in the notes) for the session.
* **N7. Breadth of the signature.** It covers 105 functions, among them `.opal_enumerate()`,
  `.opal_inform()`, `.opal_condition()` and `%||%` (`h1.R`): a reworded message makes every stored v7
  object warn. Nothing that runs at tape time is missing from it: 84 functions were called while taping
  and evaluating four models, and those outside the signature are the builder's own wrappers. It is made
  once per session, so a function replaced in the session is not seen (`g1.R`); `load_all()` is.
* **N8.** `config$outputs` changed by hand is not noticed and leaves `configuration$outputs_id` behind
  (`c1.R`, 4). For #303 to decide who compares them.
* **N9.** `opal_update()` on v7 goes on through eight lines that compare `old$data` with `x$data`, NULL
  with NULL. It works; a v7 branch that returns after `control`, `phases`, `metadata` and
  `makeadfun_args` would be easier to read and would not need its place in the scan's list.
* **N10.** With an old signature, `opal_read(rebuild = TRUE)` gives the checksum warning three times.

## Design

**Does it serve what comes next?** Mostly yes.

* `x$bounds` in the tape's order, as on v6, lets phases and profiles of B2 and C take their bounds by
  name as today. Good choice.
* The engine's bounds table (with the rows of fixed and random elements) is in no element of the object.
  Design section 4 says the tape builder puts `bounds` and `phases` back into the inputs; it puts back
  parameters, map and random only. The engine reads neither today. A later part that frees an element
  that the configuration fixed needs the table from `config` again. Say so in the design note.
* R9 as built: constants are those stored. #361 (estimation mode) must make them again for another map,
  and there is no function that makes the constants alone from `config` and a map. B1 does not make that
  harder, but the place is `.opal_engine_inputs_at()` and the note should name it.
* `.opal_attach_fit()` still calls `opal_fit(data = .opal_data_of(x), ...)`; B2 has to cut that as the
  design says. Nothing in B1 stands in the way.
* S1 is the one thing a later part would have to undo: once files of v7 objects exist, a change of the
  inputs' layout needs a rule that is not there.

**One place per fact.** Kept: the engine's name (from the contract only), the table of functions, the
tape builder, `.opal_data_of()`. Not kept, by design and worth a line in ENGINE-SPEC: starts, map, random
set and phases are in `config$parameters` and at the top of the object; `engine_inputs` follows from
`config` (S1). `phases` of the object and the table can differ after `opal_update(phases = )`, as ruled.

**What could be left out.** `.opal_stored_objective()`'s marker and `geterrmessage()` could wait for B2,
which brings fits with random effects; in B1 only a hand-made fit reaches it. `.opal_one_form()` and the
kept hashes are needed only because the identity is asked for about 17 times per fit; hashing `config` and
`engine_inputs` once at construction and storing the two hashes in the object would need neither, but
then a change by hand would go unnoticed, so I would keep what is there.

**Where the design note is wrong or silent.** Section 4 on `bounds` and `phases` (above). Section 3 says
`print()` names the engine "of setup and object": it does, and for 0.2.0 too, which is a visible change
of the default engine that the note should list. Section 4 does not say what a different signature means
for the stored inputs (S1).

**Readability (R51).** The two new files are short (357 lines, longest function 22). I had to stop at:
`.opal_code_names()` (a walk over code: needs two lines on what `own` is for and an example);
`.opal_stored_objective()` (the marker); `.opal_obj_hash_kept()` with `.opal_one_form()` (why
`identical()` is not enough is in the notes, not in the code); the v7 path of `opal_update()` (N9).
`.opal_optimiser_bounds()`, the gate and `.opal_obj_from_setup_v7()` read well.

**What a user meets.** `engine =` is matched exactly, and ten wrong values all give
`opal_setup_argument` with both names. `print()` of setup and object name the engine. The first mistake
is `opal_fit()` on the new object: one clear sentence, apart from N2. `opal_update(x, map = )` names the
verb to use. `opal_obj(setup, parameters = )` is refused as on 0.2.0.

## What held

* **Default engine against `upstream/dev`** (`b1.R`, `b2.R`, `l1.R`): setup, object, built object,
  objective, gradient, report, diagnosis, update, save, read and rebuild of Opakapaka (with a fit), the
  small model, one with random deviations and one without length bins; messages and classes. Objects are
  `identical()` but for the time stamps. Differences: the line "Engine: 0.2.0 (...)" in the summary, the
  three texts that now name `engine = "event_walk"`, and S3. The four stored objects in `inst/extdata`
  and `_fixtures` read and rebuild to the same hash and parameters on both.
* **Other session, R 4.5, other locale** (`f1.R`, `f2.R`): ten objects (plain, hand-made fit, a fleet
  named "pêche", random deviations with and without a fit, Opakapaka with and without a fit, unbuilt, a
  v6 one) saved on R 4.6.2 in UTF-8 and read on R 4.5.3 in the C locale, and the other way round:
  identity and signature equal, objective equal to 15 digits, saved again and read. The B1 test files on
  R 4.5.3 at the head: 631 checks, 0 failed.
* **Changes by hand** (`c1.R`): a changed start, catch, `init`, bounds, random set, signature,
  `engine_inputs`, a dropped identity or class are all refused; a v6 object relabelled v7 and a v7 one
  relabelled v6 are refused; a v6 object given `config` and `engine_inputs` stays v6.
* **Changed files** (`i1.R`): inputs or phases changed in the file, checksum removed, a bare object:
  refused.
* **Failed builds and settings** (`g1.R`): a start that is not finite fails the same way twice, a good
  object builds after it, and a failed inner optimisation is named by `opal_read(rebuild = TRUE)`.
  Options, locale, working directory, search path and RNG are unchanged. `geterrmessage()` changes, and
  TMB's `trace.*` go to 0 at the first tape, both as on the base.
* **Odd configurations on v7** (`d1.R`, `e2.R`): everything fixed, one step, no index, both together,
  random deviations with nothing else estimated, the random flag on fixed deviations, integer values,
  double years, factors, tibbles, data.tables, rows and fleets in another order, zero catch, a name that
  is not ASCII. All build, save and read; the objective does not depend on class or order; NA is refused
  by `opal_data()`. Factors, tibbles and data.tables give the same identity as a data frame.
* **Bounds** (`e1.R`): on the four imported models each element of the tape was traced to its row of the
  engine's bounds table with a bare tape; names, lower and upper agree for all 127, 294, 310 and 270
  elements, and no map level has two pairs of bounds (setup refuses that).
* **The gate** (`a2.R`, `k1.R`): every export with a v7 object, its runtime and a list of one, first
  argument; later arguments of `opal_compare()`, `init_from()`, `plot_catch()`, `opal_fit()`. All rows
  of the table stop but the three that need another argument first; no export outside the table does
  work on a v7 object (`cmb()`, `get_lambdas()` and `get_map()` return something for any list).
* **Signature** (`h1.R`): see N7.

## Not checked

* The whole test suite and `R CMD check` (the notes report them); I ran only the B1 files.
* `io_yft`, `opal_baseline` and `wcpo_bet` beyond the bounds: no objective, save or read of them.
* Windows (CRLF in the signature), a latin1 locale (the machine has only C and C.UTF-8), R older than 4.5.
* An interrupt from the keyboard during a build; I only made builds fail.
* Several versions of a quantity, compositions with odd bins, and partitions beyond what the imports have.
* Fits, phases, profiles, MCMC on v7: not in B1. Whether B2 keeps the 17 identities per fit cheap.
* The texts of ENGINE-SPEC and CONFIG-SPEC line by line, and the scan test for `$data`, beyond reading them.
* Shared rows with different `init` start at their mean on both engines (`e2.R`); not B1, not followed.

## Check of the fixes (2a8dac7d)

Ten commits on 78edb413. Installed from `git archive 2a8dac7d` into my own library
(`r301-fr/lib2`); the worktree was only read. Scripts as before in `r301-fr/`; new ones `q1.R` to `q5.R`,
`mut2.R`, `mutations2.R`, logs in `mut2/`. I reran my own reproductions, not the worker's tests.

No finding is wrongly fixed, and I found no new wrong result. Three things are left for later parts,
and three small test gaps.

### The F points

| Point | State | My reproduction on 2a8dac7d |
|---|---|---|
| F1 stored inputs of another layout | fixed | `n1.R`: all 48 cases now stop (before: 6 built, 2 with another objective). `q4.R`: the error is `opal_engine_inputs_changed`, a plain read still works, and the call in the message builds a sound object |
| F2 mark on the runtime | fixed | `k1.R`: `r[names(r)]`, `c(r)` and the old `opal_fit(data, obj, opt)` stop at the gate |
| F3 `opal_inner_failed` on 0.2.0 | fixed | `g2.R`: output the same as on the base, class `simpleError` again |
| F4 another contract | fixed | `q2.R`: a sealed v8 object gives "... (opal_model_contract_v8; this version of opal has opal_model_contract_v7)"; `strict = FALSE` warns and returns it, as a v5 object on 0.2.0; with `rebuild = TRUE` an error |
| F5 test gaps | fixed | of my 17 unnoticed mistakes 13 are noticed now, among them all 11 that counted; left are `av` and `bc` (change nothing on v7), `bb` and `s23` (of no weight) |
| Nit: advice in a circle | fixed | `p1.R`: "The engine of opal 0.2.0 cannot run this model, so opal_fit() has to wait for a later version of opal." |
| Nit: row names in the identity | fixed | `d1.R`, `q2.R`, `q3.R`: one identity with and without row names, for each top table of the configuration |
| Nit: kept hashes and `opal_clear_cache()` | fixed | noticed by the worker's test when I take the line out |

### Trying to break the new code

**`.opal_check_engine_inputs()`** (`q1.R`, `q1b.R`, `q4.R`, `q5.R`).

* It refused no sound object. With an earlier signature all of these pass: the four imports (Opakapaka,
  `opal_baseline`, `wcpo_bet`, `io_yft`, two of them with the pointer taken out of `legacy`); a built
  object; after `opal_update()` of `control`, `phases` or `makeadfun_args`; a stored optimum, in memory and
  through `opal_read(rebuild = TRUE)`; random effects with and without a stored optimum; priors under
  `prior_mapped_only`; the legacy preset; everything fixed; one step; no length bins; a fleet "pêche";
  `options(warn = 2)`, `scipen = 100`, `digits = 3`, `OutDec = ","`, `stringsAsFactors = TRUE`. An object
  made under the collation of `en_US` (through ICU) passes under `LC_ALL=C`, with the same identity.
* What it lets through. In each of the 38 numeric vectors of Opakapaka's inputs, starts and bounds I
  changed the smallest element by 10%: 36 are refused, 2 pass (`constants$maturity`, an element that is
  2.6e-34 of the vector's sum, and `priors$par1`, 1.2e-17). The objective is the same to 10 digits in both.
  So the averaging of `all.equal()` hides only what is below 1e-12 of the sum of a vector; I found no case
  where that matters. An element by element comparison would close it and is no longer.
* **For part C.** The check compares `parameters`, `map`, `random` and `bounds` with those of the
  configuration. An object whose start or map opal itself has changed (the internal function of design
  section 4, for profiles, multistart and jitter) is therefore refused as soon as the signature differs,
  with the advice to set up again, which is wrong for it (`q4.R`: a start of 700 for B0, sealed, and a map
  with catchability held). Not reachable in B1. C has to say what is compared for such objects.
* **For part B2.** The check is in `.opal_obj_make_runtime()`. A tape made by `.opal_make_tape()` alone, as
  the phases and profiles do, is not checked (`q4.R`: tape made from a changed object, objective 3753.5).
  Today every such path builds the object first, so nothing gets through; B2 should keep that true.
* Cost when the signature differs: 0.05 s for Opakapaka and 0.6 s for `opal_baseline`, at every runtime.

**The mark in `runtime$env`** (`q2.R`). Kept by `[`, `c()`, `modifyList()`, `unclass()`, replaced
attributes, `unserialize(serialize())`, `retape()`, a copy of the environment, and a list of runtimes. A
0.2.0 runtime built after a v7 one of the same configuration has no mark. A list without `env`, or with
other names, is not seen, and each function I tried then stops with its own error (`opal_fit()`: "`obj`
must be a fitted RTMB objective with `env`, `fn`, and `report`"). `list(list(runtime))` is not seen, as
before. The mark does not disturb the tape.

**`.opal_is_v7()` on a later contract** (`q2.R`). TRUE for v7, v8, v10, v70; FALSE for v6, "v07", "v7b",
upper case, a trailing newline, NA, a vector of two. A sealed v8 object of v7's shape passes
`validate_opal_obj()`, `print()`, `opal_update(control = )` and `opal_save()`, and stops at every runtime
and at `opal_read()`; that is what a v5 object does on 0.2.0. One of another shape gives the contract
message, also with `strict = FALSE`. A v7 object relabelled by hand says "Model state was modified
directly", which is right.

**Row names** (`q3.R`). Out of the identity for the eleven top tables that take row names; the engine's inputs do not carry
them. Row names on `cfg$calendar` or on a table of `cfg$data` are an error of `opal_setup()` on both
engines, as before. Row names changed by hand on a stored object pass and are saved; they change nothing.

### Deliberate mistakes

Same method as before; control 736 checks, 0 failed. The 17 old ones: above. 21 new ones in the new
code: 16 noticed, 5 not.

| Not noticed | What no test asks |
|---|---|
| `.opal_is_v7()` takes one digit only (`N9b`) | a contract v10 or later |
| the check does not hold back the messages of setup (`N24`) | that a rebuild with an earlier signature is quiet but for the checksum warning |
| the gate's advice is made for the first object, not for the new one (`N14`) | `opal_compare(<0.2.0 object>, <model only the new engine runs>)` |
| the pattern of `.opal_is_v7()` without `^` and `$` (`N9`); a mark that needs `par` first (`N25`) | of no weight |

Noticed: check switched off, inverted, or not called; tolerance 0.01; only, or all but, `engine_inputs`
compared; a setup error taken for a pass; `.opal_is_v7()` exact again; no contract check in validation;
the class on both engines; row names hashed; advice inverted; hashes not cleared; `opal_compare()` gating
its first argument only; `opal_fit()` not gating `obj`; no message for bounds of random effects.

### Is it the simplest that does the job?

Mostly yes. The gate with one list, the mark, the row names and the class on v7 only are a line or two
each. `.opal_check_engine_inputs()` reuses `.opal_model_from_inputs()`, the function that makes the
object, so there is one place that says what the object holds of the inputs.

Two remarks. `.opal_is_v7()` now means "contract v7 or later", so every branch for v7 also takes a v8
object; it works, but the name misleads a reader, and the pattern is the least plain line of the file. A
check of the contract at the start of `validate_opal_obj()` for an object whose model is named
`"opal_engine"` would do the same with `.opal_is_v7()` exact. And the check compares more than the name
says (starts, map, random set and bounds besides `engine_inputs`), which is what part C will meet.

### Not checked this time

R 4.5.3 on the new head (the worker reports 738 checks); the whole suite; the two set-up messages of U3
and the rounding code in `R/engine-records.R` beyond one deliberate mistake (the other reviewer has the
U points); the texts of the specifications.
