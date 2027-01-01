# #301 C1: review of starts and profiles on the new engine, brief for two reviewers

Orchestrator: opal stage 1b (session_01DnfY2KUwgJr7JGMH87kaQa). You work in a session and on a machine of your own. Report only: change no code of opal and push nothing to its repositories.

**What.** Fork `https://github.com/N-DucharmeBarth/opal`, branch `tmp-301-starts-profile`, head 81f33004 against ec643924 (`git diff ec643924...81f33004`). On the new engine `opal_jitter()`, `opal_multistart()`, `opal_profile()` and `plot_opal_profile()` work. A point of a profile is stored without the two large tables of the fit; it says what is `pinned`, and `opal_derived()` gives the whole object back.

**Read.** `CLAUDE.md`; `opal-patches/ORCHESTRATION.md`; in this folder `notes.md`, `pr-draft.md`; `../301-profiles-mcmc/plan.md` and `decisions.md`. In opal: `dev/ENGINE-SPEC.md` R1 to R9, R33, R35, R48, R49; `dev/DESIGN.md` 2, 6, 7; `R/opal-profile.R`, `R/opal-pinned.R`, `R/opal-multistart.R`.

## Reviewer A: right and complete

1. Results equal those of the 0.2.0 engine under the legacy preset, on models and parameters of your choice: shared, fixed, random, at a bound, several elements, transformed values, a parameter with a prior, `prior_mapped_only`, steepness, a selectivity parameter, a recruitment deviation. Where they differ, which engine is at the better optimum?
2. R9: prior, density and bias adjustment of the pinned element are those of the fit, also for a deviation and for a pin at 0.
3. A point given back by `opal_derived()`: report, estimates, check, compare, `init_from()`, `opal_update()`, save and read. Does each do the right thing or stop clearly? A fit whose configuration was replaced after the profile. Points of a file saved by an earlier version, of either engine.
4. Tables and plot of a profile: names, terms, minimum, units. Messages, help, draft and NEWS: true, plain, and is each printed call right when copied?
5. Tests: break the code in at least 10 places.

## Reviewer B: design, and break it

1. Does the stored form hold? Look for a way to get a point with the wrong configuration, inputs or identity: two profiles in one object, a profile of a profile's point, a renamed or removed derived object, a changed fit, engine code that changed, `pinned` edited by hand.
2. Does it fit the design (DESIGN 2, 6, 7), and what comes next: grid (C2), MCMC (C3), deviations by year (#361: a vector with fewer values than steps), outputs with standard errors (#303: `tmp-303-outputs`, a stored Hessian with a key of map and estimates), projections of a profile point (#310)? Build small prototypes where that decides something.
3. What does a user do with a profile that goes wrong here: unusual values, NA, one value, unsorted, an element that is fixed, the only free parameter, a phased fit, a fit that has not converged, a data set where points fail?
4. Is there a simpler form with the same result? At most four cuts, each with its lines.
5. Memory and time: check the claims on `opal_baseline` once (39 MB against 793 MB; faster than 0.2.0).

**How.** Set up R as `CLAUDE.md` says. Runs of about a minute, at most 3 side by side. Rank the findings: blocking, should fix, nit, question of design; each with the input that shows it and what you ran. Say what you did not check. Write `review-a.md` or `review-b.md` in this folder on your own branch, commit and push there, and send me at most 18 lines with `send_message`. Keep the session for the check of the fixes. No model names in files or commits, apart from the attribution lines of your own instructions; no personal data of the user to any outside service.
