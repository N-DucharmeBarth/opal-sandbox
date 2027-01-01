# Article: a first assessment on the new engine

## What this changes

A new article, `vignettes/new-engine.qmd`, right after the quickstart under "Assessment workflow". It takes the Opakapaka data from plain tables to a checked posterior on the engine `"event_walk"`, for a reader who knows Stock Synthesis or MULTIFAN-CL.

* **The model** comes from `opal_data()`, `biology()` and `opal_config()`. The first fit uses the defaults and stops at a bound. The article explains the message and then makes three changes, each with its reason.
* **Diagnostics first:** index fit, data weights, estimates, a profile over B0 by component and by fleet, a grid over steepness, MCMC and its check. Stock status comes after them.
* **The two engines:** the quickstart model gives the same results on both. The article's own model does not under the default rules: B0 is 8% higher on the new engine, because of selectivity at length within an age (#417). The article shows this and says why.
* **What does not work yet** is a table with the issues. Its column "runs" or "stops" is made by calling the functions when the page is built.

Each of the eight other articles has a note of two sentences at its top: it uses the engine of 0.2.0, the present default, with a link to the new article. Nothing else in them changes.

MCMC draws come from `inst/extdata/new_engine_cache.rds` (0.7 MB), made by `data-raw/generate-new-engine-cache.R` from the article's own chunks.

### NEWS entry

> - New article "A first assessment on the new engine": a model from plain tables on `opal_setup(engine = "event_walk")`, its fit, profile, grid and MCMC, and what does not work on that engine yet.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## What could go wrong

* The article stops the site build when its text is no longer true: the engines differ on the quickstart model, a profile point or the MCMC check fails, or the model is no longer the one that was sampled. Then run the script of the cache again.
* When a function starts to work on the new engine, the table says "runs", but the sentences around it need an edit by hand.
* It adds about 80 seconds to the site build, measured on four cores.

## Checklist

- [ ] `devtools::check()` passes locally (not run: no code of the package changes)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (none)
- [x] Roxygen documentation regenerated if signatures changed (none changed)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Frx9SQtQ99vQBXqgc
