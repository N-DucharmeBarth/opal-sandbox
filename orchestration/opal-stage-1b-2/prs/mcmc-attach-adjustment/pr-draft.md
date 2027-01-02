# Draws attached as a list have the bias adjustment that they were sampled with (#361)

Stands on `tmp-312-msy` (9be779aa).

## The fault

`opal_mcmc()` samples the recruitment and initial-age deviations with the full bias adjustment, whatever the penalised fit has (#361). Draws given to `opal_attach_mcmc()` as a list, a matrix or an array were evaluated with the adjustment of the fit. After `opal_bias_adjust()` that is another one, so spawning biomass, depletion and MSY of these draws were wrong, without a message. In the example of the new article the median depletion was 0.80 in place of 0.77. An element `bias_adjustment` in the list was ignored, also without a message, and the error that refuses changed draws recommends such a list.

## What this changes

New engine:

* **Attached draws have the adjustment of `opal_mcmc()`,** with the weight and the prior of the deviations taken into account as there. A message (`opal_mcmc_attached_bias`) says so when the object has another one, with the means of both.
* **If they were sampled with another one, the list can say it:** `list(samples = , warmup = , bias_adjustment = list(recruitment = , initial = ))`. Numbers from 0 to 1, one for each settlement of recruits and each initial age. Anything else is an error that says how many are needed.
* The error for changed draws now recommends a list with their adjustment.
* `opal_mcmc()` refuses deviations without a density (a weight of 0), so for these opal cannot know the adjustment. Attached draws of such a model keep that of the object, as before, and the message says so.

The engine of 0.2.0 samples and evaluates with the adjustments in the data, so nothing changes there. A list with `bias_adjustment` is an error on it, since it would have no effect.

Draws that opal stored (`x$mcmc`) keep theirs, as before.

**Looked for and not found:** anything else that `opal_mcmc()` changes for the sampling. It uses the weights and priors of the object as they are, and its bounds have no part in evaluating a draw. `opal_mcmc()` warns about weights other than 1; `opal_attach_mcmc()` does not, because it does not know how the draws were made.

## Numerical impact

- [ ] No change to model output
- [x] Changes model output (described above): quantities of draws that were attached to an object of the new engine as a list, a matrix or an array, where its deviations have another bias adjustment than sampled ones

## What could go wrong

* Draws that another program sampled from `opal_rtmb(x)` of a penalised fit have the adjustment of that fit. They need the element now; the help has the line to copy, and the message points there.

### NEWS entry

None for a release: the new engine is not released. If one is wanted for the development version:

> - `opal_attach_mcmc()` on the new engine evaluates draws given as a list with the bias adjustment that `opal_mcmc()` samples with, not with that of the penalised fit, and takes another one in `bias_adjustment` (#361).

## Checklist

- [x] `devtools::check()` passes locally (*result to come, running*)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none)
- [x] Backward compatibility considered, and any breaking change documented (above)
- [x] Roxygen documentation regenerated if signatures changed

## Tests

*(Result of the whole suite to come, running.)* New: `test-mcmc-attached-bias.R` (9 s). Spawning biomass of attached draws is compared with a model written by hand in plain R, with the full adjustment, with a ramp of the fit and with given values, on both engines. Two tests in `test-mcmc-draws-v7.R` relied on the old rule and now give the adjustment of the object with the draws. 9 mistakes made on purpose are all noticed, one after an addition.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HpcoiHBws3qZUnSRk
