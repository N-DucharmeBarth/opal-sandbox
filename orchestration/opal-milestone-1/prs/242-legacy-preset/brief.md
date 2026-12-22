# #242 legacy preset and adapter: worker brief (wave 3 orchestrator, 2026-12-13)

Issue draft: `../../issue-draft-10-legacy-preset-adapter.md` (upstream #242).
Spec: opal `dev/CONFIG-SPEC.md` (all of it; §8.3 legacy rows, §5.9, §9).
DESIGN.md §5-7 (inv. 4 and 5: 0.2.0 reproduced exactly, no contract bump).
Base: upstream `dev` 3efc6f8 (0.2.1 released; includes #262-#264, #268).
Fork branch `242-legacy-preset`; sandbox branch
`claude/opal-milestone-1-242-legacy-preset` (notes.md, pr-draft.md here).

## Accepted items routed to #242 (`../../gap-routing.md`)
* U1: the adapter writes per-step catchability versions of one index (io_yft
  `llcpue`, one series with seasonal q) as separate 0.2.0 indices
  (`cpue_data$index`). Identical objective to four series while the
  index_observation terms are fixed and lambdas equal.
* A1: mirrors in `version_map`: duplicate the version's slots into each mapped
  fleet and share map levels.
* A3: an exported helper writing fitted estimates into `parameters.init`
  (e.g. `init_from(cfg, fit)`); #248 uses it.
* A11: spec §8.3 rows for `wf_addtocomp`, `wf_tails`, `wf_edge_tol`, `wf_cap`,
  `wf_upper_edge`, `lf_allow_misaligned`.
* U5: the legacy preset keeps 0.2.0's priors and bounds exactly (the default
  preset's data-driven priors are #246's).
* U4: `origin` column on parameters, likelihood, versions (in dev): decide
  what origin the #239/#240/#241 default rows carry under
  `preset = "legacy"` (open from wave 2) and say it in the spec.

## Hand-offs from wave 2 (STATUS.md 2026-12-12)
* #242 writes `len_bin_*` / `weight_bin_*` settings from the legacy data list.
* Absent catch = zero catch (zero catch means no catch; #239 rule) also in
  the adapter (from the #247 review).
* `io_yft_obs` keeps SS3's true last bins (195-198, 198+); the legacy path
  must still reproduce the bundled `io_yft` data list exactly.

## 0.2.1 behaviour to keep (`../../../opal-0.2.1-maintenance/handoff-milestone-1.md`)
* `makeadfun_args` restrictions (#265) on anything the adapter passes through.
* Pooled end-bin edges (#221); `rebin_matrix()` unchanged.
* Random-effect start check only for unfitted objects; refits start from the
  configured random effects.

## Coordination
* #244 (verbs) runs in parallel. Put the preset and adapter in their own files
  (e.g. `R/opal-legacy.R`); keep edits to shared files (`R/opal-config.R`,
  CONFIG-SPEC) small and list them in notes.md. CONFIG-SPEC: you own §8.3 and
  the legacy preset text; #244 owns §6.2/§9.3 verb text.
* 0.2.2 maintenance PRs (#274, #279, #270) touch `R/opal-object.R` and
  `R/opal-fit.R` in parallel; avoid changes there, or report them first.
