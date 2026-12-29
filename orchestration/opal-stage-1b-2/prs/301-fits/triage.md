# Triage of the two reviews of part B2 of #301, head a857378b

"U" = `review.md`, "F" = `review-design-and-break.md`. Neither found anything blocking. Fixes on top of a857378b.

| Point | Ruling |
| --- | --- |
| U S1 check judges the start | Test as proposed (start at B0 = 120 fails `opal_diagnose()`, the fit passes, `max_harvest` is the fit's) |
| F1 advice for another start | Fix: the message names `opal_fit(x, start = )` for a start and `parameter_values()` for a change of the model, and says that under the default preset the latter moves the default prior. Look for the same advice elsewhere (messages, help) |
| F2 nothing free | A classed error before the optimiser on the new engine, in plain words, that names `opal_report()` and `opal_diagnose()` for the values at the start. No fit without estimates here; part C evaluates such grid and profile points itself: put it in ENGINE-SPEC as *(proposed)* |
| F3 two paths to attach | One path: both engines call the shared check functions. The existing test then replaces those and must still notice what it did before. The refusals of 0.2.0 stay the same, compared before and after |
| U N1 `scale = 1` | Fix with a small helper that compares absolute differences, in every spec file of #301 |
| U N2 three unnoticed mistakes | Tests for all three |
| U N3 stale name | Fix |
| U N4, F7 | One or two sentences in the help of `opal_diagnose()`: a fleet with less than about 1 unit of vulnerable stock, and a rate from about 0.992 up, can fail though the fit is sound. The warning's advice names the first case |
| U N6, F6 | Fix the texts so that a copied call works; both engines |
| F9 table printed twice with no catch | Look which engine does it; if only the new one, or simple to stop, fix |
| U N5, F4, F5 | Not taken: the rule and text of both engines today; F5 is the design |
| F8 names of 0.2.0 in message code | Not now: goes with the end of the old engine (#309); on the open list |

**Texts to correct.** `notes.md` and `pr-draft.md` say `wcpo_bet` converges on neither engine. F: with the inputs bundled in opal it converges on the new engine (92426.928411, five orders of the parameters). Say which inputs do not converge, and fit the bundled ones on both engines for the table.

**EPO bigeye, two minima.** Test the explanation directly: fit the new engine's tape with the parameters in 0.2.0's order, and 0.2.0's in the new order. Write down what comes out, also when it does not confirm the explanation; the words "depends on the order" become "rounding, which the order changes".

Before handing back: affected files, whole suite with extended tests, `R CMD check`, new-engine files on R 4.5.3, mistakes on purpose for each fix, default engine compared with 103bd2cf. Then the usual reviewer checks F's fixes and the Fable reviewer U's and its own.

# Second round, head f85e1f80 ("U2" = check in `review.md`, "F2" = check in `review-design-and-break.md`)

| Point | Ruling |
| --- | --- |
| U2 C1, F2 A: "no runtime with random effects only" | Both ran it: not true in general, the inner optimisation of the test's model fails because its recruitment weight is 0. Correct ENGINE-SPEC, CONFIG-SPEC, the comment and `notes.md`; the error names `opal_report()` and `opal_diagnose()` here too; test with recruitment weight 1, and the case of weight 0 as it is |
| U2 C2: false warning on a shared parameter with weights 1 and 0 | Fix: compare parameter and map level. See whether 0.2.0's path has it too; if so fix it on both and say so in the PR text and NEWS. Test: no warning when one user of the value has a weight, a warning when none has |
| F2 B: EPO bigeye | Take the report's wording: flat valley at 6169.818, at least one sharp place where optimisers stall (6176.95). Both engines agree at each point that was compared |
| U2 C3, F2 nit: phases advice | The list must be right when copied, also when no phase 1 remains or a random effect holds a middle phase; if it cannot be made in general, describe the rule and give no list |
| U2 C4: five unnoticed mistakes | Tests for all five; the bias adjustment with an order that is not its own reverse |
| F2 nit: an empty `opt` attaches | Refuse it with `opal_fit_nothing_estimated` |
| F2 nit: long line | Fix |

Before handing back: affected files, whole suite, package check, the default engine against 103bd2cf. The usual reviewer looks at the difference only.

# Third look (difference f85e1f80..0d27ad28), by the orchestrator

D1, D2: the sentence in ENGINE-SPEC corrected. D5: tests for the three mistakes in 0.2.0's function; each now fails them (checked by making the mistake). D3, D4: on the list in `OPEN-ITEMS.md`; no result is wrong. Head frozen for Gemini: 42470ee1.
