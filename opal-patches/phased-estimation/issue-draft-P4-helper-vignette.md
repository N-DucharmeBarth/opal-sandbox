# Phased estimation 4/4: `opal_phases()` helper and vignette example

Sub-issue of #<phased estimation>. Depends on P2 (P3 for a random-effects
example).

## Change

- [ ] `opal_phases(x, ...)`: build a cumulative `phases` from parameter
      names, all elements of a parameter in one phase, e.g.
      `opal_phases(x, log_B0 = 1, par_sel = 2, rdev_y = 3)`; parameters not
      named are in phase 1, elements fixed by `x$map` are `NA`. Returns a
      list to pass to `opal_update(phases = )`.
- [ ] A vignette section (in `assessment-tools.qmd` or a new article): a
      phased fit from poor starting values, compared with the one-phase fit
      from the same values (objective, gradient check, per-phase records).
- [ ] Export, roxygen, `man/`, `_pkgdown.yml` reference entry, NEWS.

## Tests

* `opal_phases()` output passes P1's validation and gives the expected
  phase sets; unknown names and non-positive phases error.

## Open question

Which model for the vignette example: Opakapaka (fast, but may not need
phasing) or a converted model where a one-phase fit from poor starting
values actually goes wrong.
