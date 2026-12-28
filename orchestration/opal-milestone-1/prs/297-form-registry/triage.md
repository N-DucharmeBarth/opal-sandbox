# Triage of the Gemini review of #297 (81f25afe), top-level orchestrator, 2026-12-23

No valid configuration, import or fit changed. All findings accepted.

| Finding | Ruling |
| --- | --- |
| B1 `growth_k_multiplier` registered on all growth forms | accept; reproduced on `io_yft` for Richards and cessation: setup passes, `opal_obj()` stops. On `dev` too, so not new. Move it to von Bertalanffy as proposed. A row written by hand for a form that does not use it must be reported by setup, by name |
| B2 a selectivity form without a location slot stops setup | accept |
| S1 option rows: estimate, index, group | accept all three |
| S2 parameter shared by a later and a current form | accept |
| S3 start values clamped to 6.9 | accept; starts of the existing forms stay identical |
| S4 optional parameters of counted forms | accept |
| S5 growth form without a 0.2.0 code | accept |
| S6 objects built at load time | accept: read when called. No `Collate` field |
| N1 to N4 | accept |
| Header: kinds, width checks, callback signatures, parameter name | accept all four; it is what a scientist needs to add a form |
| Question 1, several location slots | assert exactly one location slot when `never95` is used; revisit with a form that needs two |
| Question 2, `estimate` of the spline values | with #305 |
| Question 3, catchability branch in the adapter | accept (`setup_option`) |
