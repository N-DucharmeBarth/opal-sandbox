# #301 part B2, `301-fits`: worker's brief

**Goal.** A model of the new engine can be fitted, in phases and with random effects, checked, diagnosed and reported. Exactly row B2 of section 8 in `../301-object-workflow/design.md`, with its sections 2, 3, 5, 6 and the rulings of section 11 that name B2. Functions to move in the gate: `opal_fit`, `opal_attach_fit`, `opal_phases`, `opal_phase_records`, `opal_check`, `opal_diagnose`, `opal_report`, `opal_derived`, `get_bounds`, `check_estimability`. Nothing of B3, C or D.

**Where.** Worktree `/home/user/opal-301f`, branch `301-fits`, base 2ea131f4: `dev` with part B1 (2085bf64) and the curves by partition, whose pull request is not open yet; it may still get small commits, which you merge when I say so. Commit in small steps; push only `tmp-301-fits` on the fork (`origin`), after a fetch and a check of the fast-forward. No other branch, no pull request.

**Read.** The design note and its review; `dev/ENGINE-SPEC.md` (R2 to R9, R51, R59 to R61, section 12 row #301), `dev/DESIGN.md` 5 to 7, `CONTRIBUTING.md`; `../301-object-workflow/spec-tests/README.md`; `../301-curves-by-partition/notes.md` (what changed in the engine's tables since the design was written); the B2 points in `../../OPEN-ITEMS.md` and in your own notes of B1.

**Fixed.**
* The default stays `engine = "0.2.0"`, and with it everything is as today to the last bit, time included. When the default changes is the user's decision: do not decide or ask.
* Statistical correctness before speed. A fit must not pass a check on one engine and fail it on the other for a reason the user cannot see.
* Whatever `opal_report()` gives by age or length carries the partition, by the names of R61.
* The engine's own list `not_run` is asked in every numeric pass too, not only when a tape is made (design check, point 2).
* Readability is a goal of its own (R51): short functions, one place per fact, plain comments.

**To settle with a short proposal in `notes.md`, numbers beside it (I rule; do not wait, go on with your proposal).**
1. The check of stored engine inputs runs only when an object's runtime is made, not for a tape from `.opal_make_tape()` alone (B1, G2): does `opal_fit()` always go through it?
2. Row order of the configuration changes `identity$target` (B1, D1): does any fit, attach or comparison of B2 suffer from it?
3. One call that makes an object again from its own configuration and keeps `control`, `makeadfun_args`, `metadata`: is it needed now that a changed engine asks for it? As an internal function or not at all; an exported one needs the user.
4. A trial on models of the size that is used: convert the stored fits of the sandbox's case studies where that works without a refit of 0.2.0, fit them on both engines and compare. Which, how far, and what differs.

**Acceptance.** On Opakapaka, `io_yft`, `opal_baseline` and `wcpo_bet`, legacy preset: the fit of the new engine and that of 0.2.0 end at the same objective, estimates and standard errors, within tolerances you state and justify; every difference (cap, message on catch not taken) explained. Default preset: fits and passes its checks, or says why not. One model with random effects, inner optimisation and compression: same Laplace objective and gradient, `RTMB::TapeConfig()` as before after a fit, a failed fit and an interrupted one. Phases: same end as without. Bounds: an estimate at a bound is reported as on 0.2.0. Time and memory of a fit on both engines, alternating, at least three pairs.

**Tests.** The `test-spec-301-*.R` files of B2 (your notes of B1 list them) were written by someone who does not know the code: never change an expected value to pass; if you think one is wrong, leave it failing and write why. At least 40 mistakes on purpose over the new code, each noticed. Never skip or loosen a test. Test files that need whole fits: under 60 s each, the longer ones behind `OPAL_EXTENDED_TESTS`.

**Machine.** As in the brief of B1, own library `/opt/lib301f`. A reviewer runs beside you with two R processes: use one or two. Commands near a minute, long ones in the background and split; stop and delete only what you made.
No model names in files or commits. Commit messages end with
`Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>` and `Claude-Session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa`.

**Give back** (files in this folder, not committed by you): `notes.md`, `pr-draft.md` (title on line 1, opal's template, NEWS entry, "What could go wrong"). Report of at most 25 lines: head, numbers, failing spec tests with the reason, proposals that need a ruling. If the design does not work somewhere, stop at that point and say so.
If the part grows beyond about 1,500 changed lines in `R/`, propose a cut in two before going on.
