# #244 verbs: worker brief (wave 3 orchestrator, 2026-12-13)

Issue draft: `../../issue-draft-12-verbs.md` (upstream #244) plus the project
lead's scope comment posted on #244: `../../issue-comment-244-form-verb.md`
(`form()`, a parameter-values verb, a settings verb and getter, `weights()`
and `priors()` additions, `summary.opal_config()`). Spec: opal
`dev/CONFIG-SPEC.md` §6.2 (verbs), §9.3 (messages), §5 (tables). DESIGN.md
§5-7, §11 (verb-naming question: raise concerns in the PR, do not block).
Base: upstream `dev` 3efc6f8. Fork branch `244-verbs`; sandbox branch
`claude/opal-milestone-1-244-verbs` (notes.md, pr-draft.md there).

## Accepted items routed to #244 (`../../gap-routing.md`)
* U2, U3, A4-A7, A13 (summary): as in the scope comment and in
  `../../prototypes/config-gaps/report.md` (read the A4-A7 and A13 rows).
* U5 (revised): the default preset will write default priors and bounds
  (#246). `priors()` must accept `prior = "none"` and `par1 = "init"`; the
  parameter-values verb sets bounds.
* U6: calendar, age and grid settings (`dt`, `first_year`, `last_year`,
  `year_start_month`, `n_age`, `length_bin_*`, `weight_bin_*`) are read-only
  after creation: the settings verb refuses them with a message to rebuild
  with `opal_config()` (setup's stale-row check is #243's).
* `weights()` with a Dirichlet distribution adds or removes the
  `composition_dispersion` rows (#240 writes none by default, DQ2).
* `form()` defaults: 0.2.0's `get_map()` estimate rules per slot (#246's
  data-driven start values come later; leave a hook, not a dependency).

## Acceptance
* Per verb: verb and the equivalent direct table edit give `identical()`
  configurations; documented rows written; an example.
* Options today's engine cannot run are written as rows (setup, #243, rejects
  them with a stage message): do not reject them in the verb unless the spec
  says so.

## Coordination
* #242 (legacy preset, adapter) runs in parallel. Put verbs in their own files
  (e.g. `R/opal-verbs.R`); keep edits to shared files (`R/opal-config.R`,
  CONFIG-SPEC) small and list them in notes.md. CONFIG-SPEC: you own §6.2 and
  §9.3 verb text; #242 owns §8.3.
* 0.2.2 maintenance PRs touch `R/opal-object.R` and `R/opal-fit.R`; avoid them.
