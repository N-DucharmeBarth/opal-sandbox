# #301, last part: review of the import and of the benchmarks, brief for the reviewer

Orchestrator: opal stage 1b (session_01DnfY2KUwgJr7JGMH87kaQa). You work in a session and on a machine of your own. Report only: change no code of opal and push nothing to its repositories.

**What.** Fork `https://github.com/N-DucharmeBarth/opal`, both against 8f3582cd (`tmp-301-mcmc`):
1. `tmp-301-import`, head 8db54c7c: what `opal_from_legacy()` and `opal_setup()` say, a few checks.
2. `tmp-301-benchmarks`, head 8085efe7: the benchmarks measure the new engine; no package code.

**Read.** `CLAUDE.md`; `opal-patches/ORCHESTRATION.md`; `brief.md`, `notes.md` and both drafts in this folder. In opal: `dev/ENGINE-SPEC.md` 5 to 8, R54, R58, `dev/CONFIG-SPEC.md` (table of messages), `.github/CONTRIBUTING.md` (benchmarks), `.github/workflows/benchmark.yaml`.

## Import and set-up (the larger part of your time)

1. Each new message or error: comes when it should, on every route (import, own configuration, both engines and presets, several fleets and partitions, seasons), and never on a sound model: run all bundled models and the configurations of the case studies here that convert. Advice works when copied. `setup_prior_random` stops under the default preset: does it refuse something that ran and was right? `setup_weight_of_selected` *(proposed)*: is the text clear to an assessment scientist?
2. The 0.2.0 engine: `random = character()` given as NULL: same tape, objective, gradient, report and stored form for models with and without random effects, `makeadfun_args`, multistart, MCMC.
3. "Stops when no other class spawns", "weight samples out of use need no length_weight": try to get a wrong model through.
4. The list of open lines in `notes.md`: is each "done before" true? Try five of them.
5. At least 10 mistakes on purpose.

## Benchmarks

6. Does each case measure what its name says (the same model on both engines; the first value for the random effects; nothing cached)? Would the gate notice a slow-down in each of the four? Is the time of the check on a pull request acceptable (14 to 23 minutes against 10 to 15)?
7. `opaka_setup` allocates 9.5% more than its baseline (limit 10%): where does it come from (which merged pull request), is it needed, and should it be made leaner or the baseline renewed? A short answer with numbers.
8. Simpler? At most four cuts in both together.

**How.** Set up R as `CLAUDE.md` says. Runs of about a minute, at most 3 side by side. Rank the findings: blocking, should fix, nit, question of design; each with the input that shows it and what you ran. Say what you did not check. Write `review.md` in this folder on your own branch `claude/opal-301-last-part-review`, commit and push there, and send me at most 18 lines with `send_message`. Keep the session for the check of the fixes. No model names in files or commits, apart from the attribution lines of your own instructions; no personal data of the user to any outside service.
