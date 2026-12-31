# #302: review of the uncentred catchability, brief for the reviewer

Orchestrator: opal stage 1b (session_01DnfY2KUwgJr7JGMH87kaQa). You work in a session and on a machine of your own. Report only: change no code of opal and push nothing to its repositories.

**What.** Fork `https://github.com/N-DucharmeBarth/opal`, branch `tmp-302-catchability-unit`, head 2e08abaf against 4baf5353 (`301-rdev-est`; `dev` is 0e9e676f). The setting `catchability_unit`: `"centred"` (as in 0.2.0: q relative to the mean of the index's predictions) or `"uncentred"` (index = q times what it sees). Both presets keep `"centred"` until the new engine is the default.

**Read.** `CLAUDE.md`; `opal-patches/ORCHESTRATION.md`; in this folder `issue.md`, `brief.md`, `decisions.md`, `notes.md`, `pr-draft.md`, `study/README.md`. In opal: `dev/ENGINE-SPEC.md` 8, 9.1, 9.2; `dev/CONFIG-SPEC.md` 5.2, 5.12; `dev/DESIGN.md` 2, 5 to 8.

## Look for

1. **The conversion.** With code of your own: a fit in one unit converted to the other has the same predictions, objective (less the priors on q) and, after a refit without priors and active bounds, the same estimates and standard errors of everything but q. One index and several, shared q, q in blocks of time, creep, hyperstability, extra SD, index in numbers, partitions, half-year and quarterly steps, an index with one observation or with unused rows. There and back gives the first numbers.
2. **q and B0.** The uncentred q times what the index sees is the index: check the unit (mass, numbers) and `opal_catchability()` in both units, for fits of both engines.
3. **Starts, bounds, prior.** A stock far down, a B0 start far off, an incomplete configuration, verbs in every order; the message when the q that fits is outside its bounds; upper bound 1000 times the start *(proposed)*: any harm (MCMC with bounds, `opal_jitter()`, scaling)? The prior: centre, SD 5, a user's own prior and SD.
4. **Nothing changes** for existing configurations, imports, stored fits and data on both engines; `config_format` 3: old files read, new ones in an old opal stop clearly; a stored configuration stays centred *(proposed; R41 said otherwise)*: is every route covered, also after the change of default (try it: one constant)?
5. **Between units:** `init_from()`, `opal_compare()`, `opal_estimates()`, `opal_grid()` with scenarios of both, `opal_update()`, a profile of q (`tmp-301-mcmc`, f45de1b1): merge it once and try.
6. **0.2.0 engine** with `"uncentred"` stops with a message that works when followed.
7. The study: do the numbers in the table follow from the result files; is the conclusion fair?
8. Tests: break the code in at least 12 places. Simpler? At most five cuts, each with its lines. Messages, help, draft and NEWS: true, plain, each printed call right when copied. Is it clear to an assessment scientist what the two units mean and when to switch?

**How.** Set up R as `CLAUDE.md` says. Runs of about a minute, at most 3 side by side. Rank the findings: blocking, should fix, nit, question of design; each with the input that shows it and what you ran. Say what you did not check. Write `review.md` in this folder on your own branch `claude/opal-302-review`, commit and push there, and send me at most 18 lines with `send_message`. Keep the session for the check of the fixes. No model names in files or commits, apart from the attribution lines of your own instructions; no personal data of the user to any outside service.
