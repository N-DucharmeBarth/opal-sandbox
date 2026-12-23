## Why

opal's engine is held to a strict readability standard (DESIGN section 2, principle 2). The code around it (configuration, setup, building, fitting and checking) is held to "clear and correct" only, and the project lead finds it hard to read. New contributors meet that code first. This issue makes it easier to follow **without changing any behaviour**.

It waits until stage 1b is complete. Stage 1b removes the 0.2.0 adapter (#309) and changes what setup checks, so work done now would be done twice.

## Where it stands (`dev`, 23 December 2026)

* 13 files hold the configuration, setup, building and fitting code: about 14,600 lines.
* `opal_setup()` itself already reads as a list: phases, each with its named checks. The checks are the hard part.
* 46 functions are longer than 60 lines. The longest:

| Function | Lines | Does |
| --- | --- | --- |
| `weights()` | 222 | verb |
| `.opal_check_structure()` | 207 | table checks |
| `.opal_config_biology()` | 202 | biology rows |
| `opal_fit()` | 199 | fitting |
| `.opal_form_defaults()` | 167 | rows of a form (changes with #297) |
| `opal_check()` | 162 | checking a fit |
| `.opal_adapter_parameters()` | 160 | goes with #309 |
| `.opal_setup_check_row_counts()` | 138 | setup check |

Lines are a sign, not the goal: a long function that reads from top to bottom can stay.

## Proposal

**1. A short review first**, in two parts, before any code changes.
* A fresh Claude session that has not worked on opal reads every file and writes down what is hard to follow and why, with a proposed order of work.
* A person tests that list, because a language model follows dense code more easily than people do. The project lead, or better a stock assessment scientist who knows R but not this code, takes two or three small tasks (for example "find where a missing catch is reported" or "say what happens between `opal_fit()` and the fitted object") and notes where they get lost. An hour or two is enough.

Where the two disagree, the person's experience counts. The project lead agrees on the order of work.

**2. Setup.**
* The simple rules (allowed values, required rows, counts, references) become one table: id, phase, what is checked, message. The rules then read as a list, and match the message catalogue in CONFIG-SPEC section 9 one to one.
* Rules that need real logic stay functions, one rule each.
* One file per phase instead of `opal-setup.R` (1,835 lines).

**3. Building, fitting and checking** (`opal-fit.R`, `opal-object.R`, `opal-lifecycle.R`; 3,900 lines). To be proposed by the review. Likely: `opal_fit()` and `opal_check()` as a sequence of named steps, and separate files for the fitted object, for saving and loading, and for checks.

**4. Rules for this code**, for CONTRIBUTING, from what the form registry (#297) and its reviews showed:
* One place per fact. Collecting the facts about each functional form also exposed one that was wrong: growth multipliers were allowed for forms that cannot use them.
* An error is not swallowed silently. A `tryCatch()` around a message had hidden that problem until the model was built.
* A file or table that others extend says at the top what an entry needs, with the allowed values.
* Nothing depends on the order in which files load.
* Short names of helpers say what they mean without looking them up.

**5. Names that a reader had to look up**, collected as we meet them:
* `one()` in `.opal_parameter_spec` (`R/config-parameters.R`) becomes `single_value()`: parameters with one value per version, fleet or index. Its field `single` and the comment above follow.

## Not in scope

* The engine (`opal_model()` and the process functions) and its own standard.
* User-facing functions, arguments, messages, tables and results.

## Acceptance

* The review and the agreed order of work, before code changes.
* One pull request per file group, each only moving or splitting code, so that a reviewer can compare it with the old code.
* Objectives, gradients, tables and messages of the bundled models identical; no existing test changes, apart from tests of internal functions that moved.
* Setup and build times within the benchmark limits.
* The same tasks, done again by a person who did not write the code, are easier than before.
