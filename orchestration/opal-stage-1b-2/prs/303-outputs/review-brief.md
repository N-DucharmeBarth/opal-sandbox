# #303: review of the outputs with standard errors, brief for the reviewer

Orchestrator: opal stage 1b (session_01DnfY2KUwgJr7JGMH87kaQa). You work in a session and on a machine of your own. Report only: change no code of opal and push nothing to its repositories.

**What.** Fork `https://github.com/N-DucharmeBarth/opal`, branch `tmp-303-outputs`, head 3e5097aa against `dev` a04317d4 (`git clone`, then `git diff a04317d4...3e5097aa`). The `outputs` table of a configuration decides which quantities get a standard error on the new engine; `opal_update(x, outputs = )` adds some after a fit without fitting again; the Hessian of the fixed effects is stored once with a mark of its validity.

**Read.** `CLAUDE.md`; `opal-patches/ORCHESTRATION.md`; in this folder `issue.md`, `brief.md`, `notes.md`, `pr-draft.md`. In opal: `dev/ENGINE-SPEC.md` R1 to R9, R25, R44, R45, R62; `dev/CONFIG-SPEC.md` 5.11; `dev/DESIGN.md` 5.7, 6, 7, 8.

## Look for

1. **Wrong or falsely valid standard errors.** Calculate some yourself in a way that shares no code: delta method, and for one model a check by simulation or a likelihood profile. Penalised, random deviations, shared and fixed parameters, transformed parameters, several partitions, quarterly models. Parameters at and near a bound, a flat direction, a Hessian that is not positive definite, a fit that has not converged: no number that looks valid.
2. **A stored Hessian used for something it does not belong to**: other estimates, another map, random set, data or weights; after `opal_update()` of anything, `init_from()`, `opal_attach_fit()`, a phased fit, `opal_read()`, a file changed by an older version. How is "belongs to" decided, and can it be fooled?
3. **Wrong values**: year, step and time of each quantity; ages in years in a quarterly model and with `min_age`; recruitment (which spawning step, first row); depletion by partition; units of the index quantity; the 1e-6.
4. **What must not change**: objective, gradient, stored inputs, identity, time of a fit without extra outputs, all of the 0.2.0 engine, files saved by `dev`.
5. **Does it block later work?** #310 (projections), #311 (tables: R44), #314 (faster Hessian), #397 and #398; more partitions; fishing mortality outputs in stage 3. Is the one reader of the covariance enough for them?
6. **Tests**: would they notice? Break the code in at least 10 places of your choice. The whole suite is said to have 52,642 checks, the very number that another branch reports: count again.
7. **Simpler?** About 550 new lines in `R/`. At most five cuts, each with the lines it saves and what is lost.
8. Messages, help, draft and NEWS: true, plain, and is each printed call right when copied?

**How.** Set up R as `CLAUDE.md` says. Runs of about a minute, at most 3 side by side. Rank the findings: blocking, should fix, nit, question of design; each with the input that shows it and what you ran. Say what you did not check. Write `review.md` in this folder on your own branch `claude/opal-303-review`, commit and push there, and send me at most 20 lines with `send_message`. Keep the session for the check of the fixes. No model names in files or commits, apart from the attribution lines of your own instructions; no personal data of the user to any outside service.
