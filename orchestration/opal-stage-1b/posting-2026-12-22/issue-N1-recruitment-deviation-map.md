# Recruitment deviation map: per step, per year, fixed and tied deviations

dev/DESIGN.md §5.4; brought forward from stage 7 (item 14 of the engine study's work plan).

### Goal

The engine takes recruitment deviations as `rdev = M z`: M built by `opal_setup()` from the configuration, a density on z, and the bias adjustment computed from M.

### Scope

* M from tables that exist: `recruitment.deviations` (`"per_step"`: the identity; `"per_year"`: one column per model year; `"per_event"`), and the `recruitment_deviation` rows of `parameters` (`estimate = FALSE` at 0: a zero row; a `share` label: tied deviations, one column). No new column.
* `recruitment(deviations = "per_year")` runs (lifts that part of `stage_recruitment`).
* Bias adjustment per settlement event from the map, `sigma_R^2 diag(M M')`, 0 for a deviation fixed at 0; by estimation mode (b = 1 when z is a random effect or sampled; the ramp only for penalised fits). The initial-age deviations follow the same rule. This is where the reset to b = 1 lands, with contract v7 (decided 2026-12-20); 0.2.x gets the Methot-Taylor helper and a warning (#359) and the aligned `init_bias_adj_a` default (#358) only.
* A deviation is indexed by its spawning step, as in stage 1a and as SS3 and MFCL do (decided 2026-12-20). CONFIG-SPEC (the sentence #347 adds) and the verb documentation say so (the recruits of the deviation at step s enter at step s + 1 under the legacy timing), and `years =` in the verbs (#347) addresses the spawning year.
* Contract v7: the estimated vector is z; lands before #309.

### Acceptance

* Identity map: objective and gradient identical to the engine without a map on every bundled model (golden unchanged).
* Per year on a quarterly model: equals a hand-built indicator matrix; `sigma_R` documented as an annual SD.
* A deviation fixed at 0 has b = 0; tied deviations share one estimate; each tested with verbs and with direct edits.
* A Laplace fit with `"per_year"` runs on `opal_baseline`; OSA and simulation work with the map (full-likelihood build).

### Dependencies

#298 (builds M), #300 (penalty and bias adjustment), #301 (fits). Before #309.

### Design note

§5.4; invariant 3 (the map is data); §7 "recruitment deviations can be per event or per year"; "the deviation term stays pluggable: deviations are passed to a density". Smooth bases are later maps, behind the engine study's gate. Under a later state-space mode the map is not used. Whether z is centred or scaled by sigma_R under MCMC is tested together with the harvest-rate cap (#351), not decided on general grounds: Kim (2026, doi:10.1016/j.fishres.2026.107890) found that the same feasibility rule behaves differently under the two forms.
