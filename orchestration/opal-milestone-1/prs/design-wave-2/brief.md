# DESIGN.md wave 2 updates: worker brief (approved by the user 2026-12-12)

Docs-only PR on opal `dev/DESIGN.md` (base: upstream `dev` 3467c8d or later;
fork branch `design-wave-2`). Read DESIGN.md §8, 9, 11 first; keep its style
(tables, short rows, CONFIG-SPEC section pointers, issue numbers in
parentheses). Do not touch other files.

1. §9 Decisions, new rows (decision | reason):
   * Zero catch means no catch (#239) | a zero row and a missing row are the same observation; neither sets the calendar, splits or pulses.
   * The model length grid is uniform settings rows, derived from the data's modal bin widths or set by the user; composition samples off the grid are rebinned by fractional overlap by default, strict alignment a setting (#241) | samples keep their own bins; one rule reproduces 0.2.0's mapping; an explicit-edges table can come later without a layout change.
   * Every configuration row records its origin: default, data, preset or user (#240, #241) | users see what was derived and what they changed.
   * Calendar, age and length-grid settings are fixed once the configuration is built; change them by rebuilding with `opal_config()` | per-step, per-age and per-bin rows depend on them.
   * Default priors and bounds: the default preset writes weakly informative priors and bounds (0.2.0's rules, centred on the data-derived start values, #246), visible as table rows and changed with `priors()` and the parameter-values verb (#244); the legacy preset keeps 0.2.0's values | defaults are visible and editable (principle 3); fits are stable out of the box.
   * Index observation terms (creep, extra SD, hyperstability) belong to the index series, not to catchability versions (#240) | varying q by season does not multiply them.
   * Forms, parameter values and settings are set by verbs (`form()` and others, #244) as well as by direct edits | changing a form replaces dependent parameter rows, which is error-prone by hand.
2. §8.2 Requirements, new rows: discards with retention curves (selectivity times retention as two versioned components) | swordfish/longline fleets, SS3 habit | after April; age compositions with ageing error | case studies with otolith data | after April, with a contract bump (as conditional age-at-length).
3. §11 Open questions, new entries: spawning shares over overlapping partition groups (sex by area) and whether `partition()` writes cell-level groups (stages 7, 11); priors on derived quantities such as depletion; a per-year (fishery-term) unit for index creep, which is per index row in 0.2.0 (CONFIG-SPEC section 10).
4. §8 progress: a stage 1a line: calendar and `opal_config()` (#239), parameters and likelihood tables (#240), structure tables and the model length grid (#241), IO yellowfin long tables (#247) done; next the legacy adapter (#242), verbs (#244), data-driven defaults (#246), setup (#243), string names (#245), vignette (#248).

PR draft (`pr-draft.md`): title "DESIGN.md: milestone 1 wave 2 decisions, open questions and progress"; summary list of the four groups; no NEWS entry (docs only). Verify: the site link check (`dev/check-site-links.py`) if DESIGN.md is on the site, and that the file renders as markdown.
