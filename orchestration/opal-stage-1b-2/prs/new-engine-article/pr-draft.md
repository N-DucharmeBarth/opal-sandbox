# Articles: a first assessment on the new engine, and moving a model to it

## What this changes

Two new articles under "Assessment workflow", after the quickstart.

**"A first assessment on the new engine"** takes the Opakapaka data from plain tables to a checked posterior on the engine `"event_walk"`, for a reader who knows stock assessment and a little R. The first fit uses the defaults and stops at a bound; the article explains the message and makes three changes, each with its reason. Index fit, data weights, a profile over B0 by component and by fleet, a grid over steepness, and MCMC with its check come before stock status. It ends with what does not work yet, as a table with the issues, and where to go next. The column "stops" of that table is made by calling the functions when the page is built.

**"Moving a model of opal 0.2.0 to the new engine"** is short. An imported model gives the same results on both engines. A model built with the new default rules does not: B0 is 8% higher here, because of selectivity at length within an age (#417). It shows spawning biomass beside the SS3 models of these data and draws no conclusion from it: the engine of 0.2.0 is nearer in level, for one simulated data set and models that differ in more than this rule.

Each of the eight other articles has a short note at its top: it uses the present engine, which is still the default, with a link to the new article. Nothing else in them changes.

MCMC draws and the B0 with one rule changed come from `inst/extdata/new_engine_cache.rds` (0.7 MB), made by `data-raw/generate-new-engine-cache.R` from the article's own chunks.

### NEWS entry

> - New articles "A first assessment on the new engine", with a model from plain tables, its fit, profile, grid and MCMC, and what does not work on that engine yet, and "Moving a model of opal 0.2.0 to the new engine".

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## What could go wrong

* The articles stop the site build when their text is no longer true: the engines differ on the quickstart model, a profile point or the MCMC check fails, or the model is no longer the one that was sampled. Then run the script of the cache again.
* When a function starts to work on the new engine, the table says "runs", but the sentences around it need an edit by hand.
* They add about one and a half minutes to the site build, measured on four cores.

## Checklist

- [ ] `devtools::check()` passes locally (not run: no code of the package changes)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (none)
- [x] Roxygen documentation regenerated if signatures changed (none changed)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Frx9SQtQ99vQBXqgc
