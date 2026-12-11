Title: DESIGN.md: milestone 1 wave 1 decisions, open questions and progress

Updates `dev/DESIGN.md` at the end of wave 1 of milestone 1 (docs only; no issue).

* §9 Decisions: model units declared once (`length_units`, `mass_units`,
  `count_units`) and named observation units replace the "fishery-term lengths
  in cm" row (#255); catch units required in `opal_data()` (#255); overlapping
  times within a year are an error (#238); validation messages are classed
  conditions (#238).
* §11 Open questions: default spawning fraction of the new engine;
  fishery-term selectivity form; seasons that cross the year end (#239);
  composition samples with their own bins (#241, #243).
* §8.1: a progress line for stage 1a (#254, #257, #258 merged; #239-#248
  remaining). Status line date updated.

Checked against the merged `R/opal-data.R`, `R/opal-units.R`, `R/conditions.R`
and CONFIG-SPEC §5.2, §5.12, §9, §10. The unit settings and setup conversion are
specified but not yet implemented (#239, #243). No NEWS entry, as for #250 and #253.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2K7Q8YbsLWBPf37gQv
