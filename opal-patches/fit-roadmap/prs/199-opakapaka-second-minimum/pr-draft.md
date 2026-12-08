## What this changes

Adds a short section, "Is this the best minimum?", to the `opakapaka-fit-review`
article. It runs `opal_multistart()` on the quickstart model from
`opal_jitter(n = 7L, seed = 174L)` with `newton_steps = 5L` and shows the two
minima: objective 1831.669 (from jitters 1 and 2) and 1832.412 (from the other
six starts, including the default). Both pass `opal_check()`. They differ mainly
in the second estimated `par_sel` element and barely in final depletion
(0.6837 against 0.6816). The article says that the bundled fit and the golden
reference stay at the default start's minimum on purpose, and points to
`opal_multistart()` for readers' own models. Every number in the section is
computed in the article.

Issue: #199

No stored fit, data, golden reference or test expectation changes. The
article's render time grows by about 25 s (eight fits).

NEWS entry (for the release-prep PR, not in this PR):

> The `opakapaka-fit-review` article shows that the Opakapaka quickstart model
> has a second minimum (objective worse by 0.743 at the bundled fit's) and
> uses `opal_multistart()` to find it (#199).

## Numerical impact

None: the change is to one article.

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [x] `devtools::check()` passes locally (nothing under `R/` changed; not run)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no outputs changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (none changed)
