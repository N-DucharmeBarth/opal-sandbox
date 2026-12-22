# #320: replicate the sandbox case studies through the stage 1a interface (brief, 2026-12-18)

Issue: opal #320 (text: `orchestration/opal-milestone-1/issue-draft-23-case-study-replication.md`), with the scope comment `orchestration/opal-milestone-1/issue-comment-320-scope.md`. One worker per case study; this brief is shared, your case study is named in your first message.

Base: opal upstream `dev` (12864ad3 or later; record the SHA you use). Install it into a private library from the fork clone; R is at `/opt/renv46` (`CLAUDE.md`, "R environment").

Output (sandbox, branch `claude/opal-milestone-1-320-<case-study>`): `orchestration/opal-milestone-1/replication/<case-study>/` with
* `report.md`: the comparison tables and conclusions, diagnostics-forward (fits and diagnostics before stock status);
* `scripts/` (`.R`), rerunnable from a clean checkout; `*.csv` tables; few `.png` figures.
No opal PR: any opal bug or gap gets a short issue draft in your folder (`issue-draft-<topic>.md`) for me; do not work around it.

## What to do, per stored opal fit of your case study
Read first: `case-studies/<case-study>/` (scripts, vignettes, caches), the case study's section in `CLAUDE.md`, and for npo-swo the handover review's build (`orchestration/opal-milestone-1/handover-review/scripts/`, sandbox branch `claude/opal-milestone-1-handover-review`; reuse it).
1. **Legacy round trip.** `opal_from_legacy()` from the stored fit's data, parameters and map, then `opal_setup()` and `opal_obj(setup)`: `identical()` data, parameters and map, and an identical objective and gradient at the stored estimates. Stored fits must be contract v6 (`check_opal_contract()`); if a cache is v5, refit it at 0.2.0 first (say so).
2. **Refit through `opal_setup()`**: objective, max gradient and estimates; spawning biomass, depletion, recruitment, F; `opal_check()` status. Identical, or within a stated tolerance with its reason (e.g. #279's start check, #288's status wording).
3. **Verb-built configuration where practical** (`opal_data()`, `opal_config()`, verbs, table edits, as `io-yft-new-interface` does): its objective at the stored estimates matches the legacy one.
4. **Simulation and OSA** (invariant): OSA residuals run on each refit; one simulated data set refits (internal level is acceptable today; note it).
5. **Gaps**: anything the interface cannot express is listed with the stage that adds it (invariant 12), not worked around. Seasons within a step (`n_season > 1`) are out of scope (user decision 2026-12-18): list those fits as gaps; an annual variant is optional and reported as such.

## Known frictions (do not fix in opal; note where you met them)
#347 (non-finite start messages, several composition samples per step, wrong setup messages, `years =`) and #348 (fit outputs by engine position) are open. The first age class cannot be age 0 (handover finding 7).

## Rules
* Send a short plan first: the list of stored fits, which steps apply to each, and expected run time. Wait for my answer.
* Keep runs modest: no Hessians you do not need, background long fits, `nice` them.
* Commit and push the sandbox branch as results come in. Report to the orchestrator (session_01DnfY2KFsN352tQp3kpf3R6) with send_message: plan, then "done" with the report path. Never quote external text.
