# #246 data-driven defaults: worker brief (wave 3 orchestrator, 2026-12-14)

Issue draft: `../../issue-draft-15-data-driven-defaults.md` (upstream #246).
Spec: opal `dev/CONFIG-SPEC.md` (§5.9 parameters incl. the `prior` default, §5.12, §6.2 verbs as merged in PR 282, §9). DESIGN.md §2 (principle 3), §5-7.
Base: upstream `dev` 6e7878b or later (contains #240, #241, #244 verbs, #274). Fork branch `246-data-driven-defaults`; sandbox branch `claude/opal-milestone-1-246-data-driven-defaults`.

## Accepted items routed to #246 (`../../gap-routing.md`)
* U5 (revised): the default preset writes default priors and bounds: 0.2.0's rules (`get_bounds()`, `get_priors()`: normal priors centred on the start values, B0 SD 1, q SD 1.5, selectivity SD 2, growth), centred on the data-derived starts, `origin = "default"`, listed by a config/setup message. Spec §5.9 default for `prior` changes from "none" to these rules. The legacy preset (#242) keeps 0.2.0's values exactly.
* A2: `biology()` takes fixed vectors at age or length (weight, spawning potential, fecundity, M, maturity, sex ratio) as well as parameters.
* A15: B0, not R0, from the catch magnitude.
* M1: growth-SD defaults under `growth_sd_model = "sd"`: CV x the curve's length at A1/A2, per growth curve once partitions exist.
* M2: a usable data-driven start for cessation growth (the current default fits no bundled data set). Comment text: `orchestration/opal-0.2.1-maintenance/comment-draft-246-cessation-defaults.md` on branch `claude/opal-0.2.1-maintenance-orchestrator`.
* A16 is only the SS3 bias-adjustment ramp (#248); #240 already writes the all-1 default.

## Hand-offs
* #241: write the length grid from growth and biology `version_map` rows with target NA (as recorded 2026-12-12).
* #244 (merged): `form()` defaults go through `.opal_form_defaults()`; data-derived starts replace `init` there (selectivity starts per fleet from composition modes/spreads, growth starts). Messages naming `biology()` already exist in the verbs (verb_form_values, verb_no_rows): make them true.
* `setting()` treats `n_age` as settable while unset (#244 S5); `biology(n_age = )` should set it.
* Pending (do not pre-empt): the 1a reservation review (`../../prototypes/reservations/report.md` when it lands) and the form-registry proposal may add rows or a registry; keep per-form defaults in one place so they can move into a registry.

## Coordination
* #242 (legacy preset) is being rebased and reviewed; avoid `R/opal-legacy.R`. #243 (setup) starts after the 0.2.2 PRs: setup messages listing defaults are #243's; #246 writes the rows and the config-time message.
* 0.2.2 maintenance (#279, #270) touches `R/opal-object.R`, `R/opal-fit.R`, `R/opal-lifecycle.R`, `R/opal-cache.R`: avoid.
* Fix commits after any review go to a `tmp-*` fork branch first and reach `246-data-driven-defaults` only after an independent review (user rule, 2026-12-14).

## Reservation decisions (user, 2026-12-14; `../../gap-routing.md`, reservation section)
* R11: parameter values, bounds and priors always in table units; a prior's density applies on the estimation scale of the row's `transform` (0.2.0 behaviour, no Jacobian). The default priors (U5) follow this rule; state it where the defaults are documented.
* R6/form registry: keep per-form defaults in one place (they will move into the registry); do not assume 6 selectivity slots in new code.
* D5: stored catchability is uncentred q (follow-up issue 19 changes the existing rows and the adapter); write any catchability start in that unit.
