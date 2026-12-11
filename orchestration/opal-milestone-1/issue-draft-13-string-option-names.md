Part of milestone "Configuration contract and stage 1a" (dev/DESIGN.md §6 invariant 9, §8.1 stage 1a).

## Goal

Replace today's integer option codes with string names at every user-facing level.

## Scope

* Codes in today's data list: `sel_type_f` (logistic, double normal, double Richards), `sel_basis_f`, `removal_switch_f`, `cpue_switch`, `lf_switch`, `growth_model`, `growth_sd_model`, and any others the specification lists (#{{W0}}).
* Configuration tables hold names; resolution to the engine's codes happens once, in setup and the adapter (#{{W5}}, #{{W6}}).
* Exported functions that take a code (e.g. `sel_length()`, `convert_ss3_selex_to_rtmb()`, `convert_rtmb_selex_to_ss3()`) accept names; integer input keeps working with a deprecation warning for one release.

## Acceptance

* No integer code in any configuration table, verb argument or documented example.
* Adapter identity (#{{W5}}) still holds.
* Deprecation warnings tested.

## Dependencies

#{{W0}}, #{{W4}}

## Design note

Invariant 9; §7 (room for new named forms such as cubic splines and user-registered forms). Deprecating rather than removing keeps sandbox case studies and saved scripts working.
