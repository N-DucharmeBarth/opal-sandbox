# Part 2 brief: records (`298-engine-records`)

Additions to `design.md` since it was accepted. For the worker and the spec-test author. Starts after the fix check of part 1.

1. **Tails (#380, user's decision, 2026-12-23).** Text and evidence: `orchestration/opal-milestone-1/posting-2026-12-23/issue-truncate-tails.md` on `claude/opal-milestone-1-orchestrator`.
   * `"accumulate"` (default): fish outside `min_size` / `max_size` go to the end bins, in data and prediction.
   * `"truncate"`: fish outside are dropped on both sides, and n is that of the fish inside.
   * Legacy preset with `"truncate"`: as 0.2.0 (observed fish pooled, predicted ones dropped), with a setup message.
   * For the tables: `schemes$tails` names the rule and has three values; the third, for the legacy rule, needs a name that says what it does. `schemes$rebin`, `comp_obs` and `composition_records$n` follow the rule, so #300 does nothing special. A sample with no fish inside has no record, as one whose n rounds to 0.
   * Reading (O), to list for the user: n of the fish inside = n times the share inside, before `n_cap` and `var_adjust`.
   * Setup still builds 0.2.0's inputs from the same configuration, unchanged. The field-by-field test therefore differs from 0.2.0 for `"truncate"` under the default preset when fish lie outside; with none outside all rules agree.
   * The warning of 0.2.4 is separate work, not in this pull request.
2. **Timing without length bins** (review of part 1, finding 2): a model with no catch timing must stop in setup when `inputs` is `NULL` too.
3. **Weight compositions without `weight_bin_*`**: `design.md` section 12.
4. **October start with annual rows** equals the same model started in January with its dates shifted.
5. **Allocation**: `opaka_setup` must stay below 1.10 times the committed baseline, without a baseline refresh or a label.
6. **ENGINE-SPEC, in this pull request's documentation commit** (the orchestrator gives the text): #380, #377 decided, and the comments of 2026-12-23 on the later issues.
7. **Truncate warning (#380, PR 386) when `inputs` is `NULL`** (rebase check of part 1): setup does not give `setup_truncate_tails` for a model that only the new engine can run. Under the default preset the new engine drops these fish on both sides, so say in the notes what such a model should be told, if anything.
