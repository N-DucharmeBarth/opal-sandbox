# #337 step (b): selectivity by name and in natural units, implementation brief (wave 3 orchestrator, 2026-12-18)

Specification: CONFIG-SPEC section 5.12a, merged in PR 343 (dev fd984a9). It is the contract; implement it as written. If the spec is wrong or silent, say so in a message, and don't improvise.
* The list of every place that reads or writes selectivity slots is in `notes.md` next to `spec-check.R` on sandbox branch `claude/opal-milestone-1-337-selectivity-spec`. Use it, and extend it if you find more.
* `spec-check.R` holds the reference conversions. Port them into package code and tests, and keep the round-trip numbers.

Base: upstream `dev` fd984a9 or later.
* Fork branch: `337-selectivity-impl`.
* Sandbox branch: `claude/opal-milestone-1-337-selectivity-impl`.

## Coordination
Two open PRs touch the same files:
* PR 341 (#336: verbs, opal_setup, the legacy adapter, init_from) will merge first;
* #342 (plots, opal_obj configuration metadata) comes after it.
Expect one rebase onto dev after each merges. Keep your changes in clearly separated functions where you can, to make the rebases mechanical. Don't edit plots.R or the plot-style code: #342 owns them. The fit-output relabelling that touches plots waits until #342 merges.

## Target (checkable)
1. The form registry gets slot names, natural units, transforms, defaults and the guards (5.12a tables).
2. The configuration stores selectivity in natural units, with config_format 2. Format 1 is rejected with the rebuild message.
3. opal_config() defaults and form() starts are in natural units; the no-grid rule applies (setup_selectivity_no_grid).
4. parameter_values() and priors() accept `slot =` as specified: vector order, duplicates, an error for a name not in the form. The logitnormal prior; student and beta rejected on selectivity in 1a.
5. opal_setup() converts to engine slots: the tolerance on default bounds, the init clamp, infinite bounds. It raises the new §9 messages: value, plateau, outside_grid, grid, implausible_width, no_grid. Remove the "from stage 1a (#337 step b; not raised yet)" markers and register the ids in the catalogue test.
6. init_from() and opal_from_legacy(): conversion and the clamp rule (config_selectivity_clamped), as specified.
7. print and summary of a configuration, and opal_estimates(fit, cfg = NULL), per the "Fit outputs" subsection. opal_compare() relabels only.
8. The IO yellowfin user article writes its selectivity with slot names in natural units. The developer article (dev/vignettes) may keep engine values through init_from().

## Acceptance (from the issue and the spec)
* Round-trip tests natural → engine → natural for every slot of every form, on two grids including a non-uniform one, and for ages with dt < 1.
* A model configured in natural units has the same objective at the same parameters as today's configuration, priors included. Test this on opakapaka, io_yft and wcpo_bet.
* init_from() on the bundled 0.2.0 fits reproduces their objective (within 1e-10 relative, as the spec says).
* Every new message has a test that raises it.
* The timing-ab and memory gates must pass. PR 341 just failed them, from per-call overhead in opal_setup(). Measure opaka_setup and io_yft_setup before and after, as the CI harness does, and keep each within +5% of dev.
* The full suite and R CMD check with tests pass. NEWS goes in pr-draft.md only.

## Rules
* Send a short early design message, then wait for my answer. Cover:
  * where the conversion lives (one module), and the registry shape;
  * how setup and the adapter call it;
  * the order of work;
  * the files you will change;
  * anything in the spec you think is wrong.
* R set-up: `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1` from sandbox main, in the background.
* Push the PR branch only until the pre-PR review. After any review, fixes go to `tmp-*` fork branches only. A force-push may be refused in your session; if so, tell me, and I'll push it.
* No `code-review` skill. Report to the orchestrator (session_01DnfY2KFsN352tQp3kpf3R6) with send_message, and never quote external text.
