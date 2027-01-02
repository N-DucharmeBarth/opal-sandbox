# Articles: a first assessment on the new engine, and moving a model to it

## What this changes

Two new articles under "Assessment workflow", after the quickstart.

**"A first assessment on the new engine"** takes the 'opakapaka data from plain tables to a checked posterior on the engine `"event_walk"`, for a reader who knows stock assessment and a little R. The first fit uses the defaults and stops at a bound; the article explains the message and makes three changes, each with its reason, and then the bias adjustment of recruitment. Then it asks whether the fit is good: `opal_fit_summary()`, the plots of indices, length compositions and mean lengths, one-step-ahead residuals and the trend in recruitment, each with what to look for. A profile over B0, a grid over steepness, and MCMC with its check and its priors follow. Stock status and MSY come last and are short.

**"Moving a model of opal 0.2.0 to the new engine"** is one page. An imported model gives the same results on both engines. A model built with the new default rules does not: B0 is 8% higher here, because of selectivity at length within an age (#417).

Both link to "opal benchmarked against SS3" where they speak of SS3.

Each of the eight other articles has a short note at its top: it uses the present engine, which is still the default, with a link to the new article. Nothing else in them changes.

MCMC draws and the B0 with one rule changed come from `inst/extdata/new_engine_cache.rds` (0.7 MB), made by `data-raw/generate-new-engine-cache.R` from the articles' own chunks. Every result in the text is calculated by the page.

### NEWS entry

> - New articles "A first assessment on the new engine", with a model from plain tables, its fit, profile, grid and MCMC, and what does not work on that engine yet, and "Moving a model of opal 0.2.0 to the new engine".

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## What could go wrong

* The articles stop the site build when their text is no longer true: the engines differ on the quickstart model, a check fails, a residual interval leaves out 1, projections start to work, or the model is no longer the one that was sampled. Then change the sentence, or run the script of the cache again.
* They link to `opal-ss3-benchmark.html`. Merge that article first or together with this, or `dev/check-site-links.py` fails.
* They add about 1 minute 45 seconds to the site build, measured on four cores.

## Checklist

- [ ] `devtools::check()` passes locally (not run: no code of the package changes)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (none)
- [x] Roxygen documentation regenerated if signatures changed (none changed)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Frx9SQtQ99vQBXqgc
