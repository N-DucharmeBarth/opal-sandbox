# Configuration gap review: routing of accepted items (user accepted U1-U8, 2026-12-12)

Report: `prototypes/config-gaps/report.md`. Workers of the issues below read this file.

| Item | Issue | What |
|---|---|---|
| U1 | #242/#243, #248 | Adapter writes per-step catchability versions of one index as separate 0.2.0 indices (`cpue_data$index`); vignette uses `vary("catchability", "llcpue", by = seasons())`. Identical objective to four series while index_observation terms are fixed and lambdas equal. |
| U2, U3, A4-A7, A13 (summary) | #244 | See `issue-comment-244-form-verb.md`. |
| U4 | #240, #241 | `origin` column on parameters, likelihood, versions (done in those PRs). |
| U5 (revised by the user 2026-12-12) | #246, #244 | The default preset writes default priors and bounds: 0.2.0's rules (`get_bounds()`, `get_priors()`: normal priors centred on the start values, B0 SD 1, q SD 1.5, selectivity SD 2, growth), centred on #246's data-derived start values, `origin = "default"`, listed by a setup/config message. Changed with `priors()` (incl. `prior = "none"`, `par1 = "init"`) and the parameter-values verb for bounds (#244). The legacy preset keeps 0.2.0's values exactly. Spec §5.9 default for `prior` changes from "none" to these rules (#246). |
| U6 | #243, #244 | Calendar, age, grid settings read-only after creation; setup rejects stale row counts. |
| U7 | #240 | `newton_steps` setting renamed `catch_newton_steps`. |
| U8 | #240 / spec | Ids that cannot fire in 1a marked "from stage 5/6", exempt from the message test. |
| A1 | #242 | Mirrors in `version_map`: duplicate the version's slots into each mapped fleet, share map levels. |
| A2 | #246 | `biology()` takes fixed vectors at age or length (weight, spawning potential, fecundity, M, maturity, sex ratio). |
| A3 | #242 (used by #248) | Exported helper writing fitted estimates into `parameters.init` (e.g. `init_from(cfg, fit)`). |
| A8 | #243 | Reject a `target` on every setting that does not define one. |
| A10 | #243 | Spec §6.1: `opal_obj(setup, control, metadata, makeadfun_args)`; fit options stay arguments. |
| A11 | #242 | §8.3 rows for `wf_addtocomp`, `wf_tails`, `wf_edge_tol`, `wf_cap`, `wf_upper_edge`, `lf_allow_misaligned`. |
| A12 | #248 | Per-quarter index mean scaling as one visible data-preparation line (or q shift). |
| A13 | #243 | `print.opal_setup()` and a table of the messages setup issued. |
| A14 | #243 | Message when both `phases` rows and `parameters.phase` are set. |
| A15 | #246 | B0, not R0, from the catch magnitude. |
| A16 | #248 | SS3 bias-adjustment ramp as a direct edit with `get_bias_adj_vector()` (default all 1 is in #240). |
| B1-B8 | later stages | STATUS follow-ups. |
| C1-C3 | DESIGN.md | End-of-wave proposals (§8.2 rows for discards/retention and age compositions with ageing error; §11 priors on derived quantities). |

## From the 0.2.1 maintenance job (user, 2026-12-12; PR #266 review, #222/#224)
| Item | Issue | What |
|---|---|---|
| M1 | #246 | Growth-SD defaults under `growth_sd_model = "sd"`: CV x the curve's length at A1/A2, per growth curve once partitions exist. |
| M2 | #246 | A usable data-driven start for cessation growth (the current default fits no bundled data set); consider it for #246's acceptance. Comment text: `orchestration/opal-0.2.1-maintenance/comment-draft-246-cessation-defaults.md` on branch `claude/opal-0.2.1-maintenance-orchestrator`. |

## From the 0.2.1 job: #281 (milestone "Stage 1b: new engine"), reservation in 1a
| Item | Issue | What |
|---|---|---|
| R1 | #243 (spec text in its PR) | The 1a format already holds #281's option 1: `parameters.random` and `parameters.phase` per row. Spec §5.9 says: a `random = TRUE` row with a phase earlier than the last is free there as a penalised fixed effect and integrated out in the last phase; its hyperparameter rows (e.g. `log_sigma_r`) must not be free in a phase where it is a fixed effect (`setup_phase`-type error). On the 0.2.0 engine, setup rejects a random row free before the last phase with a stage message naming stage 1b (#281), not a format error. No new columns. |
