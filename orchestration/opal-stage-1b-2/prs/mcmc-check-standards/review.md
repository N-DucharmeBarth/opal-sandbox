# Review of the MCMC check in line with good practice: 0a705ffd against 0d78cec3 (2027-01-01)

Both versions installed, R 4.6.2. Nothing in opal was changed.

**Result: the numbers are right, nothing blocking.** One thing should be fixed before this merges (F1), one is for the project lead (Q1).

## Findings

**F1, should fix: an old run that passed loose limits keeps out a better one, and nothing says so.** The rule is older, but the new default makes the case common.
A failed run does not replace draws that passed, whatever limits each was judged by. Tried:

| | Retained | Smallest ESS | Limits | Check |
|---|---|---|---|---|
| First run | 2 x 75 | 119 | `min_ess = 50, max_rhat = 1.05` | passed |
| Second run, default limits | 2 x 190 | 254 | 400, 1.01 | failed |

Afterwards the object has the **75** draws. The warning says "The mcmc check failed; results are retained. ... down to 254", and the print right after it "MCMC check: passed ... 75 retained iterations ... 119, limit 50".
The second run is in `mcmc_history` as "not_selected"; no message and no line of the print says that. A user reads "results are retained" as the results of the run that just ended.
The same holds for every stored posterior that passed with 100: a new run with an ESS of 350 is put aside for an old one with 120. After `opal_check(x, "mcmc")` with the present limits the old one fails, and the new run is then taken (tried).
*Proposed:* (a) always: when a run is put aside, say so, for example "This run is kept in x$mcmc_history and not used: x still has the draws of an earlier run that passed its check, with min_ess = 50."
(b) for the orchestrator: compare like with like, and keep the old draws only if they also pass the limits of the new run. Its numbers are in the stored check; one from an earlier version lacks the quantities.
The draft names only a second, *shorter* run under "What could go wrong"; the better run that is put aside belongs there.

**Q1, for the project lead: B0 at its bound.** The print of a fit says "Fit check: passed (at bounds: B0 1100 (log_B0))", and `opal_mcmc()` then warns "B0 (log_B0) at its lower bound (1100, ...)". Both are older than this branch.
It is the value of a bound that the user gave, but also unfished spawning biomass, and the new sentence in DESIGN.md is about all checks: "checks and their summaries do not show management quantities". Either the sentence gets this exception, or the texts leave the number out.

**T1, should fix, tests only: dynamic depletion can go missing unnoticed.** With `.opal_checked_quantities` cut to the first two, all of `test-mcmc-check.R` passes: the first test runs over the three names, and for a name without rows it compares nothing with nothing. One `expect_setequal(q$quantity, ...)` is enough.

**Nits**
* N1. A parameter that never moves: "R-hat up to NA ('cpue:catchability'), above 1.01; effective sample size down to NA (...), below 400". It should say that it is the same in every draw.
* N2. "1 iterations at the largest tree depth", "1 chains".

**Not confirmed: what Monnahan (2024) recommends.** Title, journal, volume, article number and DOI are right (Crossref). That it asks for 400 and for the three numbers to be reported, as the help and the draft say, I could not read: the abstract does not have it, and the full text at the NOAA repository is blocked from here. It is in the brief in the project lead's words; somebody with the paper should look once before the help cites it for these numbers.

## What was checked

| | |
|---|---|
| The series against my own | Spawning biomass and both depletions from the hand-written model in plain R for every draw, then `posterior::rhat()`, `ess_bulk()`, `ess_tail()`. Real chains (3 x 151, odd on purpose), both engines, deviations random and not: **all 16 series identical, difference 0** |
| Left out | Exactly the two depletions of the first year, both engines |
| Stuck | One chain that stands still: fails, R-hat 2.26, ESS 2. One parameter that stands still: fails (N1) |
| One chain | Fails, "only one chain", with its numbers |
| `laplace = TRUE` | Numbers of the two parameters, the line "of the parameters only", "not checked" for the biology; fails as before |
| A record without the new numbers | Prints, with "of the parameters only" and "not known"; keeps its limit |
| Divergences, tree depth | Named in the warning and the print |
| Grid of two, 4 x 100 draws | Not passed by default; both pass with `min_ess = 100, max_rhat = 1.05` |
| Values of biomass or depletion | None in the table, the warnings or the prints of a sampled model that I made (a passing and nine failing or odd ones). Only the two texts of Q1 |
| Cost, 2,000 draws of Opakapaka, 228 series | New engine 10.6 to 11.5 s, 0.2.0's 43.5 to 46.5 s, one run each: under 10%, as the draft says |
| Bundled draws | `mcmc_fit.rds` has 13 divergences, `opaka_mcmc_fit.rds` 1, so both fail with either limit, as said |
| Help, vignette, DESIGN | True, but for F1, Q1 and the citation. NEWS is true; it could say that draws that passed before stay selected |

**Mistakes on purpose: 16.** 14 noticed by `test-mcmc-check.R`: quantities not judged; parameters not judged; tail ignored; chains mixed up; a stuck series left out; infinite passed over; draws shifted by one; smallest R-hat shown; worst of the parameters only; a stale check shown; the default limits shown for the stored ones; years shifted; Laplace line missing; a column with the mean. One by `test-opal-object` only (a failed run replaces one that passed). One not noticed (T1).

## Not checked

`io_yft` (time, and how many iterations it needs for 400); a real posterior of a large model; models with seasons but for the worker's test; rendering of the vignette; the whole suite; `R CMD check`.
