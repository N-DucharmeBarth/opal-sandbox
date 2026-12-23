# One form registry

## What this changes

Every fact about a functional form now has one place, `.opal_forms` in `R/opal-forms.R`: its parameters, its named slots with their starts, bounds and default estimation, its option rows, how many elements it has, and the functions that belong to it. Until now these were spread over seven lists and a number of constant 6s in the verbs, the defaults, setup and the adapter. The other code reads the registry through small functions such as `.opal_form_names()` and `.opal_form_slots()`.

To add a selectivity form, write one entry and its functions. The number of slots is the form's own: a test registers a form with two slots, and one whose number of values comes from its option rows (as a spline's knots will). Both go through `form()`, `parameter_values()` and all of setup's checks with no other code change. Only the 0.2.0 adapter refuses them: it still reads six slots per fleet, and that limit is now stated there. It also names a growth or catchability form it cannot run.

Tables, messages, engine inputs, objective and gradient are the same as before, with **two exceptions**. No model that ran before changes.

* **An invalid `growth_model` in `opal_from_legacy()`.** A number was read as a position in the old list (`1` gave von Bertalanffy) and a factor by its code, although 0.2.0 accepts neither; an unknown name stopped with "subscript out of bounds". All of them now stop with the classed error `opal_legacy_argument`, which names the valid values.
* **K multipliers with Richards or cessation growth.** The engine takes them with von Bertalanffy growth only. `form()` kept their rows, `opal_setup()` passed, and `opal_obj()` stopped (also on `dev`). Now `form()` removes the rows with a message, and setup reports rows written by hand.

Please check these in particular:

* **`R/` gets 182 lines longer** (93 without comments and blank lines), although the issue hoped for shorter. The lists are gone, but the checks, starts and derived values of each selectivity form are now separate functions instead of branches of a `switch()`, and the registry describes its fields.
* **The curve functions are named in the registry but not called from it yet.** #298 and #299 use them. A form with option rows is called as `f(x, par, options)`.
* **`.opal_growth_curve()` still lists the growth forms**, because it calls 0.2.0's `get_growth()`. #299 removes it. Until then a new growth form needs a change there.
* **What the two guard tests catch.** They fail on a second list of a quantity's forms (in `c()`, `list()`, `switch()` or a data object, however nested), and on a constant 6 in a function that handles selectivity. They do not catch a chain of `if (form == ...)`, a 6 kept in a data object, or a second list of slot or parameter names. Exceptions are listed in the tests with the reason.
* **Adding forms of other quantities.** A growth or catchability form whose own rows `form()` must write also needs code in `.opal_form_defaults()`; only selectivity forms need nothing but their entry and functions.
* The help page of `form()` now names every form and slot, and a test compares it, and the tables of `CONFIG-SPEC.md` 5.12a and 7.2, with the registry.

Setup's new check for a missing length grid (#357) used one of the removed lists. It now reads the registry; the change is included here.

**One commit changes `dev/ENGINE-SPEC.md` only** and has nothing to do with the registry. It corrects the engine specification merged in #375: in legacy models a recruitment deviation shared by m time steps is counted m times, so in fits with random effects and MCMC its standard deviation is `sigma_r / sqrt(m)` and its bias adjustment 1/m, not 1. The Gemini review of #376 found this. The commit also names #298 for compositions in steps without catch, removes a row that is out of date, and lists #377.

## Checks and sources

**Checked** on Linux with R 4.6.2, at e52c3cc4 on `dev` b2fa93c0. Every number has this base, except the last item's:

* **Full test suite with the extended tests** (`OPAL_EXTENDED_TESTS=true`): 0 failures, 15,961 checks passed. No extended test was left out. Four tests were skipped: the benchmark (run separately, below), the two self-tests of the Opakapaka simulation, which have their own switch, and one that needs an installed package and runs in R CMD check.
* **R CMD check** (no vignettes, no manual; the suggested package `quarto` was not installed): 0 errors, 0 warnings, 2 NOTEs, neither from this change (`.renvignore`, and `tail` in `.opal_composition_grid_width()`).
* **Same output as `dev`:** of 9,966 captures of tables, messages and engine inputs, 9,958 are identical. The other 8 are Richards or cessation growth with K multipliers, as intended. No capture has an invalid `growth_model`; a test covers it.
* **Reference tests against opal 0.2.1:** all four models reproduce it (Opakapaka, IO YFT, opal_baseline, WCPO BET), nothing skipped.
* **Memory, the 8 cases that build data, configuration, import, setup or model inputs:** all pass against the committed baseline on `dev` and here. Allocation is 1.000 to 1.008 times `dev`, object sizes are the same. Peak memory is 0.86 to 1.04 times, except `io_yft_config`: 1.33 times (331 against 248 MiB, committed baseline 357); four repeats before the last small fixes gave about the same. It allocates the same amount, and in ten runs outside the benchmark, with the memory in use at the start varied, neither version was consistently higher, so this looks like the timing of garbage collection.
* **Time of `opal_setup()`:** no difference beyond noise. Opakapaka: fastest of 25 calls 0.159 to 0.166 s here and 0.156 to 0.162 s on `dev`, in three processes each. IO YFT: 5.8 and 6.2 s here, 5.7 and 6.0 s on `dev`.
* **Before the fixes of the second review** (63aef5b0 on 1e212697, whose `R/` equals b2fa93c0's): all 25 memory cases passed, and the six timing cases of pull request CI showed no regression by the gate. The fixes change no engine code, so these were not repeated.

**Windows:** the second review ran the five test files of the change and R CMD check without tests on Windows 11 with R 4.6.2, at 81f25afe (before its fixes), without failures.

**Not run:** macOS, the full suite on Windows, the vignettes and the PDF manual. `tests/testthat/_test-times.csv` has no row for the new test file yet, because that comes from the `test-times` artifact of this pull request.

**Tests.** 22 of the tests in `test-form-registry.R` were written from the specification by a separate author, without reading the code (their own commit). The tests of the second review's fixes fail on the code before them.

**Sources.** No new method. The registry names the source of each form:

* Double normal: Stock Synthesis size selectivity pattern 24 (Methot and Wetzel 2013; full reference in the help of `get_growth()`).
* Double Richards: Maunder (2025), an unpublished technical note of 19 November 2025 (help of `sel_double_richards()`).
* Growth: Maunder et al. (2018) for growth cessation; Richards (1959) in the parameterisation of Schnute (1981) and Stock Synthesis for the Richards curve (help of `get_growth()`).
* The reserved spline forms and options: the gradients at the end knots come from Stock Synthesis selectivity pattern 27; the non-decreasing form and the options for zero and constant selectivity come from MULTIFAN-CL (fish flags 16, 75 and 3).
* Starts and bounds: opal 0.2.0.

## Open points

For later issues; nothing is built here:

1. **Options a form needs besides the one that sets its number of values** (#305). Setup requires only the counting option, such as the knots. Should an entry say which other options are required, and how many rows each has?
2. **Default priors of forms counted by option rows** (#305). They get none, also under the default preset; forms with named slots get theirs from the kind of slot. Should the entry carry them, or the default prior rules?
3. **Starts of new forms of other quantities** (#299). A new growth form's own parameter is not written from its entry; `form()` asks for it. Is that left to #299?

NEWS: none (internal change; a user sees only the help page of `form()` and the clearer messages above).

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
