# #360, the first age class can be age 0: what was found (2026-12-30)

Issue read live (no comments): `opal_config(min_age = )` is 0 or `dt`, default `dt`; ages in years are then given and shown as they are; existing configurations stay identical.

**The setting works by halves on 0.2.0, and the bundled Opakapaka example shows it.** `opaka_quickstart_inputs()` sets `min_age = 0`, `A1 = 0`, `A2 = 43`. Labels, selectivity at age and the plots read `min_age`; growth never has: `opal_model()` counts its ages from 1 (`R/model.R:125`, so since the first version). The example's fish are therefore one year ahead in growth. The help of `opaka_data` states the right values: A1 = 1 stands for SS3 age 0.

| | as bundled (A1 0, A2 43) | as the help says (A1 1, A2 44) | Stock Synthesis |
|---|---|---|---|
| Mean length of the youngest class, cm | 19.2 | 6.0 | 6.0 |
| Unfished spawning biomass per recruit | 18.76 | 16.39 | 16.40 (4785.86 / exp(5.67638520257), `dev/vignettes/opakapaka.qmd:866`) |
| B0 | 4,499 | 4,490 | |
| R0 | 239.8 | 274.0 | 291.9 |
| Last-year spawning biomass / B0 | 0.682 | 0.682 | |
| Objective | 1832.41 | 1832.47 | |

Spawning biomass by year differs by less than 0.1%: the fit takes the shift up in recruitment (R0 12% low; recruits by year 0.3 to 3 times the others, as the series moves by about a year). Both fits converge (code 0) and both end with "The fit check failed", which was not looked into here. Library: opal at 9992dbe1; scripts in `study/`.

The converter of the sandbox gives positions instead of ages, so our case studies are not affected.

**User, 2026-12-30: build it.** The first age class can be age 0 or one step; the default stays one step.

For the brief: `opal_config(min_age = )`; ENGINE-SPEC R43; one place for the ages of growth on the new engine (`first_growth_age`), with the reference ages, `growth_t50`, `growth_age_offset`, the K multipliers, vectors at age, selectivity at age, names of estimates and tables. While today's engine is there, the adapter gives it reference ages as positions, or setup stops for `min_age = 0` on it: never the half rule. An import of a 0.2.0 list keeps growth from 1, and says so when its `min_age` is 0. Tests: 0, and one step with every age shifted by hand, give identical inputs; swordfish B7 without shifted ages; existing configurations bit for bit. After #427 (same setup code), before #308 and #311; 18 to 26 January.

**User, 2026-12-30:** the bundled example is corrected right after #360, in a pull request of its own (`../../issue-draft-04-opaka-growth.md`).

With #435 (default fecundity left behind by a change of growth or length-weight), 18 to 26 January: same code.
