# #245 string option names: worker brief (wave 3 orchestrator, 2026-12-16)

Issue: upstream #245, text in `../../issue-draft-13-string-option-names.md`. Spec: opal `dev/CONFIG-SPEC.md` (§5, §7, §9). DESIGN.md §2 and §6 (invariant 9: string options resolved once, in setup), §7.
Base: upstream `dev` d121983 or later (contains #239-#244, #246, #285, #243 opal_setup(), and the 0.2.2 fixes #270, #274, #279, #288). Fork branch `245-string-option-names`; sandbox branch `claude/opal-milestone-1-245-string-option-names`.

## Start with an audit (the early design message)
Much of the issue may already be done: the configuration tables (#240/#241/#244) hold names, and #243's setup and the adapter resolve them to engine codes. Before any code, list:
1. Every exported function or argument that still takes an integer option code (e.g. `sel_length()`, `convert_ss3_selex_to_rtmb()`, `convert_rtmb_selex_to_ss3()`, the growth and likelihood helpers). Grep R/, man/, vignettes and the sandbox case studies (`case-studies/*/scripts`, `shared/ss3-to-opal`) for callers.
2. Any configuration table, verb argument or documented example that still holds an integer code.
3. Where each name is resolved to its code today, and whether this happens exactly once (invariant 9).
4. The routed reservations for #245 (`../../gap-routing.md`): R5 `recruitment_distribution`, R6 spline forms and form options, R10 `ageing_error` and likelihood components `age_composition` / `conditional_age_at_length`, R12 initial state, R13 retention/discards, R15 `catch_sd`. For each, say what #243 already did (R/opal-forms.R, stage messages) and what is left for #245, which is name registration only, never engine work.

## Scope
* Exported functions accept names; integer input keeps working for one release with a classed deprecation warning (`lifecycle` if opal already uses it, else a classed `warning`), naming the string to use.
* Names come from the form registry (R/opal-forms.R) or one shared lookup, so later forms such as cubic splines are added in one place.
* No change to engine codes, the model contract or the adapter output: legacy identity (`test-opal-legacy.R`, golden Opakapaka) stays `identical()`.
* Docs and examples use names only.

## Acceptance (issue)
* No integer code in any configuration table, verb argument or documented example.
* Adapter identity holds.
* Each deprecation warning has a test, and each test fails without its change.

## Rules
* Send the early design message, then wait for the orchestrator's answer before coding.
* The contract sweep and fuzz test notes in README "Contract sweep and fuzz tests" apply. Keep the #243 fuzz test's known-failure list empty.
* Push the PR branch only until the pre-PR review; after any review, fixes go to `tmp-*` fork branches only.
* NEWS entry in `pr-draft.md` (deprecations listed). Note any sandbox case-study script that will warn.
