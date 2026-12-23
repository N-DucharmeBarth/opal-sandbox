# #379: say when opal changes a model (brief, 2026-12-23)

Base: `upstream/dev` b2fa93c0 or later. #369, #297 and #348 are open and touch the same files but not the same functions: rebase when they merge. Fork branch `379-silent-changes`; notes, `pr-draft.md` and `test-reconciliation.md` in this folder on sandbox branch `claude/opal-milestone-1-379`.

## Read first
`CLAUDE.md`; `opal-patches/ORCHESTRATION.md` ("Current rules" and the worker prompt); the issue (`../../posting-2026-12-23/issue-silent-changes.md`); the reproductions (`../../audit-2026-12-23/reproduce-*.R`); opal's `dev/DESIGN.md` sections 2 and 5-7; `dev/CONFIG-SPEC.md` 5.9, 6.2 and 9.

## Scope
The five points of the issue, and the outdated CONFIG-SPEC sentences of L26 in `../../audit-2026-12-23/milestone-lists.md`.

## Rules and points to look out for
* **Correct models do not change.** Imported 0.2.0 models (`opal_from_legacy()`, legacy preset) keep tables, inputs, objective and gradient bit for bit, also where they hold a fixed zero deviation with an adjustment of 1 (invariants 4 and 5): they get the message only.
* **Point 1**: names each parameter of the fit without a row (and the elements, where only some are missing). Once per call. Nothing is added to the configuration on its own. The help says how to add the rows. Check initial F, initial deviations, theta and index terms.
* **Point 2**: the rule is that of #359: fixed at 0, b = 0; fixed at another value, the b given. `initial_state(deviations = <numbers>)` with some zeros: element by element. When a deviation is freed again (`estimate = TRUE`), its b must not stay at 0 unnoticed: say in the design message what the verb does.
* **Point 3**: only priors of origin default, only when `init` changes, by the same rule that wrote them (mean, scale, transform; mirrored and shared rows; several versions). Check the double call and `init_from()`: decide there whether default priors move with values taken from a fit. Centring a prior on a fitted value uses the data twice, so it should not; give the default you choose and why in the design message.
* **Point 4**: a message, once per object, only when the bundled map or bounds were expected and could not be used.
* Messages in fishery terms, with a call that runs as printed. Ids in CONFIG-SPEC section 9; no message twice.
* Which articles and examples now print something new: list them.

## Procedure
Sonnet worker and a separate Sonnet test author. One early design message (the rule for each point, message texts, the two open choices above); go on with the stated defaults. Tests that fail on `dev` for each point. Before "ready": full suite, extended tests for what changed, `R CMD check`, memory cases, re-render the articles that change. Then one Opus review, Gemini, fix check by the same reviewer. NEWS in `pr-draft.md` only. "Closes #379".
