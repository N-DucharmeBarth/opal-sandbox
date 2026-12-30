# The default fecundity stays behind when growth or length-weight is changed

`opal_config()` without `fecundity` or `spawning_potential` takes the weight as fecundity, so that spawning output is mature biomass. When a model has as many length bins as ages, a vector at length would be read as one at age, so the default is written at age, from the starting growth and the length-weight relationship of that moment. A later change of either leaves it as it was, without a message.

Example: 6 ages, 6 bins from 10 cm by 15, fecundity not given, then `parameter_values(cfg, "growth_L2", init = 90)` (it was 80). Fecundity divided by the weight at age is then 1, 0.82, 0.74, 0.73, 0.80, 0.87 instead of 1 at every age. Spawning output is no longer mature biomass, and no fit corrects it, because fecundity is fixed. Models whose numbers of bins and ages differ are not affected: they have the default at length.

**Proposed**

* `opal_setup()` gives a message when a fecundity at age still has the origin "default" and is not the weight at age of the configuration as it is. It names the call that corrects it. It includes the case of `length_grid_tails` (#304), whose own message it replaces.
* Estimated growth: the default stays that of the starting growth. The message or the help says so.

**Done when**

* The example gives the message, and its printed call makes the ratio 1.
* No message for the bundled models, nor for a fecundity that the user gave.
* Results do not change.
