# #256: the user's style changes (2026-12-11, after the pre-PR review fixes)

Apply on `256-plot-opal-data` (f77ae0d). New code goes in a new file (e.g.
`R/plot-style.R`), not in `R/opal-data.R` or `R/conditions.R`; existing
plots in `R/plots.R` stay unchanged (a later issue can move them to the same
style).

1. **opal palette for discrete colours.** Internal named vector of the opal
   brand colours, as defined in opal-documentation
   (`assets/opal-sc22-wp.qmd`, commit 415c163, "Colours sampled from the
   opal logo"):
   navy `#013282`, ocean `#064E8F`, midblue `#066AA7`, blue `#0181C3`,
   teal `#27A7BE`, aqua `#7DD2DB`, gold `#FCCF43`, coral `#D92208`
   (greys: truth `#4D4D4D`, obs `#B3B3B3`, struct `#8C8C8C`).
   An internal helper picks discrete colours: up to ~6 categories from a
   fixed, well-separated order of the brand colours (e.g. teal, navy, gold,
   coral, midblue, aqua; check they are distinguishable side by side);
   more categories use turbo.
2. **Many or continuous colours: turbo.** `ggplot2::scale_fill_viridis_d()` /
   `_c()` with `option = "H"` (`begin = 0.1, end = 0.8`, `na.value = "gray70"`).
   ggplot2's viridis scales use viridisLite, which ggplot2 already depends
   on: no new dependency (do not add `viridis`).
3. **Clean theme.** An internal theme used by every `plot.opal_data()` type:
   white panel with a thin black border, dotted `gray70` major and minor
   grid lines, white strip (facet header) background, white legend keys;
   no grey background or grey facet headers. The user's reference:
   `panel.background = element_rect(fill = "white", color = "black")`,
   `panel.grid.major/minor = element_line(color = "gray70", linetype = "dotted")`,
   `strip.background = element_rect(fill = "white")`,
   `legend.key = element_rect(fill = "white", color = "black")`.
4. **Catch as bars.** One panel per units (weight and numbers cannot be
   stacked together), bars per calendar year stacked by fishery (fleet
   label), sub-year rows summed to their year (say so in the caption and
   docs). This replaces the lines and settles review S2/Q4 (no lines across
   gaps, no mixing of resolutions). Fishery colours from item 1 (turbo when
   there are many fisheries).
5. **Availability back to bubbles.** Points at each observation's time,
   area by relative size within the row, as in the first version (the user
   prefers them to tiles despite the overlap). Keep small observations
   visible (a minimum point size), use some transparency, colour by data
   kind from item 1.
6. Tests: the theme is applied (e.g. `panel.background` fill white), catch
   bars sum sub-year rows to the year total (numeric check), the palette
   helper returns brand colours for few categories and turbo for many.
   Re-render all PNGs.
