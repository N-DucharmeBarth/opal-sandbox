# Triage: Gemini consistency review of DESIGN (PR 367) and ENGINE-SPEC (#296)

Report: `gemini-review.md`. Read against DESIGN 52b9f1d4 and ENGINE-SPEC 7697b614 by the orchestrator, 2026-12-22. "Accept" means the conflict is in the text; numbers from Gemini's own runs are not re-run unless stated.

| ID | Verdict | Where | What to do |
|---|---|---|---|
| B1 | Accept, DECISION 1 (was queued). The rounding bias is confirmed by my own test. New: a floor on the data is mostly rounded away, and leftover fish go to the first bins | user; ENGINE-SPEC, #300 | Fit unrounded data under the default preset (recommended). #363's recovery test depends on it |
| B2 | Accept | ENGINE-SPEC R32, R54, R7 | Guard sum(y) = 0; name the third purpose "simulation" |
| B3.1 | Accept, my error: b = diag(M M'), without sigma_R^2 | DESIGN 5.4 | Correct |
| B3.2 | Accept: after opal_mcmc() on a penalised fit, posterior quantities would be computed with the ramp, not b = 1 | ENGINE-SPEC R35, R25, R9 | The draws carry the mode; everything that reads them uses it |
| B3.3 | Accept, DECISION: b of a deviation fixed at a value other than 0. Same question as 359 S1 | user; R35, #359 | Recommended: keep its supplied b; b frozen in a profile |
| B4 | Accept | ENGINE-SPEC R48, R49 | Calendar for old fits, rename rdev_y in stored fits and draws, list the remaining differences |
| B5 | Accept: steepness is estimated on the log scale, so unbounded draws leave 0.2 to 1; double normal NaN | DESIGN 5.6, #365 | #365 needs transforms that respect natural limits first. After stage 1b; propose in DESIGN, decide with #365 |
| B6.1 | Accept: default timing depends on the method | DESIGN invariant 7, ENGINE-SPEC R12, #298 | Setup derives default timing from the method; rows edited by the user stay |
| B6.2 | Accept: "pope" as described drops catch at no cost | DESIGN 5.6 | Same penalty for every method (proposed); decide at stage 6 |
| S1 | Accept: at a fraction below 1 settlement comes before spawning, so delay 0 reads the previous output | DESIGN section 11, stage 7 | Open question; setup rejects the combination until then |
| S2 | Accept | ENGINE-SPEC 4.2 | Settlement adds |
| S3 | Accept | ENGINE-SPEC precedence table, CONFIG-SPEC 5.9 | List; correct CONFIG-SPEC in its docs PR |
| S4 | Accept | DESIGN section 9 (#285), CONFIG-SPEC | Qualify; outputs by pool |
| S5 | Accept | ENGINE-SPEC R45 | Define for a fleet, or index only in 1b |
| S6 | Accept as an open question (proposed text, research track) | DESIGN 5.1, 5.6, 11 | State which form is meant; smooth cap needed for a Laplace state |
| S7 | Accept, DECISION later (schedule): parts of stage 9 and MSY for two sexes are needed for blue shark by April | user; DESIGN 2, 8.2, 8.3 | Wording of section 2 now; the plan after 0.2.4 |
| S8 | Accept | DESIGN 5.7 | "Divisor" |
| S9 | Accept | ENGINE-SPEC R41 | Say that contract v7 changes apply |
| N1-N3 | Accept | CONFIG-SPEC, ENGINE-SPEC | Correct |
| Gaps 1-5 | Accept as a list | OPEN-ITEMS; ENGINE-SPEC 13.2 for those of 1b (project_rec_devs with fixed ends, first steps with a delay, annual get_ssb()) | Route by stage |

No decision made so far has to be reversed. PR 367 is held until B3.1, B5, B6, S1, S4, S6, S7 (wording) and S8 are in it.
