## Why

A user, a developer or an AI agent should be able to add a functional form (a selectivity curve, a growth curve, a stock-recruit relationship, a natural mortality at age) by following one page, without knowing the rest of opal. The form registry (#297) makes this possible for selectivity: one entry and its functions. The knowledge of how to do it is only in the comments of `R/opal-forms.R`.

DESIGN section 7 already keeps room for forms that a user registers.

## Where it stands

| Quantity | To add a form today | Still missing |
| --- | --- | --- |
| Selectivity | one registry entry and its functions; the verbs, starts, priors, setup checks and outputs follow | an engine that runs it (#298, #299) |
| Growth | an entry, a branch in `get_growth()`, and code in `.opal_form_defaults()` for its starts | the engine calls the function named in the entry (#299); starts from the entry |
| Growth variability, stock-recruit, natural mortality, maturity and others | only the names of the forms are in the registry; the calculation is in the engine, or the user gives a vector | a function per form with a fixed set of arguments, for example Ricker recruitment or natural mortality from length (Lorenzen) |

## Proposal

**1. A tutorial**, "Add your own form", for people and agents, with complete examples that run when the site is built:
* selectivity: a two-parameter curve with named slots, then one whose number of values the user sets;
* growth, stock-recruit and natural mortality: one worked example each.

Each example goes through the same steps:
1. the curve as an R function, with its equation, units and source;
2. what automatic differentiation needs (no `if` on an estimated value, smooth functions, safe limits), with a check of the gradient;
3. the entry: names, kinds and units, starts, bounds, what is estimated, priors;
4. the checks that `opal_setup()` should make for it;
5. using it: `form()`, `parameter_values()`, setup, fit, outputs and plots;
6. testing it: a known case by hand, and data simulated and refitted;
7. contributing it to opal: tests, help and credit for the source.

**2. A reference table** beside it: every field of an entry, its allowed values, and the arguments that each function gets, per quantity. A test compares the table with the code, so that it stays true. It says plainly which quantities can be extended and which cannot yet.

**3. Forms from a user's own script, then into opal** (decided 2026-12-23). An exported function, working name `opal_register_form()`, takes the quantity, a name, the function and the same fields as a registry entry. Nobody has to edit or rebuild opal to try a form.
* It checks the entry and the gradient of the function, and says what is wrong. It does not replace a form that opal has.
* Configurations, setup messages, fits, summaries and plots mark the form as the user's own, so that an assessment can be restricted to reviewed forms.
* A saved fit holds the form's name and a fingerprint of its function. When the form is not registered, or has changed, reading or rebuilding the fit stops with a message that says which form is needed. opal never runs code stored in a file.
* Parallel runs (`opal_multistart()`, MCMC chains) get the form in every process.
* **Contributing it**: the same function and entry move into opal through a pull request, with tests, help and credit. The tutorial ends with this step.

**4. A short skill for agents**, pointing to the tutorial and the reference table, with the checks an agent must run and report. No second copy of the rules.

## Order

* The selectivity part after stage 1b, best together with the splines of stage 5 (#305), which are the first real test of the steps.
* Growth and natural mortality when stage 8 moves them to the common helper. Stock-recruit when its relationship is a function of the registry.
* Until then, new process functions in the engine get a fixed set of arguments, so that they can be named in the registry later.

## Acceptance

* Someone who has not worked on opal, and an agent with only the tutorial, each add a working selectivity form; where they got stuck is fixed.
* The examples run in the site build, and their gradients are checked.
* The reference table is compared with the registry by a test.
* A form from a script and the same form in the package give the same objective and gradient, at the same speed.
* A saved fit with a user's form: read with the script, without it, and with a changed function.
