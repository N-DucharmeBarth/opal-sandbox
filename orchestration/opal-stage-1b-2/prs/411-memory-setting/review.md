# #411, memory with random effects: review

Head `tmp-411-memory-setting` eaeaf5bf, against its merge b41a5590 (f45de1b1 with dev 0e9e676f). R 4.6.2; every number is from my own runs
unless it says otherwise. **No blocking finding, 2 should fix, 3 nits, 1 question of design.** The code does what was decided. What is
not right yet is the advice on when to switch the compression off, and the estimate for more than one fit.

## Should fix

**1. "Worth it for a small model and a long run, such as many starts" is not what the example shows** (help of `opal_fit()`, draft, NEWS).
Opakapaka with 75 random deviations, both ways at the same time on one machine:

| | compressed | not compressed |
|---|---|---|
| build | 1.9 s | 9.8 s |
| gradient | 0.36 s | 0.24 s |
| whole `opal_fit()` | **95 s, 0.8 GB** | **94 s, 4.5 GB** |
| `opal_multistart()` of 2 starts | **197 s, 0.9 GB** | **189 s, 6.3 GB** |

A fit tapes the Hessian three times (on a small model), and each taping costs some 8 s more. That uses up most of what the faster gradients
save. The hosted runs in `../301-last-part/notes.md` say the same: 87 against 93 s on one machine, 269 against 175 s on the other. So the user pays
five to seven times the memory for 2 to 4% less time here. The draft shows the gradient alone, and NEWS promises "gradients 1.5 to 3
times as fast". One start is one more fit, so many starts do not change the ratio.

It should pay where one build is followed by very many gradients: chains with `laplace = TRUE` (one taping in each process), or one's own sampler on
`opal_rtmb()`. By these numbers a taping is paid back after some 35 to 65 gradients (two pairs of runs). I did not time long chains.
*Proposal for the help:* "Leave it on for fits: a fit of the Opakapaka example takes about as long either way, because the model is built
several times. Switching it off can pay for long chains with `laplace = TRUE`, if the memory below is there for each chain." The
row with the whole fit belongs in the table of the draft, and the time of a fit in NEWS.

**2. The estimate is that of one fit; a multistart, profile or grid takes more** (`.opal_message_memory()`). The message for this model would
be 4.3 GB. One fit held 4.5, which is good. Two starts held 6.3. The session also keeps up to four built models
(`opal.runtime_cache_size`), here 0.6 GB each: 1.2, 1.9, 2.5 and 3.1 GB after 1 to 4 models, and 0.6 after `opal_clear_cache()`. A model
estimated at 7 GB gives no message and can need 10 GB in a multistart. Least change: say in the help and in the message "more for several
starts, profiles and grids, since the session keeps up to four models", and lower the limit, say to 4 GB.

## Nits

3. `opal_fit()`: TMB's "own option has no effect here and keeps its value". True for the compression. But `opal_estimates()` leaves TMB's
   `trace.atomic`, `trace.optimize` and `trace.parallel` at 0 when they were 1 (from `RTMB::sdreport()`; the same before this branch).
4. A wrong value of the option also stops models without random effects, which do not use it.
5. The help is long for something that is seldom worth it. With finding 1 it can be half as long.

## Question of design

* Is the setting still wanted, given finding 1? It costs little code, and chains may need it. The decision stands unless the project lead,
  seeing the times of whole fits, prefers to leave it out. That is for the lead, not for this review.

## Simpler (two)

1. The key of the runtime can hold the value itself (`save_memory = `) for every model with random effects, instead of only when it is off.
   No stored object has this key.
2. `.opal_cache_state$memory_said`: the message could come at each build that is above the limit. A message once per model and session needs
   its own state for something this rare.

## Checked and found right

* **On and off while taping.** I logged TMB's setting each time TMB makes the tape of the Hessian, with the option on and off and TMB's own at 0 and 1:
  build, fit, phases, diagnosis, multistart, profile, grid, `opal_read(rebuild = TRUE)`, check, MCMC with both kinds. Always the option's
  value, never TMB's. Estimates and report tape nothing.
* **Processes of chains:** the wrapper of the sampler's functions gives 1 and 0 in a clean process that does not have the option. A real run with two
  chains in two processes works both ways, and the draws agree to 4e-7 (relative).
* **A change within a session** makes a new runtime, and the old one is found again when it is changed back.
* **TMB's settings** are the same after each of these calls, after an error, after a wrong option (but see nit 3). A model of the user's own with random
  effects, made before opal's, keeps its own setting.
* **Same numbers:** Opakapaka: objective equal, gradient within 3e-17 of its largest element, optimum within 1e-11, parameters within 2e-7. Identity
  the same. A fit made with the compression is read and checked without it.
* **Today's engine to the last bit:** `identical()` against b41a5590 for objective, gradient, Hessian, report, a fit and its estimates, the
  stored object and its identity, with and without random effects, a multistart (all but the times) and 50 draws.
