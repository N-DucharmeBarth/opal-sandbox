# design-wave-1: pre-PR review

Branch `design-wave-1` (fork N-DucharmeBarth/opal), head `139283f`, base
upstream `dev` `323ad5f` (merge-base equal). `dev/DESIGN.md` only, +28/-3.
Checked against `dev` (`R/opal-data.R`, `R/opal-units.R`, `R/conditions.R`,
`R/plot-opal-data.R`) and `dev/CONFIG-SPEC.md` at `323ad5f`. Line numbers are
in `dev/DESIGN.md` at `139283f`.

**Verdict: no blocking findings; 1 should-fix, 5 nits.** Every brief item is
covered and every checked statement is true of dev or of the spec.

## Blocking

None.

## Should-fix

1. **§9 units row, line 730: "rather than assumed" is not true, and
   `"weight"` / `"numbers"` are missing.** The code and spec keep two
   keywords that mean "already in the model's units, never converted"
   (`"weight"`, `"numbers"`; `R/opal-units.R`, spec §3 and §5.12), index units
   default to `"numbers"`, and bin edges without `bin_units` are in the model's
   units. So the unit is sometimes assumed, and "setup converts them" covers
   named units only. Scenario: a reader of §9 concludes every observation unit
   is recorded and converted, then meets `"numbers"` in the data. Fix: add
   "`"weight"` and `"numbers"` (and bin edges without `bin_units`) mean the
   model's units and are not converted" to the row, and change the reason to
   "a recorded unit is stated once, in the data, and converted, not assumed
   from the model's".

## Nit

1. **Line 634, first mention of CONFIG-SPEC.** DESIGN.md never named the
   file before this diff (grep: no earlier hit), and the new text cites it
   four times. Write `dev/CONFIG-SPEC.md` once, at the first mention (line
   634), then "CONFIG-SPEC section N" as now.
2. **Line 732, reason column.** "A month covered twice would count the same
   observation twice" is off: the two rows are different observations of the
   same month (code comment: "must not cover a month twice"). Fix: "A month
   covered by two rows has two values, and the data would not say which
   holds; keep one time resolution per year."
3. **Lines 769-770.** "The legacy preset keeps f = 1": spec §10 item 1 says
   both presets keep f = 1 in stage 1a. Say "Both presets keep f = 1 in stage
   1a (CONFIG-SPEC section 10)". Not wrong as written (it follows the brief).
4. **Line 730.** The three unit settings and the setup conversion are
   specified but not in code (#239, #243; spec §5.2, §5.12), and the row
   reads as current. Append "(settings: #239; conversion: #243)" to the
   decision, or leave and keep the PR text's caveat. Also the row is about
   three times as long as its neighbours; splitting the observation-units
   clause into its own row would match the table's one-decision-per-row shape.
5. **Line 801, "(#241, #243)".** Follows the brief, but in the spec's §11
   table the bin settings (`length_bin_*`, `composition_allow_misaligned`) are
   in `settings` (#239) and `setup_bins` is #243; #241 is timing, versions,
   recruitment, spawning, partitions, outputs. Orchestrator to confirm
   "#239, #243" is not meant.

## Checked and clean

* **Scope.** One commit; only `dev/DESIGN.md` changed; `git diff --check`
  clean, no tabs, no touched headings (contents links and anchors resolve),
  no other text changed. `dev/check-site-links.py` checks a rendered site, not
  `dev/`. No NEWS entry: #250 and #253 changed `dev/DESIGN.md` only.
* **Status line and §8.1 progress.** Date style as before; #254, #257, #258
  are the merged PRs for `opal_data()`, `plot.opal_data()` and named units
  (merge commits on `dev`); "#239 to #248 (CONFIG-SPEC section 11)" matches the
  spec's issue table (#238 and #255 are the merged ones). Placed under the
  stage table as a paragraph, no new table.
* **§9 units row.** Unit names t, kg, lb, n, 1000s, cm, mm, in match
  `.opal_unit_catalogue`; defaults cm, kg, 1000s and "biomass in tonnes" (kg x
  1000s) match spec §5.2; "annual rates and ages in years" matches §5.12;
  setup converts "with a message" (`setup_units_converted`, spec §5.12,
  §9.4); issue/section references #255, §5.2, §5.12 are right.
* **Catch units required.** `data_units_missing` in `R/opal-data.R` when
  neither `catch` nor `fleets` gives units (no default; indices default to
  `"numbers"`, so the row correctly names catch).
* **Overlap rule.** `.opal_data_check_overlap()` applies to catch (per
  fleet), indices (per series) and compositions (per fleet, type, sex) within
  a year; annual vs monthly or seasonal, and a month inside a season, are the
  cases; condition `data_time_overlap`; #238.
* **Classed conditions.** `R/conditions.R`: class `opal_<id>`, `opal_condition`,
  then error/warning/message and `condition`; ids from spec §9; #238.
* **§11.** New questions match spec §10 (default spawning fraction, stage 7;
  fishery-term selectivity, stage 5; both spec items are marked "to be carried
  to DESIGN.md"), stage numbers match §8.1 (5 = versions-plus-map helper and
  selectivity, 7 = L and spawning). The season-across-year-end question is not
  answered anywhere in the spec (`year_start_month`, §4.2, §5.2); the
  generalised-composition question is open (spec §3.4, `setup_bins`).
  New "Time" and "Data" groups use the existing bold-heading layout and sit
  before "Catch"; bullets use the existing `- ` form and sentence length.
* **Style.** Two-column §9 rows, issue numbers in parentheses as the table's
  existing cites, "section N" (not "§") as the rest of the document.
* **Rest of the document.** No other passage contradicts the new rows (§5.7's
  table lists `units` columns only; "fishery-term" occurs only in the changed
  row).
