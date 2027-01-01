# The import and the set-up of the new engine say what they left unsaid (#301)

## What this changes

The last messages of the design of #301. The default stays `engine = "0.2.0"`, and results do not change, with one exception (below).

**`opal_from_legacy()`**

* A catch below 0, a code for "not known" in some sources, was dropped without a word. A message names it (`legacy_catch_negative`), for example fleet 12 of `wcpo_bet` in 2018.
* An index with creep whose rows are not in order of time: the 0.2.0 engine lets creep grow from row to row and the new one with time. A message says so and how to make them agree (`legacy_creep_order`). `opal_setup()` says it too, since creep can be given after the import.

**`opal_setup(cfg, engine = "event_walk")`**

* A prior on recruitment or initial deviations that are random effects is an error (`setup_prior_random`): they have their density already, with `sigma_r`. Not where that density has the weight 0, nor for another random effect, such as catchability: there the prior is the only one. Only under the default preset; imported models keep their fit.
* With weight at age only and selectivity at length, a message names the fleets that select by length within an age class, whose catch is weighed with the mean weight of the class all the same, and says what to give (`setup_weight_of_selected`). It comes where the selected fish of an age differ in mean length by 1% or more.
* The message on spawning output of the youngest age class was written with #299 and never given. Now it is, and set-up stops when no other class spawns.
* Weight samples that are not used need no length-weight relationship.

* A stock without any spawning output at the start is an error of `opal_setup()` on both engines. On that of 0.2.0 only the build failed before.

**Elsewhere**

* **Order of index rows with creep.** On the engine of 0.2.0 `index_creep` counts rows. Several values of an index in one step were given to it in the order of the table, now in order of time, as on the new engine. This changes a model only if it has creep and such rows out of order. An import keeps the order of its source, now also where a step has several values. That holds while its index rows stay as imported: once one is added or removed, the rows go in order of time, so with creep and rows out of order the 0.2.0 results change then, as before this change, and the message at the import is the only sign.

* `summary()` of an object of the new engine names the forms of its curves.
* The warning on natural mortality off the length bins shows enough digits to see the difference.
* The help of `weights()` says what the new engine does with `add_to_comp` and `tails = "truncate"`, with an example of how much the constant matters for a Dirichlet.
* For models without random effects the 0.2.0 engine gives RTMB no empty set of names, for which it made a second tape.
* Two functions name the right issue when they refuse an object of the new engine.

### NEWS entries

Go under `# opal 0.2.9002 (development version)`:

> - `opal_from_legacy()` names catches below 0, which it leaves out, and says when the creep of an index would follow the order of its rows and not time (#301).
> - `opal_setup(engine = "event_walk")` refuses a prior on recruitment or initial deviations that are random effects and have their own density, and says when the catch of a fleet that selects by length within an age class is weighed with the mean weight of the class, and how much spawning output of the youngest age class is left out. `summary()` names the forms of growth and selectivity (#301).
> - Several values of an index in one step count `index_creep` in order of time also on the engine of opal 0.2.0 (#301).

## Numerical impact

- [ ] No change to model output
- [x] Changes model output (described above): only on the engine of 0.2.0, for an index with creep that has several values in one step out of order of time. The data given to the engine are identical for the four bundled models, also with their rows reversed or edited

Ten stored 0.2.0 fits of the case studies and of opal were imported and evaluated on the new engine: the same objective to 5e-15.

## What could go wrong

* A script that imports a model with catches of -1 shows a new message.
* `simulate()` still stops for a model whose random effects have a prior as their only density, with a text that speaks of two densities. #361 repairs that.
* A model of the new engine with a prior on random deviations stops at set-up. The message has the call that removes it.

No vignette changes.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (above)
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HVjjpKXaLJk2AGgfN
