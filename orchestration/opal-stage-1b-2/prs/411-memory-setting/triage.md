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
