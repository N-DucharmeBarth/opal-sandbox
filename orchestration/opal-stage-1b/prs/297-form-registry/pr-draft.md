# One form registry

## What this changes

Every fact about a functional form now has one place, `.opal_forms` in `R/opal-forms.R`: its parameters, its named slots with their starts, bounds and default estimation, its option rows, how many elements it has, and the functions that belong to it. Until now these were spread over seven lists and a number of constant 6s in the verbs, the defaults, setup and the adapter. The other code reads the registry through small functions such as `.opal_form_names()` and `.opal_form_slots()`.

To add a selectivity form, write one entry and its functions. The number of slots is the form's own: a test registers a form with two slots, and one whose number of values comes from its option rows (as a spline's knots will). Both go through `form()`, `parameter_values()` and all of setup's checks with no other code change. Only the 0.2.0 adapter refuses them: it still reads six slots per fleet, and that limit is now stated there.

**No behaviour change.** Tables, messages, engine inputs, objective and gradient are the same as before.

Please check these in particular:

* **`R/` gets 67 lines longer** (20 without comments and blank lines), although the issue hoped for shorter. The lists are gone, but the checks, starts and derived values of each selectivity form are now separate functions instead of branches of a `switch()`, and the registry describes its fields.
* **The curve functions are named in the registry but not called from it yet.** #298 and #299 use them. A form with option rows is called as `f(x, par, options)`.
* **`.opal_growth_curve()` still lists the growth forms**, because it calls 0.2.0's `get_growth()`. #299 removes it. Until then a new growth form needs a change there.
* **Two tests keep the lists from coming back.** They walk the package's functions and fail on a second list of a quantity's forms, or on a constant 6 in a function that handles selectivity. Exceptions are listed in the test with the reason.
* The help page of `form()` now names every form and slot, and a test compares it, and the tables of `CONFIG-SPEC.md` 5.12a and 7.2, with the registry.

**With other open pull requests.** #357 merges without a conflict but reads a list that this change removes; whichever is merged second needs a two-line change in `R/opal-setup.R` (in the notes of this work).

**Checked** on Linux with R 4.6.2:

* Output of 3c0a5322 (this branch's base; `dev` has only documentation since) and this branch compared with `identical()`: 9,930 cases, all the same. They cover the bundled models and the test configurations, `form()` for every quantity and form, `biology()` for every growth form, about 5,000 errors (class and text), `opal_estimates()` on the stored fits, and one new fit.
* The full test suite, and `R CMD check` (no errors or warnings; 2 NOTEs, neither from this change). The files that use the configuration also ran with `OPAL_EXTENDED_TESTS=true`: no failures.
* The reference tests of #307 on a local merge with that branch: all four bundled models are bit for bit equal to opal 0.2.1.
* The setup and registry tests on local merges with #356 and, with the two-line change, #357.

**Not run:** Windows and macOS, the vignettes and the PDF manual. `tests/testthat/_test-times.csv` has no row for the new test file yet, because that comes from the `test-times` artifact of this pull request.

**Sources.** No new method. The registry names the source of each form where its defaults are set: the double normal is Stock Synthesis size selectivity pattern 24 (Methot and Wetzel 2013), the double Richards is Maunder (2025), growth cessation is Maunder et al. (2018), and the Richards growth curve is Richards (1959) in the parameterisation of Schnute (1981) and Stock Synthesis. The full references were already in the help pages of `sel_double_richards()` and `get_growth()`. Starts and bounds are those of opal 0.2.0.

NEWS: none (internal change; nothing a user sees differs except the help page of `form()`).

Closes #297

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [x] `devtools::check()` passes locally (run as `R CMD check`, without vignettes and manual)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (no exported function changes)
- [x] Roxygen documentation regenerated if signatures changed (`form()`'s help page)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HxAj7oAisPXT19tb8
