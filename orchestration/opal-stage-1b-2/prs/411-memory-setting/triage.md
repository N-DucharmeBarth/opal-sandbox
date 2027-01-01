# Rulings on the review of #411 (eaeaf5bf), 2026-12-31

The code is right. The advice is not: on Opakapaka switching the compression off gains nothing in a fit (95 and 94 s) or two starts (197 and 189 s). Help, draft and NEWS say what was measured; the limit of the message 4 GB; a chain with `laplace = TRUE` is timed. **For the user in the evening: is the setting still wanted?**

## Timings for the question "is the setting still wanted?" (2027-01-01, UTC)

| Opakapaka, 75 random deviations | saving | not saving |
|---|---|---|
| one fit, reviewer's machine | 95 s, 0.8 GB | 94 s, 4.5 GB |
| one fit, hosted machine 1 | 87 s | 93 s |
| one fit, hosted machine 2 | 269 s | 175 s |
| two starts | 197 s, 0.9 GB | 189 s, 6.3 GB |
| one chain, `laplace = TRUE`, 150 iterations (one pair, side by side) | 4,317 s, 0.7 GB | 3,503 s, 3.2 GB |

To ask: keep the setting, for long chains, with these numbers in the help; or leave it out (worker's view). The clearer message of today's engine comes in either case.

**User, 2026-12-31 (Hawaii), with these timings: keep the setting as an option.** Next: whole suite and check of 7cde8563, then Gemini too (user: "We can do 5 Gemini reviews"), then a pull request after 441.

## Check of 7cde8563 (2027-01-01, UTC)

A (message 4 to 35 times), B ("on most machines tried", not "only long chains gain"), C ("up to Inf built models"): fix all three now, before Gemini (user: "You can do the fix now"); the prompt then gets the new head. The message comes once for each model and session, as in eaeaf5bf, with its test.

## Gemini's review of e86f91af (`gemini-review.md`), 2027-01-01 (UTC)

1 to 3 read in the code by the orchestrator: as described. Only with the setting switched off; the default way is clean.

| Finding | Ruling |
| --- | --- |
| 1 `opal_mcmc()` tapes Hessians without the compression that it does not use, and keeps two | **Fix.** `opal_build()` inside `opal_mcmc()` always saves memory, and so does the evaluation object of joint sampling, which has no use for the Hessian. Only the object that `laplace = TRUE` samples follows the setting: one copy in the session, one in each process |
| 2 random vectors whose elements are all fixed | Fix with `.opal_obj_has_random()` |
| 3 when the message comes | Other than proposed: by model, a grid of 20 members would say it 20 times. Once in a session, and again only when a later model needs clearly more (10%) than was said. Recorded after the limit of the cache is read. The cost of counting the operations is small beside the taping: stays |
| 4 a wrong value of the option fails the check of a good fit | Fix: checked before, like the engine's inputs |
| 5 tests that can pass for nothing | Fix all four |
| 6 a user's own sampler with `laplace = TRUE` | Fix, if it is the same wrapper in one place; rename it |
| 7, 8 wording of advice and help | Fix |
| 9 residual helpers outside the tape settings | Not reachable by users before #312: OPEN-ITEMS |
| Question 1: name the setting when chains fail while it is off | Yes, one clause |
| Question 2: the message speaks of a fit also in MCMC | Stays: one text, and the number is that of a fit |
