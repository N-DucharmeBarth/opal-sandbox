# opal_setup() reports every problem at once (#316)

## What this changes

`opal_setup()` now reports all the problems of a phase together in the format and structure phases, for composition bins and for duplicated keys, which stopped at the first one. One mistake is still one problem: a check that needs what an earlier one found broken is not made. A single problem keeps its class and text. `opal_config()` still stops at the first problem.

A duplicated `partitions` row or other key, or an NA `timing$process` or `versions$quantity`, is one problem. A missing `parameters$origin` and a partition or group name that is not text in the session's encoding ended in an R error and no longer do. A name with an accent, as `read.csv()` gives it in a UTF-8 session, works.

A wrong step in `version_map`, or a wrong sex or area in `partitions`, no longer hides a missing version of another quantity. A mistake in `parameters` is not reported again for the `phases` rows that name the element. Data that `opal_data()` refuses no longer end the checks of the other tables.

The index observation terms are checked for every index (for a model only the new engine runs, every index in use). The parameters of a data component are one list (`parameters` in `.opal_likelihood_components`), read by the rule for unused data. The fuzz test has targeted edits, alone and in fixed pairs, on both presets; it also bounds the number of problems of one edit and builds pairs of harmless edits.

Not here: shared labels across quantities (item 4 of the issue), which waits for #309; checks that `dev` lacks too, found in review (a follow-up issue).

NEWS entry:

> `opal_setup()` now reports every problem at once: all bad settings and tables, all wrong rows of the structure tables, every duplicated key, and every fleet whose composition bins do not fit the model grid. An index without its observation term rows is named for each term. Partitions and partition groups can have names with accents that come from a CSV file (#316).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

The four bundled models and a default-preset configuration of `io_yft_obs` give identical configurations, setup objects, messages, new-engine inputs, objectives and gradients before and after.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` on the last commit, without vignettes, tests run apart: no error or warning, 2 notes that `dev` has or that come from the checkout)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (no exported signature changed; `opal_setup.Rd` text updated)

Behaviour changes: a model that only the new engine can build (`setup_new_engine_only`), with index term rows for some indices but not all, was accepted by setup (and refused by `opal_obj()`); setup now refuses it. A missing index term row is now reported in phase "counts" (it was "inputs"), with a new text naming every index. A target on a setting gave two problems and now gives one, as does an NA `tails`, `distribution`, `add_to_comp` or element index. An NA `timing$process` is `setup_option` naming the column (it was `setup_reference` on a row of NA). A `timing$process` that is no name of one was ignored, or reported as a missing timing; it is now `setup_option`. A column of dates or time differences where a number is expected is `config_structure`. A `calendar` that is a tibble is accepted.

## Tests

Every test file, one per process: 167 files, 44,998 checks, 0 failed, 0 errors, 32 skipped: the extended tests and those that need an extra library or are switched on by hand. After that run one condition of the check of `phases` changed; the 64 files that use `opal_setup()` or phases passed again on the last commit. Reviewed by Claude and by Gemini. The new tests of the refused and collected cases in `test-opal-setup.R` fail on `dev`. The fuzz test has 0 known failures and 709 checks, about 100 s (94 s on `dev`).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