* **A real shortage:** Opakapaka with the address space limited to 1.9 GB. Both engines stop with `opal_hessian_taping` and their own advice, and
  with the advice followed both run under the same limit, with the same objective (67414.98787901). Before this branch the error had no advice.
* **Odd values:** 1, "FALSE", "yes", NA and `logical(0)` give the error; NULL is the default; a named FALSE works.
* **Mistakes on purpose:** 18, of which 17 noticed. The other one (the key for "on" in place of "off") changes nothing that a user could see.
* **Tests:** 5 files, 408 checks, 0 failures.

## Not checked

IO yellowfin (its numbers are from the hosted runs, which I did not read), the whole suite, extended tests, `R CMD check`, Windows and macOS,
an interruption by the user during taping, the time of long chains. The two ways ran at the same time, two
processes on four cores, so the comparison is fair, but the seconds are not those of a quiet machine. An earlier pair of fits, one after
the other beside other runs, gave 102 and 99 s.

# Check of the fixes

Head 7cde8563, against eaeaf5bf, and the whole diff against b41a5590 once more. **Findings 1 and 2 and the nits are fixed. One should fix (A),
which comes from my own second cut, and two nits (B, C).**

**A, should fix. The message now comes far too often.** Counted with the limit at 0 on the small model: `opal_build()` 1, one `opal_fit()` 4, a
fit from a fit 3, three starts 11, **eleven starts 35**, a profile of 5 values 20, a grid of two 8, `opal_check()` 1, `opal_report()` 0. It is always the same text.
My proposal to drop the memory of what was said was wrong: a fit alone repeats it. Say it once for a model and session, as eaeaf5bf did
(operations and number of random effects as the key), with its test.

**B, nit. "About as long either way" holds for three of four pairs of fits** (95 and 94 s, 102 and 99 s here; 87 and 93 s hosted). On the second hosted machine
a fit took 175 s without and 269 s with the saving. The draft says so under "What could go wrong", but above it "Only long chains gain".
"Long chains gain; a fit gained on one of the machines only" is true. For the help: "takes about as long either way on most machines tried".

**C, nit.** With `opal.runtime_cache_size` at 0 or `Inf` the message reads "keeps up to 0 built models" and "up to Inf built models".

**Checked:** help, message, CONFIG-SPEC and NEWS otherwise say what was measured (72 and 58 minutes are the 4,317 and 3,503 s of the notes; one pair, and the help
says "one of 150 iterations"). The limit is 4 GB. A wrong value of the option no longer stops models without random effects. The key holds the value.
Nothing else in the diff is new to me, and the engine of 0.2.0 is not touched by this commit. I did not repeat the comparison of its results, nor time a chain.

**Mistakes on purpose:** 7 on the changed lines, all noticed. **Tests:** 4 files, 275 checks, 0 failures. Not run: whole suite, extended tests, `R CMD check`.

# Last check before the pull request

Head c04c5c1b: the commits 23d3a069 and c04c5c1b, compared with 0d78cec3 (441). **Nothing that stops the pull request; one nit.**

* **What sampling tapes, saving off** (TMB's setting logged at each tape of the Hessian; small model, real chains): joint `opal_mcmc()` 2 with the
  saving and none without, also with `check = TRUE`; `laplace = TRUE` 1 with and **1 without**; `opal_attach_mcmc()` with `check = TRUE` (the test
  has `FALSE`) 1 and none; `opal_grid_mcmc()` 2 and none; `opal_check(scope = "mcmc")` and `opal_posterior()` none at all. Saving on: none without.
* **Draws with the default:** `identical()` to those of 0d78cec3 on the new engine, joint and marginal, two chains in one process and in two; so are
  attached draws and the fit. The 0.2.0 engine too: stored object, identity, what the sampler gets, a multistart, 50 draws.
* **The message** (limit set to 0): a fit 1, then eleven starts 0, a profile 0, a larger model 1, the small one again 0, joint sampling 0.
* **A wrong option** (0, "no"): `opal_check(fit, "fit")`, `opal_diagnose()`, `opal_report()` and `laplace = TRUE` stop with `opal_memory_option`; the
  check of the draws and joint sampling, which do not use it, go on. The option of the session is unchanged after all calls.
* **The four tests** now fail when the code is taken away: a profile that ignores the option, a grid that does not read its checkpoint or has
  the option in its key, a build that stops when the saving is off, the functions for chains without their settings.
* **Mistakes on purpose:** 18, of which 16 noticed. One has no effect: phases that hold something while random effects are free do not occur in
  the tests, since random effects are free in the last phase only.
* **Nit:** the other is the gradient at bounds before sampling, which could follow the option again (`R/opal-mcmc.R`, `.opal_saving_memory(...)$gr(par)`)
  without a test failing. It matters only for a fit that has no stored gradient.
* **Help, CONFIG-SPEC, draft and NEWS:** true. The 2.7 GB and the times of the chain are the worker's measurements; I did not repeat them.
* **Tests:** 8 files, 766 checks, 0 failures, 4 skipped. Not run: whole suite, extended tests, `R CMD check`.
