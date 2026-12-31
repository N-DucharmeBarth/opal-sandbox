# The import and the set-up of the new engine say what they left unsaid (#301)

## What this changes

The last messages of the design of #301. The default stays `engine = "0.2.0"`, and no model gives other results.

**`opal_from_legacy()`**

* A catch below 0, a code for "not known" in some sources, was dropped without a word. A message names it (`legacy_catch_negative`), for example fleet 12 of `wcpo_bet` in 2018.
* An index with creep whose rows are not in order of time: the 0.2.0 engine lets creep grow from row to row and the new one with time. A message says so and how to make them agree (`legacy_creep_order`). `opal_setup()` says it too, since creep can be given after the import.

**`opal_setup(cfg, engine = "event_walk")`**

* A prior on recruitment or initial deviations that are random effects is an error (`setup_prior_random`): they have their density already, with `sigma_r`. Not where that density has the weight 0, nor for another random effect, such as catchability: there the prior is the only one. Only under the default preset; imported models keep their fit.
* With weight at age only and selectivity at length, a message names the fleets that select by length within an age class, whose catch is weighed with the mean weight of the class all the same, and says what to give (`setup_weight_of_selected`). It comes where the selected fish of an age differ in mean length by 1% or more.
* The message on spawning output of the youngest age class was written with #299 and never given. Now it is, and set-up stops when no other class spawns.
* Weight samples that are not used need no length-weight relationship.

**Elsewhere**

* `summary()` of an object of the new engine names the forms of its curves.
* The warning on natural mortality off the length bins shows enough digits to see the difference.
* The help of `weights()` says what the new engine does with `add_to_comp` and `tails = "truncate"`, with an example of how much the constant matters for a Dirichlet.
* For models without random effects the 0.2.0 engine gives RTMB no empty set of names, for which it made a second tape.
* Two functions name the right issue when they refuse an object of the new engine.

### NEWS entries

Go under `# opal 0.2.9002 (development version)`:

> - `opal_from_legacy()` names catches below 0, which it leaves out, and says when the creep of an index would follow the order of its rows and not time (#301).
> - `opal_setup(engine = "event_walk")` refuses a prior on recruitment or initial deviations that are random effects and have their own density, and says when the catch of a fleet that selects by length within an age class is weighed with the mean weight of the class, and how much spawning output of the youngest age class is left out. `summary()` names the forms of growth and selectivity (#301).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

Ten stored 0.2.0 fits of the case studies and of opal were imported and evaluated on the new engine: the same objective to 5e-15.

## What could go wrong

* A script that imports a model with catches of -1 shows a new message.
* A model of the new engine with a prior on random deviations stops at set-up. The message has the call that removes it.

No vignette changes.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (above)
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HVjjpKXaLJk2AGgfN
