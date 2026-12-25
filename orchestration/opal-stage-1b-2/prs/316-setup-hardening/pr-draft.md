# opal_setup() reports every problem at once (#316)

## What this changes

`opal_setup()` now reports all the problems of a phase together in the format and structure phases, for composition bins and for duplicated keys, which stopped at the first one. One mistake is still one problem: a check that needs what an earlier one found broken is not made. A single problem keeps its class and text. `opal_config()` still stops at the first problem.

The index observation terms are checked for every index. The parameters of a data component are one list (`parameters` in `.opal_likelihood_components`), read by the rule for unused data. The fuzz test has targeted edits, alone and in fixed pairs, on both presets.

Not here: shared labels across quantities (item 4 of the issue), which waits for #309.

NEWS entry:

> `opal_setup()` now reports every problem at once: all bad settings and tables, all wrong rows of the structure tables, every duplicated key, and every fleet whose composition bins do not fit the model grid. An index without its observation term rows is named for each term (#316).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

The four bundled models and a default-preset configuration of `io_yft_obs` give identical configurations, setup objects, messages, new-engine inputs, objectives and gradients before and after.

## Checklist

- [ ] `devtools::check()` passes locally (not run; tests run file by file, below)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (no exported signature changed; `opal_setup.Rd` text updated)

Behaviour changes: a model that only the new engine can build (`setup_new_engine_only`), with index term rows for some indices but not all, was accepted by setup (and refused by `opal_obj()`); setup now refuses it. A target on a setting gave two problems and now gives one.

## Tests

Every test file, one at a time per process, two at a time: 167 files, 44715 checks, 0 failed, 0 errors, 32 skipped. The files that touch the changed code were run again after the last commit. New tests in `test-opal-setup.R` fail on `dev`. The fuzz test has 0 known failures and 511 checks; alone it takes about 90-100 s, as before (94 s).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
