# Stage 1b: new engine — scope proposal (for the project lead, 2026-12-15)

Sources: opal `dev/DESIGN.md` (dev 549945f) §5-8, 11; `dev/CONFIG-SPEC.md`
§5.12, §5.13, §9.5, §10 and Appendix A; milestone 1 records on
`claude/opal-milestone-1-orchestrator` (README "End-of-wave 3 DESIGN.md
proposals", gap-routing.md, cleanup-backlog.md, reservations and config-gaps
reports); #281's draft.

## 1. What stage 1b is

DESIGN §8.1: "New engine: the event-walk loop in operator form, with the
state carrying a partition axis (§5.1); likelihoods indexed by observation
event; adapter removed. Key test: golden tests match under the legacy
preset." Schedule (§8.3): February to mid-March 2027, ahead of stages 5-7,
8 and 11a on the April path.

So 1b ports today's behaviour, not new science: harvest-rate catch, f = 0 /
f = 1 timing, one partition, the 0.2.0 likelihoods, run from the
configuration tables. Every option the 0.2.0 engine lacked stays rejected by
`opal_setup()` with its later stage (spec §9.5), except the 1b messages
(`stage_outputs`, `stage_year_start`) and #281.

## 2. In 1b

| # | Item | Source | Why 1b |
|---|---|---|---|
| a | Engine reads setup output built from the tables; adapter and `cfg$legacy` removed | DESIGN §8.1 | the stage itself |
| b | State `N[age, p]`, flat partition axis (length 1), no time dimension | D1, §5.1, App. A | the stage itself |
| c | Event-walk loop over a per-step event list (inflow, survival, record, transition) built in R | §5.2-5.3, 5.8; inv. 2, 3 | the stage itself |
| d | Likelihoods indexed by observation event; objective = sum of reported terms | §8.1; inv. 6 | the stage itself |
| e | Form registry consolidation: one registry read by verbs, setup, defaults, docs and the engine | M1 end-of-wave proposal; `R/opal-forms.R` from #243 | the engine dispatches on it |
| f | Slot counts from the registry; per-version parameter vectors of any length | M1 proposal (4), R6 | the engine's parameter layout is new anyway |
| g | Cubic-spline selectivity, any number of knots (`cubic_spline`, `cubic_spline_monotone`) | R6 (#243's registry and spec §9.5 say stage 5; DESIGN §8.2 after April) | see decision B5 |
| h | Uncentred stored q: `config_format` 2, migration at start values, unfished-equilibrium start rule | spec §5.12 (D5 narrowed) | spec: "stage 1b, which removes centring" |
| i | `outputs` rows drive the ADREPORT set (target, age range, `vulnerable_biomass`) | R8, `stage_outputs` (1b) | spec §9.5 |
| j | Model years split by `year_start_month` (October-September models) | `stage_year_start` (1b) | spec §9.5 |
| k | #281 phased random effects (option 1) | #281, gap-routing R1 | already in the milestone |
| l | Laplace inner state independent of evaluation history | #232 note | acceptance criterion of the engine, not its own issue |
| m | Length-grid plus group as a setting (legacy: renormalise; default: accumulate in the end bins, as SS3) | spec §10 Q6, DESIGN §11 | see decision B4 |
| n | Table-keyed `init_from()` (data-frame method) | #242 review D1, reservations C2/D10 | the 0.2.0-keyed list dies with the adapter |

## 3. Moved out of 1b

| Item | To | Reason |
|---|---|---|
| Analytic (profiled) q | stage 8 (catchability through the helper) | Spec §5.12 already says "engine stage 8, not before 1b"; for a lognormal index it gives the same MLE as an estimated q, so nothing on the April path needs it; it needs the uncentred q (h) first. |
| Saturating Dirichlet-multinomial | composition likelihood options (DESIGN §8.2, after April) | A new likelihood form, not a port; the name is reserved (#243), adding it later is additive. |
| `fishing_mortality_*` output options | stage 3 | R8: F options from stage 3; 1b only lifts `stage_outputs` for the other rows. |
| Projections, MSY and `get_*()` on the new engine | stage 2 / stage 3 | See decision B3: 1b keeps them working through a 0.2.0-shaped report rather than rewriting them. |
| Kept dispersion rows changing meaning under `weights()` | milestone 1 cleanup / later | Configuration, not engine. |

## 4. Open design decisions (wave 0), with recommendations

**B1. What setup hands the engine, and what happens to the 0.2.0 engine.**
Options: (1) the new engine replaces `opal_model()` everywhere in 1b, and the
0.2.0 call form `opal_obj(data, parameters)` and v6 saved fits go through
`opal_from_legacy()`; (2) the 0.2.0 engine stays, frozen, for v6 objects and
the 0.2.0 call form until stage 4 (contract v7 and saved-fit rebuild), and
every configuration runs on the new engine.
*Recommend (2):* the golden and equality tests need the old engine as the
reference during 1b-3, and stage 4 already owns the saved-fit rebuild.
Prototype P1 (below) informs the input format: an event list per step,
index sets for partitions and versions, observation records.

**B2. Catchability centring under the legacy preset.** Uncentred q is the
same model for a free q (same MLE, same fitted values), but the optimiser's
path, the bounds and the priors differ, so golden tests would no longer match
bit for bit. Options: (1) a legacy-only setting keeps centring
(`index_centring`, legacy TRUE, default FALSE); (2) drop centring everywhere
and accept the golden change under the numerical-change protocol.
*Recommend (1):* invariant 4 stays exact and the protocol is not needed in 1b.

**B3. The report and the downstream functions.** Nine files outside the engine read the 0.2.0
report (`number_ysa`, `sel_fya`, ...): projections, plots, sensitivity,
validation, catchability, lifecycle. Options: (1) the new engine also reports
the 0.2.0 fields for one-partition models, so every exported function works
unchanged; stage 2-3 replace them with `get_*()`; (2) port each consumer in
1b. *Recommend (1)*, with a test that runs each exported function on a
new-engine object and compares with 0.2.0.

**B4. Length-grid plus group.** *Recommend:* a setting in 1b (legacy
`"renormalise"`, default preset `"accumulate"`), since the default preset has
not been released; if you would rather keep the default unchanged until the
contract bump (stage 4), the setting still lands in 1b with both presets on
`"renormalise"`.

**B5. Cubic-spline selectivity in 1b or stage 5.** DESIGN §8.2 places it
after April; #243's stage message names the new engine. *Recommend:* in 1b,
as the last small issue, because it is the only form that exercises
variable slot counts (f); without it that code is untested until stage 5.

**B6. Milestone due date.** *Recommend* 2027-03-15 (DESIGN §8.3,
"February to mid-March").

Prototype in the design pass (one, if you approve): **P1, event-walk cost.**
A minimal event-walk engine in the sandbox, run on Opakapaka and IO yellowfin
under the legacy preset: objective and gradient identical to `opal_model()`,
tape size and gradient time against 0.2.0, and per-event versus batched
composition records. DESIGN §5.8 and principle 2 require the loop to be no
slower; App. A's prototypes tested layouts, not the dispatch loop or
per-event likelihoods. The other decisions need no prototype.

## 5. Planned issues (14 new, plus #281; first version said 13)

Keys are placeholders until the issues are numbered. Kind: decision / work /
docs.

| Key | Title (short) | Kind | Depends on |
|---|---|---|---|
| B1 | Engine inputs and the fate of the 0.2.0 engine | decision | P1 |
| B2 | Catchability centring under the legacy preset | decision | - |
| B3 | Report shape and downstream functions in 1b | decision | - |
| S0 | Stage 1b specification (`dev/ENGINE-SPEC.md` or CONFIG-SPEC §12) | docs | B1-B3 |
| E1 | Form registry: one source for verbs, setup, defaults, docs and the engine; slot counts from the registry | work | #243, #245 merged; S0 |
| E2 | Setup builds the engine inputs: event list per step, partition and version index sets, biology versions, observation records (plain R, no AD) | work | S0, E1 |
| E3 | Engine core: `N[age, p]`, event-walk loop, operators, harvest-rate catch, legacy initial state, one survivorship calculation | work | E2 |
| E4 | Likelihoods and priors by observation event; objective = reported terms; golden tests under the legacy preset | work | E3 |
| E5 | Object workflow on the new engine and adapter removal (`opal_obj(setup)`, fit, MCMC, phases, multistart; 0.2.0-shaped report; `cfg$legacy` removed; table-keyed `init_from()`; `stage_year_start` lifted) | work | E4 |
| E6 | Uncentred catchability: `config_format` 2, migration, start rule, `opal_catchability()` on the new engine | work | E4 (B2) |
| E7 | `outputs` table drives the ADREPORT set (`stage_outputs` lifted, `vulnerable_biomass`) | work | E5 |
| E8 | Length-grid plus group setting | work | E4 (B4) |
| E9 | Cubic-spline selectivity with any number of knots | work | E1, E4 (B5) |
| V1 | 1b validation: timing against 0.2.0, sandbox case studies on the new engine, articles and DESIGN.md progress | docs | E5-E9 |
| #281 | Phased random effects (existing) | work | #243 merged; before E5 (both touch the phases code) |

Order: B1-B3 (you) -> S0 -> E1 -> E2 -> E3 -> E4 -> {E5, E6, E8, E9} -> E7 ->
V1; #281 in parallel from the start. Critical path S0-E5 is six sequential
PRs, about one a week from February.

No overlap with milestone 1's open work: #243 (setup), #245 (string names),
#248 (vignette), #288 and the cleanup PR stay in milestone 1; E1 starts only
after #243 and #245 merge.

## 6. Revision after the issue-set review (2026-12-15; `review.md`)

The drafts, not this proposal's tables, are current. Changes:

* B2/E6: string setting `catchability_unit` (`"centred"` / `"uncentred"`) in
  place of `index_centring`; the stored q is in that unit. Migration: legacy
  configurations stay centred with q unchanged; default-preset estimated,
  unshared q converted; fixed or shared q stay centred with a message
  (converting them changes the model).
* B3/E5: the question is where downstream functions get the 0.2.0 data list
  as well as the report. Proposed: an internal "0.2.0 view" built from the
  engine inputs, with report fields from a plain-R replay off the tape; the
  adapter stops feeding the engine and its builders move into the view.
* Event order at f = 1 (movement, ageing, spawning, settlement) stated in
  B1 and E2; setup field `setup$engine_inputs`, `setup$engine = "event_walk"`.
* Golden acceptance: Opakapaka identical; other bundled models identical
  except CONFIG-SPEC §8.5's recompute exceptions.
* E2 owns `stage_year_start` and `stage_vector_basis`; S0 settles the rule for
  annual observations in split model years and `parameters.share` across
  versions.
* E3/E4 get an internal tape builder and a bare fit; E6 and E9 fit-level
  acceptance depends on E5; E3 gets the two-identical-partitions test and the
  #232 history test.
* E1 no longer depends on S0 (runs alongside it) but follows #243, #245 and
  the milestone 1 cleanup PR.
* E5 moves the benchmark harness onto the new engine and keeps the 0.2.1-0.2.2
  behaviours; E7 covers every `outputs` column; V1 adds the baseline refresh
  and the sandbox contract pins.
* Dates: E6 and E9 end after E5; V1 2027-03-10 to 03-19; milestone due
  2027-03-19 (was 03-15).

## 7. Revision 2: decisions 1, 1, 3 and an end-of-February finish (project lead, 2026-12-15)

* #293 option 1: the 0.2.0 engine is removed in 1b; contract v7 and rebuild of v6 fits (stage 4's contract items) move into 1b. #294 option 1 (`catchability_unit`). #295 option 3: downstream functions ported in 1b, no 0.2.0 view.
* Six new issues: N1 reference harness against opal 0.2.1 (separate library), N2 `opal_from_legacy()` for seasonal models and `sel_fa_external`, N3 removal of the 0.2.0 engine and adapter with contract v7, N4 projections at 0.2.0 scope, N5 `get_*()` outputs and plots, N6 MSY, OSA residuals, sensitivity, validation and catchability.
* Calibration: milestone 1 was planned for 11 weeks and is finishing in about 2; stage 1b is discounted to about a third of the original estimate (sequential critical path, exactness debugging, holidays). Plan ends 2027-02-26 (milestone due date), leaving March and April for stages 5-7, 8/11a and the continuous-F prototype.
* Applied by `revise-stage-1b.sh`.
