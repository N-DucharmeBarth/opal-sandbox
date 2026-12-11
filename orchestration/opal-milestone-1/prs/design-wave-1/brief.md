# DESIGN.md updates at the end of milestone 1 wave 1 (user-approved 2026-12-11)

One docs PR into opal `dev` (fork branch `design-wave-1`, from upstream `dev`
323ad5f or later), touching `dev/DESIGN.md` only. Keep the document's style
(sentence length, section layout, §12 "Maintaining this document"). No NEWS
entry needed for DESIGN.md (check how #250/#253 handled it and follow that).

## §11 Open questions: add

* Framework (or a stage-7 group): what is the new engine's default spawning
  fraction (the fraction of the step at which spawning output is taken)?
  0.2.0's legacy preset keeps f = 1 (CONFIG-SPEC); the new engine needs its
  own default by stage 7.
* Sequencing and contract (stage 5): should selectivity get a fishery-term
  form? Stage 1a keeps selectivity in engine slots because the SS3-term
  conversion is not injective.
* Time (for #239): which calendar and model year does a season whose months
  cross the year end (for example December to February) belong to, and
  where is its midpoint, given `year_start_month`?
* Data (for #241/#243): how does setup map composition samples that carry
  their own bins (generalised size compositions) onto the model's length
  structure?

## §9 Decisions: change and add

* Change the row "Configuration tables use fishery-term units (annual rates,
  ages and lengths in years and cm) from stage 1a; the adapter converts to
  the engine's scales": lengths, weights and numbers are in the model's
  units, declared once by `length_units`, `mass_units` and `count_units`
  (defaults cm, kg, thousands, so biomass is in tonnes); observations may
  give named units (`opal_units()`: t, kg, lb, n, 1000s, cm, mm, in) and
  setup converts them with a message (#255, CONFIG-SPEC §5.2, §5.12).
* Add: catch units are required in `opal_data()` (no default) (#255).
* Add: rows of one table whose times overlap within a year (annual with
  monthly or seasonal; a month inside a season) are an error in catch,
  indices and compositions (#238).
* Add: validation messages are classed conditions `opal_<id>` plus
  `opal_condition`, with ids from CONFIG-SPEC §9 (#238).
Use the table's existing columns (decision | reason) and cite issues/PRs as
the table does.

## §8 Roadmap: progress

* Stage 1a: started; merged `opal_data()` (#254), `plot.opal_data()` (#257),
  named units and `opal_units()` (#258); remaining items #239-#248. Follow
  how §8 records progress (if it has no progress notation, add one short
  line under stage 1a, not a new table).

## Check

Every statement against the merged code on `dev` and CONFIG-SPEC; links and
cross-references inside DESIGN.md still resolve; `dev/check-site-links.py`
if it applies to `dev/`.
