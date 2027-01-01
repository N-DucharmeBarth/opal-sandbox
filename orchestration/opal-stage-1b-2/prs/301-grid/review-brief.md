# #301 C2: review of `opal_grid()` on the new engine, brief for two reviewers

The same two sessions as for C1, with the same rules (`../301-starts-profile/review-brief.md`: report only, how to run, how to rank, limits on files and data).

**What.** Fork branch `tmp-301-grid`, head 077c860d; it holds the rename (ec643924) and `dev` 925b6f48, so review `git diff 925b6f48...077c860d` without the rename (`git diff ec643924 077c860d` less what `dev` brought). Scenarios of a grid are configurations; no benchmark harness here. Notes, draft: this folder on `claude/opal-301-names`. Decisions: `../301-profiles-mcmc/decisions.md`.

**A, right and complete:** each scenario's fit equals that of the same configuration set up and fitted alone, with its control, phases, bounds, random effects and outputs; equal to a grid of the 0.2.0 engine under the legacy preset; checkpoints and `resume`: another scenario, another control or engine code, a stopped run, a damaged file never give a result that belongs to something else; a scenario that fails; `opal_check()` of a model without estimates, on both engines; tables, plots, messages, help, draft and NEWS; at least 10 mistakes on purpose.

**B, design, and break it:** how a user writes a grid of realistic size (steepness by M by data weight): is it easy, and what goes wrong (names, duplicates, scenarios equal to the base, a mix of engines, a list of functions, an imported model, partitions)? Memory and disk for 50 scenarios of `opal_baseline` or `io_yft` (extrapolate from a few). Does it hold for C3 (`opal_grid_mcmc()`, `opal_grid_draws()`), #303 (outputs by scenario), #310 (projections over a grid), #361? Is there a simpler form? At most four cuts.

Write `review-a.md`, `review-b.md` in this folder on your branch, push, and send me at most 15 lines.
