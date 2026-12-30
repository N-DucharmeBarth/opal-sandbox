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

Open: (1) **user:** build #360 or not; (2) after that, **user:** correct the bundled example (stored fits, references and pages change).
