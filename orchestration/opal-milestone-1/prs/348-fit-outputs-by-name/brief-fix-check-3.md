# Fix check 3 of #348: the Gemini round (fd7f458c)

Fork branch `tmp-348-gemini-fixes`, fd7f458c, one commit on a2352e67, which you passed. Read `triage.md` (rulings 32 to 39) and `gemini-review.md` here (branch `claude/opal-milestone-1-orchestrator`). Check only this commit:

1. Each accepted finding: rerun its input on fd7f458c; is the ruling met, and is the text of messages and help true?
2. `estimates_config` must not refuse the fit's own configuration: configured fits, legacy imports with `cfg`, fits without a record, fits with observations removed (`opal_update()`), fits stored before #348, the bundled fits, monthly and annual steps.
3. The `par.random` check and the start from `fit$fit$last_par_best`: random-effect fits after other evaluations of the cached objective, a supplied `sdreport` made by the user, tolerance; the state of the objective is the same before and after.
4. Moved tests: compare the assertions of `test-outputs-by-name.R` at a2352e67 and fd7f458c. Is anything weaker or lost? The `io_yft` helper now writes the cached optimum onto the object by hand (attaching took 42 s): do those tests still test what users get?
5. No estimate, objective, gradient or stored value changes.

Not needed: the whole suite and R CMD check (they run after the rebase on #297). Keep it to the affected files, in parallel. Append the result to `review.md` on your branch and send one final message to the parent: go or no-go, findings with inputs.
