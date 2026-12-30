# #301 B1: triage of Gemini's review (head 643c1c17)

I ran 1, 2, 3 (two of its cases), 4, 5, 7.1 and the first design question at 643c1c17: all as reported. 6, 7.2, 8, 9, 10 and 11: by reading or as reported; the worker reproduces each before fixing it.

| # | Gemini | Ruling |
|---|---|---|
| 1 | blocking | **Fix**; should-fix by weight (needs a list with a class of its own, and no wrong number comes out). The gate looks into every list that is not itself one of opal's objects or a data frame, also nested ones. Must stay cheap for large lists and never evaluate an environment. |
| 2 | blocking | **Fix, most important.** Under the legacy preset the new engine keeps two conventions of 0.2.0 that can bias a fit, without 0.2.0's warnings: samples in steps without catch are compared with a flat composition (`composition_no_catch`; io_yft: 69 of 1,114 length samples), and observed fish outside the size range are pooled where predicted ones are dropped (`setup_truncate_tails`). Same ids, same texts, same numbers as 0.2.0 for the same configuration, once each; none under the default preset; nothing new or doubled with `engine = "0.2.0"`. **Then compare the messages of both engines, id by id and text by text, for every bundled and test model and both presets, and explain each difference in `notes.md`**: this is how the gap should have been found. Make it a test. |
| 3 | should-fix | **Fix**: advice for the models concerned, in lists too, and any of several. Whether 0.2.0 can run a model: try its adapter, only once the gate is stopping, without messages. |
| 4 | should-fix | **Fix** both. |
| 5 | should-fix | **Fix** in `opal_setup()`, so that the setup and the object hold the same configuration; no change for the default engine's result. |
| 6 | should-fix | **Fix.** |
| 7 | should-fix | **Fix** both. |
| 8 | should-fix | **Fix**; run the advice in a test. |
| 9 | should-fix | **Fix** the four warnings (`scale`) with a check at least as strict. The file is written for part B2 ("Needs part B2"), where the settings are tested (R8): say in the test's name what is checked now, note the rest for B2. |
| 10 | nit | **No change**: no function of today is concerned, and `test-object-v7.R` compares with `codetools::findGlobals()`, so it fails the day one is. |
| 11 | nit | **No change** for form-only parameters: #384, noted in OPEN-ITEMS. The two messages held back without a condition: check with 2 that no model loses them on either engine. |
| D1 | question | Order of rows changes the identity though not the model. **Kept**: the safe side (never one identity for two models). R5 says so. Look again in B2, where identities decide what can be compared. |
| D2 | question | The checksum warning three times with `rebuild = TRUE`: as in 0.2.0; #309, in OPEN-ITEMS. |
| D3 | question | Making the inputs again skips the checks of `opal_setup()`. **Fix the part that can mislead**: a `config_format` newer than the installed opal knows stops there, with the text of `setup_config_format`. The other checks are intended to be skipped: the inputs are what is compared. |

With these: W1 (the floor in `.opal_same_values()`, see `triage.md`) and the comments "until #301" in six test files (`review.md`).

## After the fixes (680575d5, with dev 07db2d71 merged: **cc06414a**, frozen)

* The worker's own way for finding 5 (`.opal_drop_readr()` instead of `.opal_sanitize_tables()`, which reorders attributes): accepted, with the reason given.
* Observed bins narrower than the model's: 0.2.0 warns, the new engine does not. No wrong number, the sharing by width is the same: into `issue-draft-03-setup-gaps.md` (point 6), not into this pull request.
* To check: the usual reviewer, the difference 643c1c17 to cc06414a.

## Check of the fixes (usual reviewer, 680575d5): nothing blocks

* **X1, fix:** the advice of the gate may cost a second or two, not minutes: stop at the first object that 0.2.0 cannot run, try at most one adapter per different configuration, and at most three in all. If some were not tried, the advice does not promise that 0.2.0 runs them.
* **X2, fix:** a runtime of a model that only the new engine runs gets advice that holds. A runtime has no configuration, so the sentence can be conditional ("if the 0.2.0 engine can run this model") or leave the advice out.
* **X3, fix now:** the class of a table (base, tibble, readr) is left out of the identity, as with 0.2.0. Before any release stores such objects it costs nothing. The type and values of columns stay in.
* Tibble list columns: no change; a message lost from both engines: other tests check each message by itself.
