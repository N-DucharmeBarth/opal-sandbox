# #347: setup and start messages (brief, 2026-12-18)

Base: upstream `dev` (12864ad3 or later; rebase before the pre-PR review). Fork branch `347-setup-start-messages`; sandbox branch `claude/opal-milestone-1-347-setup-start-messages` for notes and `pr-draft.md` (this folder).

Issue text: `orchestration/opal-milestone-1/issue-draft-31-pre-320-setup-start-messages.md` (posted as #347). Evidence and file pointers: findings 4, 9, 10 and 15 of `orchestration/opal-milestone-1/handover-review/report-part1.md` on sandbox branch `claude/opal-milestone-1-handover-review` (its `scripts/` reproduce each case: albacore quarterly start, `HR_ALB_LF=quarterly`, swordfish `parameter_values(index = 2021)`).

## Scope
The four changes of the issue, nothing else. Notes:
* Non-finite start: diagnose from the report at the start, in R; no engine change, no change to any objective. Keep it cheap on the success path (only evaluate the report when the objective is not finite).
* Several composition samples per fleet and step: a classed setup message (CONFIG-SPEC section 9 catalogue). Do not change how 0.2.0 aggregates.
* Message fixes: `setup_composition_n` tests the effective n after `n_cap` and `var_adjust`; the integerisation message only for the Dirichlet-multinomial; value messages once per setup (not per `opal_estimates()` or plot call).
* `years =` / `steps =` in `parameter_values()` and `priors()` for step-indexed rows; CONFIG-SPEC states which step a recruitment deviation is indexed by (the spawning step today). No change of meaning.
* Seasons within a step stay refused; make sure the refusal says they are out of scope for stage 1a.
* Open PR #346 (cleanup) touches setup validation and may merge first: rebase onto it if it has, and keep the diff away from its catch-validation code.

## Rules
* Read `opal-patches/ORCHESTRATION.md` (worker sections) and DESIGN §5-7 first.
* Send a short design message first (where each check lives, message classes and wording, the `years =` resolution rule), then wait for my answer.
* A test that fails on `dev` for each change; full suite; R CMD check; NEWS in `pr-draft.md` only (title on line 1 as `# <title>`, blank line, body; "Closes #347").
* Measure `opal_setup()` time on io_yft against dev (CI gate +10%).
* Push the PR branch only until the pre-PR review; fixes after any review go to `tmp-*` fork branches.
* Report to the orchestrator (session_01DnfY2KFsN352tQp3kpf3R6) with send_message: design, then "ready" with the head SHA. Never quote external text.
