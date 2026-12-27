# Shorter tests of the new engine's likelihoods, and a NEWS entry (#300)

## What this changes

Only tests and `NEWS.md`; nothing in `R/`. The tests of #300 (PR 419) made the suite 29% slower in CI. Five of them now take about 300 seconds less, and still notice every deliberate error that their long versions noticed.

| Test | Before | Now | How |
|---|---|---|---|
| Random effects are only a start for the composition residuals | 161 s | 32 s | One year (2002) in full, instead of five. The start of every other year is checked without RTMB's integrals. The five years in full still run with `OPAL_EXTENDED_TESTS` |
| A later sample does not decide which Dirichlet bins have a residual | 116 s | 14 s | Only the residuals that are checked are calculated, not those of a sample with a million fish |
| Residuals of simulated data are standard normal | 45 s | 10 s | The 20,000 samples in 10 calls: the time of a call grows with the square of its samples. New check: no random point is used twice |
| Simulated deviations and index values | 28 s | 5 s | Five copies to a model, so a fifth of the calls |
| Mean total over a set of samples | 15 s | 5 s | 400 models of 5 simulations, instead of 2,000 of one |
| **The three files together** | **779 s** | **415 s** | |

Times are from one R process without the extended tests, on the same machine at different moments: the five tests explain about 300 of the 364 seconds, the rest is variation of the machine.

## Do the short tests notice the same errors?

An independent reviewer put deliberate errors into the functions of `R/` and ran the old and the new version of each test. The first short versions missed some errors that the long ones noticed, for example a wrong SD in only the first or last simulated deviation. They were changed until each noticed every error, of those tried, that its long version noticed. Some errors that the long versions missed are now noticed too, such as a start used in 2003 only.

One thing is checked only in the extended tests now: that the *values* of the residuals of years other than 2002 do not depend on the start. The normal run checks for those years only which bins have a residual.

Two more tests were to be shortened and stay as they were:

* "a bin that is all but empty stays blank, whatever comes later" (12 s): the short version missed one error that the long one noticed.
* "a later sample neither blanks a Dirichlet bin nor changes it" (about 10 s): the short version changed the residuals in the 13th decimal, for a few seconds.

## NEWS

A new entry under 0.2.9002 for the error of `opal_setup()` that came with #300: a Dirichlet sample with an empty bin when `add_to_comp` is 0 (`opal_setup_dirichlet_zero`).

## Checks

On this branch, based on `dev` c71174c9:

* Suite with the extended tests: 47,715 checks, 0 failures, the 4 usual skips.
* `R CMD check`, which runs the normal suite: 0 errors, 0 warnings, 2 notes (the usual ones).

Test-time rationale: this only shortens tests; the normal suite gets about 300 seconds faster.

Numerical impact: no change; no file in `R/` is touched.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HxAj7oAisPXT19tb8
