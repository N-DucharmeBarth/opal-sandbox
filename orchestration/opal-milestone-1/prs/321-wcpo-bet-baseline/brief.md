# #321 replace the bundled WCPO bigeye fixture: worker brief (wave 3 orchestrator, 2026-12-16)

Issue: upstream #321, text in `../../issue-draft-24-wcpo-bet-baseline.md`. Investigation: `../../prototypes/wcpo-bet-model/report.md` and its scripts `01`-`09`. `04-evaluate-sc22.R`, `07-legacy-roundtrip-dev.R` and `09-retained15-fixed-dev.R` already rebuild the SC22 retained model on 0.2.1 and `dev`.
Base: upstream `dev` 249d89c or later. Fork branch `321-wcpo-bet-baseline`; sandbox branch `claude/opal-milestone-1-321-wcpo-bet-baseline`.

## Target (checkable)
* A new `data-raw/generate-wcpo-bet-baseline.R` builds `opal_baseline_{data,parameters,map}` and a new `opal_baseline_bounds` from `wcpo_bet_*`. It uses the SC22 "directional_moderate" settings, read from the SC22 cache by the investigation, and sets MFCL's `-1` (fleet 12, step 265) to 0.
* On the new fixture: the objective at the stored estimates is 4087.164083 (to the digits the investigation reports), and a quickstart refit with `bounds = opal_baseline_bounds` reaches the same optimum and passes `opal_check()`. The script must be self-contained: opal-documentation's cache is not available to the package build, so the settings are written into the script. The cache is used only to check against.

## Work
Everything listed in the issue: the data files, `R/data.R` and the Rd files, `get_data()`, `_pkgdown.yml`, NEWS, CONFIG-SPEC §8, and the dev articles (`baseline`, `bet`, `profile`, `lf_benchmark`). Leave the benchmark baseline alone: it is refreshed at the end of the milestone.

## Test changes: the main risk
Swapping the fixture changes expectations in `test-opal-legacy.R` (including `legacy_recompute_exceptions$opal_baseline`), #243's setup and fuzz tests, #246's acceptance tests and others.
* Every changed expectation goes in a table in notes.md: file:line, old value, new value, reason.
* Never loosen a tolerance, remove an assertion or add a skip to make a test pass. If an expectation cannot be re-derived, stop and ask.
* Legacy identity (`identical()` data, parameters and map through the #242 adapter) must still hold for the new `opal_baseline` and for `wcpo_bet`.
* Add a test that the bundled model reproduces 4087.164083 and passes `opal_check()` with its bounds.

## Ask first (send to the orchestrator before deciding)
* Whether to also fix the `-1` in `wcpo_bet_data`, the raw inputs. The investigation calls it optional. #242's `-1` restore must stay tested either way.
* Anything where the SC22 settings cannot be reproduced exactly.

## Rules
* Send a short early design message: the plan for the builder script, the list of affected tests, and the `wcpo_bet_data` question. Then wait for the answer.
* Push the PR branch only until the pre-PR review; after any review, fixes go to `tmp-*` fork branches only.
* Run the full suite with NOT_CRAN=true and OPAL_SOURCE_ROOT set, and R CMD check, before reporting ready. NEWS entry in pr-draft.md.
