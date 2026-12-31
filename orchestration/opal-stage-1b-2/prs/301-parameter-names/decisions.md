# Readable and internal names of parameters on the new engine

**User, 2026-12-31:** `opal_profile()`, `opal_phases()` and `opal_jitter()` give the option to show either the internal names or the readable names; readable names are the default. And there is documentation, or a table, that maps the internal names to the readable ones.

How it is to be built *(orchestrator, told to the user the same day)*:

* One argument in the three functions, the same everywhere: `names = c("readable", "internal")` (working name). It holds for the names that the user gives and for those in tables, print and plots. With `"internal"` the values are on the internal scale too (`log_B0` with the logarithm), as with today's engine; so a name and its number always belong together.
* With `"readable"` an internal name is an error that gives the readable one and says how to choose the internal ones, and the other way round.
* `opal_jitter()`: `scale` is on the internal scale in both cases.
* A stored profile keeps both names and both scales, so that `plot_opal_profile()` and `opal_derived()` can show either without a new profile.
* The map: a table with readable name, internal name, scale (log, logit, none), unit and meaning. (1) A help page, made from the package's own table (`.opal_parameter_spec`) so that it cannot go out of date, with a test. (2) A function that gives the table, `opal_parameter_names()` *(working name, a new exported function)*: without an argument all parameters; with an object each element of that model, estimated or fixed, with its internal name and place. `opal_estimates()` has the column `engine_name` for the estimates already.
* The new engine only; today's engine keeps its names. The help page shows both engines' internal names (`rdev_y`, `rdev_est`).
* Look at `opal_par_index()` (converts two forms of internal names) and #398 (one complete parameter table): no second way to the same thing.

A pull request of its own, after profiles, grid and MCMC have their fixes from Gemini's reviews.
