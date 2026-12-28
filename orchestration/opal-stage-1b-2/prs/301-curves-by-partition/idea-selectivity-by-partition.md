# Curves by partition: the project lead's idea for selectivity

2026-12-28. **Decided by the user:** the engine keeps its curves by partition now, before #301 B2 (design check, decision 1). The same day the user put this forward, to be reviewed and discussed before it is built:

> Selectivity belongs to fisheries and fisheries belong to areas (one fishery per area). Within area selectivity at length should apply to all sex and or growth morph partitions, selectivity at age could be allowed to vary across partitions by fishery. Does this make sense and or fit with what you were thinking?

## What to review

1. **Does it make sense** as a rule for the model: one fleet, one area; one curve at length per fleet for all sexes and morphs in it; a curve at age that may differ by partition? Think as a stock assessment scientist: what does each curve stand for (contact and gear at length, availability at age), what is identifiable from which data, what do Stock Synthesis, MULTIFAN-CL, CASAL and others do?
2. **Does it fit** DESIGN 5.4, 5.5, 7, 8.2 and the prototypes, and what does it make simpler (composition product, W, cap per area, fleet's area, reports, the tables the user sees)? What does it close off?
3. **One known conflict, found by the orchestrator.** The North Pacific blue shark base case (`case-studies/npo-bsh/model-files/ss3/00-s6-base/control.ss_new`, size selectivity, lines 246 to 279 and the parameters below them) has a female curve *at length* that differs from the male one for 12 of its fisheries (option 4: peak, two widths, end, and a scale), and a male dogleg for F18. DESIGN 8.2 lists it for stage 11a, for April 2027. The North Pacific swordfish base case (two sexes) has one length curve per fleet for both sexes, as the idea says.
   Test it with numbers: with the case study's own growth by sex, how closely can a common curve at length times a curve at age by sex give the selectivity at age *and* the length composition by sex of these fisheries? Say for each fishery with an offset how large the difference is, and whether it would matter for the fit. A scale alone (females less available at every length) is one number by sex and no curve: is that the missing piece?
4. **Indices** (each belongs to a fleet: is one area always right?), fleets as areas, mirrors across areas, morphs that differ only in growth, movement within a fleet's year.
5. **What the engine should hold and what the configuration should allow** are two questions. Give the options, at least: (a) the idea as a rule of the engine; (b) the engine takes a version of each component per partition, the idea is the default of setup, and another curve at length for one sex has to be asked for; (c) the idea as a rule, with a scale by sex. For each: results, accuracy, speed, size of the change, what the user sees, what happens to blue shark. Recommend one.
6. Anything the user should know that nobody asked.

Report only. Small scripts in `orchestration/opal-engine-design-check/prototypes/06-selectivity-by-sex/` if they are worth keeping, with a README of one page. Write the review to `review-selectivity-idea.md` beside this file: the answer in five lines first, plain words.

## Decided (user, 2026-12-28)

> Sure, we can make my idea the default but have an option where a user can specify selectivity at length differently for different partitions (sex or growth morph). I think it should be more general than just sex.

So option (b), for partitions of any kind. Building: `brief.md`. Permanent home: DESIGN 5.5 and its decision log, ENGINE-SPEC 3 and 6, CONFIG-SPEC, with that pull request; until then the devlog.
