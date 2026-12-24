# Review brief: #298 part 2, time and data (before the PR opens)

Worktree `/home/user/opal-review298`, detached at `298-engine-records` 16e32a2c; the base is part 1, fb360819, which you have passed. Read only: propose fixes, do not push. Leave the worktree clean.

Read: `../298-engine-inputs/design.md` (sections 9 and 12), `../298-engine-inputs/part-2-brief.md`, `notes.md` and `pr-draft.md` here; in the branch ENGINE-SPEC 3, 4, 5.4, 9 and the #298 row of 12, CONFIG-SPEC 5.2, 5.4, 5.10, 9.4. Do not read `test-reconciliation.md` until your findings are down. ENGINE-SPEC text on #380, #377 and later issues comes as a separate documentation commit: not a finding.

Check by running things, not only by reading:

1. **No change for a model that runs today**, on configurations that the worker's captures do not cover (say which): inputs, messages, objective, gradient against `dev` 59bd47ab. The adapter no longer calls `.opal_config_check()`: find any route on which a broken configuration now reaches it unchecked (setup, import, verbs after an import, `init_from()`, direct edits, refits).
2. **Values by hand**, not by the functions the adapter shares: catch by step and in units, observations, effective n (`n_cap`, `var_adjust`, tails, rounding), `log_norm`, `cells`, creep by time, rebin matrices for aligned, fractional and weight samples.
3. **Tails (#380, the user's decision)**: `"accumulate"`, `"truncate"`, `"truncate_predicted"`; a sample with no fish inside; a range that cuts a sample bin; samples on their own bins; weight samples with and without `weight_bin_*`; the message of PR 386 against what the engine that runs does.
4. **Model years**: annual rows with starts from February to December, `dt` 1/4 and 1/12, first and last years, rows partly outside the calendar. Now that setup accepts these models, are the 0.2.0 inputs that `opal_obj()` runs on right for them too? This is newly reachable in the engine that users have, so it matters most.
5. **Events**: order at equal times, several fleets, split and shuffled rows, survival without gaps, first catch step, ownership.
6. **Statistics (R55 before speed)**: anything the tables fix for #300 to #363 that would give a wrong likelihood, prior, residual or simulated value.
7. **Fitness for #299, #300, #301 and #361**: could each be written from the tables without reading the configuration again?
8. **Errors**: classed, naming table and row, stopping the right models only. In particular the handler in `opal_setup()` that hides `setup_composition_snapshot`: can it hide anything else?
9. **Readability and size** of `R/engine-records.R` for a fisheries scientist; what can go or merge. `opaka_setup` allocates 1.090 times the baseline (gate 1.10): where can setup allocate less without becoming harder to read?
10. **PR text and specification changes**: correct, plain, with what was not run. Credits for anything borrowed.

R: `export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8 NOT_CRAN=true`, `Rscript --no-init-file`. Other agents use this machine. Never write to upstream.

Write `review.md` here: findings by severity (blocking, should-fix, nit), each with file:line, evidence and a proposed fix; design questions, marking those whose answer changes results or accuracy (they go to the user); what you ran and did not run. Commit it in `/home/user/s1b` by pathspec (`git pull --rebase --autostash origin claude/opal-stage-1b-orchestrator` first), with the commit trailers used there, and push. Final reply in 25 lines or fewer.
