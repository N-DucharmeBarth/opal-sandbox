# Review brief: #298 part 1, engine inputs (before the PR opens)

Worktree `/home/user/opal-review298`, detached at `298-engine-inputs` a930e966 (base e52c3cc4, the branch of #297). Read only: propose fixes, do not push to the PR branch. Experiments in the worktree are fine; leave it clean.

Read: `design.md` (changes marked (O) and section 12 override), `brief.md`, `notes.md`, `pr-draft.md` here; `../../issue-draft-06-engine-inputs-setup.md`; in the branch DESIGN 2, 5, 6, 7, 8, ENGINE-SPEC 1 to 4 and the #298 row of 12, CONFIG-SPEC 5.2, 9.4, 9.5; `.github/CONTRIBUTING.md`. Do not read `test-reconciliation.md` (written in parallel by someone else) until your findings are down.

Check, by running things and not only by reading:

1. **No change for a model that runs today.** Do not rely on the worker's captures alone: choose configurations they do not cover (say which) and compare inputs, messages, objective and gradient with e52c3cc4. In particular `.opal_catch_steps()` and the unit conversions, which were rewritten for speed: compare with the old functions on random tables (split rows, pulses, missing timing, mixed units, shuffled and duplicated rows, dt 1/4 and 1/12).
2. **The rounding of reference ages (1e-8 of a whole step).** Is it right in every place it is applied, does it change any model that ran, by how much, and is there one function for it?
3. **Correct tables, by values that do not come from shared helpers.** The worker's tests compare the tables with the adapter, which shares the unit, prior and selectivity conversions. Work out some values by hand: biology, priors after a change of units, map, bounds, phases, shares across versions, age selectivity, K multipliers, initial state.
4. **Statistics (R55 has priority over speed).** Priors, sums to zero, bias adjustment, anything the tables fix for #299 to #361 that would later give a wrong likelihood.
5. **Fitness for #299, #300, #301 and #361.** Could each be written from the tables without reading the configuration again? Name what is missing or not needed.
6. **Errors.** Every new or moved error is classed, names table and row, and stops the right models only. Two checks that used to skip themselves when something failed now stop: find a model that ran before and stops now.
7. **Length bins only where needed**: a model that needs them and passes without, and the reverse.
8. **Readability and size.** One place per fact; can a fisheries scientist follow `R/engine-inputs.R`? What can go or merge? Setup's cost: part 2 has about 0.33 MB of allocation left on `opaka_setup` before the 10% gate. Where can setup allocate less without making the code harder to read?
9. **PR text and the ENGINE-SPEC and CONFIG-SPEC changes**: correct, plain, with what was not run. No NEWS edit. Credits for anything borrowed.

R: `export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8 NOT_CRAN=true`, `Rscript --no-init-file`. Other agents use this machine: do not stop their processes, and time only by alternating runs. Never write to upstream.

Write `review.md` here: findings by severity (blocking, should-fix, nit), each with file:line, evidence and a proposed fix; then design questions, marking any whose answer changes results or accuracy (those go to the user); then what you ran and did not run. Commit it in `/home/user/s1b` by pathspec (`git pull --rebase --autostash origin claude/opal-stage-1b-orchestrator` first) and push to `claude/opal-stage-1b-orchestrator`, with the commit trailers of the commits there. You stay available for the fix check until the merge.
