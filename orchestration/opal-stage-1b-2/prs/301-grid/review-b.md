# #301 C2: review B of `opal_grid()` on the new engine (design, and breaking it), 2026-12-31

Fork branch `tmp-301-grid`, head 077c860d; the commits 3ca627e3 and 077c860d read, the rename and what
`dev` brought left out. R 4.6.2, `devtools::load_all()` of the head. Small model: `s301_config()` with B0
and q estimated; large: `opal_baseline` through `opal_from_legacy()`. No code of opal changed.

**Result: nothing blocking. Two things to fix, four questions of design, four cuts.**

## Should fix

**S1. No text says which scenario it belongs to.** With three scenarios, of which the second has
estimated deviations and fails its check, the user sees, in this order: the two texts of the set-up, `All
parameters are estimable`, a table of estimability with one row `Bad`, `Warning: The fit check failed;
results are retained.`, `All parameters are estimable`. Which scenario failed is only in
`grid$summary$passes`. With 27 scenarios and 20 minutes of fits this is what the user watches. A line
before each scenario (`opal_grid(): scenario 'h0.65_w0.5' (2 of 27)`, at the usual verbosity), or the name
in front of each text, would do; it also shows progress, of which there is none now.

**S2. Three wrong inputs that a first user will make get a poor answer.**

| Input | Result |
|---|---|
| a configuration alone, `opal_grid(x, cfg)` | `every scenario is an opal_config object; 'data', 'calendar', 'settings', 'partitions', ... and 4 more are not` |
| configurations for an `x` of 0.2.0's engine | no error of the call; each row has `unused arguments (calendar = list(1:5, 2001:2005, ...` |
| `directory` that is a file, or cannot be written | every scenario is fitted and then lost: `cannot open the connection` in each row (also on 0.2.0's engine) |

The first two need one `inherits(, "opal_config")` each, the third a check of the directory before the loop.

## Questions of design

**D1. On the new engine `x` is nearly no argument.** Only `control`, `makeadfun_args` and the metadata
are read. Its configuration is not a scenario unless given (`base = x$config`), its phases are not used,
and a scenario can be another model altogether (other years and fleets: fitted without a word). A fitted
`x` whose configuration is given as `base` is fitted again (same identity, same optimum; 60 s on
`opal_baseline`). The form is the one decided (configurations only), and it is honest, but the name `x`
suggests "the model of which these are variants". Two ways, for the lead: leave it and say so in the
first sentence of the help (it is in Details now); or check that each scenario has the calendar and the
fleets of `x`, and give a message when it has not.

**D2. Writing a grid of realistic size is easy, and nothing helps with it.** Steepness by index weight
(3 by 2), written as two loops with `parameter_values()` and `weights()` and names made with `sprintf()`,
ran at once: 6 fits, all pass, `do.call(opal_compare, grid$models)` gives the table.
`parameter_values(cfg, "natural_mortality", init = )` works for the third axis. What goes wrong:

| Case | Result |
|---|---|
| no names, a double name, one empty name | `` `scenarios` must have non-empty, unique names. `` |
| a name with `/`, `=` and spaces | works, also with `directory` (the files are named by the key) |
| two scenarios equal to each other or to the base | each fitted; with `directory` the later ones are `reused = TRUE`, one file. Nothing says they are the same model |
| the list form of 0.2.0, a function, a setup, an object, `NULL`, a configuration without its class | `opal_grid_scenarios` before any fit, with the names |
| a configuration with a row removed by hand, or a negative B0 | a row with the error of the set-up; the others go on |
| `fit_args = list(start = )` | used for each scenario; the one with another vector has `start must have the names and length` in its row |
| imported model (Opakapaka, `opal_baseline`) | works |
| model with partitions | not run: `parts_config()` of the tests cannot be set up as it is |
| scenarios that differ only in `outputs` | on this base the second is the error of the set-up (outputs are #303) |
| `print(grid)` | no method; the list is printed |

A helper that makes the list from axes (`opal_scenarios(cfg, steepness = c(...), ...)`) is not needed
for this pull request; the loops are plain. The help should show them: its only example has two scenarios.

**D3. Memory and disk for 50 scenarios** (3 of `opal_baseline` measured, `iter.max = 3`):

| | For each scenario | 50 scenarios |
|---|---|---|
| Model in the grid | 32.4 MB (configuration 28.0, of it the data 16.9; inputs 4.2) | 1.6 GB |
| The same configuration again in `settings$scenarios` | 28.0 MB | 1.4 GB |
| Grid after `saveRDS()` and reading | 68 MB | 3.4 GB |
| File of the grid | 11.3 MB | 560 MB |
| Checkpoint | 6.2 MB | 310 MB |
| `resume` with every checkpoint there | 12.6 s (the set-up and the build, to have the key) | 10.5 min |

In the session that makes it the grid takes less (about 430 MB for 3 with everything else: R shares what
was not changed). The size after reading is what C3 will meet: `opal_grid_mcmc()` adds the draws to each
model, and a saved grid of 50 is then several GB. See cut 1. The cost of `resume` is right as it is (the
key must come from the configuration, not from a name), but the help could say that a resumed grid is
not immediate.

**D4. What comes next.**

* C3: `opal_grid_mcmc()` loops over `grid$models`, which are whole objects, so nothing in this form is in
  its way. It has no checkpoints, where a stopped run costs most; `settings$directory` is there to use.
* #303: the key has `outputs_id`, so a grid with other outputs does not reuse a fit without them: right,
  and the fit is the same, so it costs a fit for a table. Reusing the fit and calculating only the
  outputs is for #303. Outputs by scenario are the `outputs` of each configuration: 27 tables to change
  for one more quantity; `lapply(grid$models, opal_update, outputs = )` afterwards is the shorter way and
  should be in the help then.
* #310: projections over a grid are projections of each model; the object needs nothing more.
* #361: nothing here depends on the deviations.
* C1: a point of a profile as `x` is refused with a text that says what to do (checked by reading; the
  two branches do not have each other's code).

## Simpler with the same result

1. `settings$scenarios` on the new engine is the configuration that each model already has (`R/opal-sensitivity.R`
   222): store the names, or nothing. Nearly half of a saved grid, no line more.
2. `.opal_attach_start(candidate, check_args = fit_args$check_args %||% list())` (line 204) reads one
   element of `fit_args` by hand, and other elements (`n_passes`, `newton_steps`) are silently unused for a
   model without estimates: right, but a comment would say so in one line.
3. `.opal_grid_object()`: the handlers for messages and warnings are the same but for the restart;
   `.opal_say_once()`, already in this loop, is a second mechanism for the same aim in the same loop. One of the two could serve
   both (the texts of the set-up and those of the fit).
4. `if (v7) key$outputs <- ...` (line 193) can be part of the `list()` of the key two lines above with
   `outputs = if (v7) ...`, as `phases` is not, because of old checkpoints; a comment says why for phases
   and the same reason does not hold for the new engine, which has no old checkpoints.

## Not checked

Equality with fits made alone and with 0.2.0's engine, checkpoints against damage and other keys, models
without estimates, the tests and mistakes on purpose (reviewer A). The whole suite. `io_yft`. A model
with partitions. 50 scenarios (3, extrapolated). The merge with C1 and with #303.
