# #320 replication: does stage 1a replicate the case studies? (final run, 2026-12-24)

**Yes, for every stored fit stage 1a can express, and no number, name or message was found to be wrong.** The fits it cannot express are known gaps, each with a stage and, mostly, an issue.

opal upstream `dev` 59bd47ab, R 4.6.2. Every replication script of the first run (12864ad3) ran **unchanged**, and every objective, estimate, derived series, simulated refit and OSA value is the same. The only differences are intended changes: outputs are named (#348), OSA marks only rows with a residual as included (#349), and one wrong setup message is gone. One report per case study in `<case-study>/report.md`.

| Case study | Replicates | How far | Not expressible yet |
| --- | --- | --- | --- |
| IO yellowfin (quarterly, 2 stored fits) | yes, both | identical inputs, objective and gradient; refit; verb-built C2 equals C2 term by term | nothing |
| North Pacific swordfish (12 fits) | O2, O2b, both sex treatments | identical; verb build equal at the stored estimates (2.5e-12), its own refit 1.6 higher (a local minimum) | O1 family: fixed selectivity at age (stage 5, #308); D: four seasons within a step (stage 6, #308) |
| EPO bigeye (quarterly, 2 fits) | O2 | identical; verb build equal to 8e-8 | O1: fixed selectivity at age (stage 5, #308) |
| South Pacific albacore (15 fits) | no stored fit; an annual variant exactly | 1.33 units in the verb build from a units dependence of `lf_addtocomp` (#352) | 11 fits: seasons within a step (stage 6); 4: quarterly steps with annual recruitment (stage 7); O1 family also fixed selectivity (stage 5) |
| Simulation studies | no opal fits | the studies' removal and observation timing match opal's | Pope mid-step, Baranov, mid-step biology (stages 5, 6, 10) |

## What it cannot express, and where it comes

| Missing | Stage or issue |
| --- | --- |
| Seasons within a step (annual ages, seasonal catch) | stage 6; import in #308 |
| Selectivity fixed at age; time blocks | stage 5; #308 |
| Annual recruitment in quarterly steps | stage 7 |
| An age-0 first class | #360 |
| Annual rows (no month) with an October model year | stage 1b, #298 |
| Simulation through the interface | #363 |
| Age-specific K through `biology()`, `share` in `parameter_values()` and other short forms | #381 |
| Growth given as length and SD at age | no issue: `issue-draft-empirical-growth.md` |

## What is awkward

Gone since the first run: outputs by engine position (#348), a stored object without its configuration (#348), quarterly compositions with annual steps and non-finite starts that did not explain themselves (#347), rows addressed by step instead of year (`years =`), wrong setup messages (#347).

Still there:

* **A fit with no standard errors says nothing** (EPO bigeye, all 262 `NA`, Hessian not positive definite). Draft `issue-draft-silent-na-se.md`.
* **Plots of real models**: up to 169 composition panels with no way to choose; one y scale in `plot_cpue()`. Draft `issue-draft-plot-arguments.md`.
* An estimated selectivity location off the length grid is silent; `unused_3` slot names appear in an error. Draft `issue-draft-selectivity-messages.md`.
* Catchability is the centred value; the usual q comes from `opal_catchability()` (#302).
* One value and one slot per `parameter_values()` call, `initial_f` for every fishery, `biology()` without units, `summary()` printing priors that are off (#381 covers most).
* A verb build from another platform differs by default where that platform differs: bias adjustment 1 (albacore 14340 against 5785), a local minimum from the data-derived start (swordfish; #381 asks for the advice).

## Second pass after #379 (`dev` abd9c282, 2026-12-24)

Every replication script was rerun unchanged on `dev` with #379 and the credit PR (#396). Stored-fit replications are unchanged. One verb-built number moved, by intent.

| Where | What changed |
| --- | --- |
| Albacore verb build (`03b`) | fixing the last 3 recruitment deviations now sets their bias adjustment to 0, and says so. Refit 5783.15 -> 5782.05; at the legacy estimates with opal's defaults 14340.40 -> 14311.77 (`swpo-alb/tables/03-verb-bias0-at-legacy-estimates.csv`). With both adjustments at 0 (`03d`): 5783.73, as before |
| Albacore and swordfish verb builds | `parameter_values(estimate = TRUE)` on initial deviations now says their adjustment became 1; `init =` on a parameter with a default prior says the prior moved |
| IO yellowfin article model (`03-verb-built.R`, messages shown) | `init_from()` now says the fit's `log_lf_tau` values are not carried over (multinomial compositions do not use them) |
| Fits and objectives elsewhere | unchanged: the moved priors have lambda 0 in the albacore build and the swordfish objective is the same 2444.303 |

**Does setup or a verb now say that the albacore recruitment deviations were adjusted?** Partly. The verbs say what they change (3 deviations to 0, the initial ones to 1). Neither says that the estimated recruitment deviations keep the default adjustment of 1, which is what moves the legacy estimates to 14312 (against 5785): `opal_setup()` gives only the units and defaults messages, because `opal_bias_adjust()` cannot be applied to this model. So the warning of the first final run stands for a user porting a fit that had no adjustment.

The new messages read correctly (counts, indices, the printed calls' values). One observation: the swordfish verb build prints 34 default-prior messages of about 300 characters each, one per `parameter_values()` call, which hides the two bias messages.

The article renders, shows no new message, and its two test files (extended) and the setup catalogue test pass. The two small differences in the albacore perturbed-refit tables (an unconverged start) also appear with the old `dev`, so they are run-to-run noise and those tables were left as they were.

## For the project lead

* #320 can close on this summary once the article PR (branch `320-article-named-outputs`) is merged.
* Four issue drafts to post or drop: silent `NA` standard errors, plot arguments, selectivity messages, empirical growth.
* New fact for the IO yellowfin data: 69 composition samples are in quarters with no catch, so C2 and the article's models compare them with a flat composition. The new warning says so; whether the data are right is a question about the data.

The first run's summary is in the git history of this file.
