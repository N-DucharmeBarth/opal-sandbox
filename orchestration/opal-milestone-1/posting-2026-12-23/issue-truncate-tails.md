With `tails = "truncate"` and `min_size` or `max_size`, observed fish outside the size range are **added to the end bins**, while predicted fish outside it are **dropped** and the rest rescaled (CONFIG-SPEC section 5.10: "observations are pooled either way"). The end bins then compare different things. The default, `"accumulate"`, treats both sides alike and is not affected. Where no observed fish lie outside the range, today's `"truncate"` is right.

No bundled model or case study is known to use `"truncate"`. The review of #221 raised this.

## Evidence

100 data sets simulated from Opakapaka with 5, 15 and 30% of the fish outside the range, `sigma_r` fixed at the truth. Mean bias:

| Outside | Tails | B0 | Final depletion | Fishery 1: length at 50% selected | Fishery 1: selectivity width (median) |
| --- | --- | --- | --- | --- | --- |
| none | all bins | 0% | +1% | 0% | 0% (-1%) |
| 5% | `"accumulate"` | +1% | 0% | 0% | -2% (-9%) |
| 5% | `"truncate"`, today | **+86%** | +14% | -2% | +12% (+7%) |
| 5% | dropped on both sides | 0% | 0% | 0% | +9% (0%) |
| 15% | `"accumulate"` | +2% | 0% | 0% | -3% (-6%) |
| 15% | `"truncate"`, today | **+11%** | -1% | **-56%** | **+123%** (+151%) |
| 15% | dropped on both sides | 0% | -2% | 0% | +91% (+38%) |
| 30% | `"accumulate"` | +2% | 0% | 0% | -4% (-7%) |
| 30% | `"truncate"`, today | **+606%** | +27% | **-46%** | **+80%** (+66%) |
| 30% | dropped on both sides | 0% | -2% | 0% | +94% (+45%) |

Dropping the tails on both sides keeps B0 right but loses information on selectivity, so `"accumulate"` is the better default. Scripts and tables: `orchestration/opal-milestone-1/prs/sigma-r-penalty/results.md` in the sandbox, part 2.

## Decision (2026-12-23)

* **New engine (#300): both settings, documented, `"accumulate"` stays the default.**
  * `"accumulate"`: fish outside the range go to the end bins, in data and prediction. For most models.
  * `"truncate"`: fish outside the range are **dropped on both sides**, and the sample size is that of the fish inside. For fish that were not sampled reliably outside the range, such as below a minimum landing size.
* Today's behaviour is kept under the **legacy preset** only, to reproduce earlier results, with a setup message.
* **Current engine (0.2.4 and `dev`)**: a warning when `"truncate"` is used and the data hold fish outside the range. It names the fleets and the share of their fish outside, and gives the ways out: `"accumulate"`, or leave those fish out of the data. No result changes.
* The help of `weights()`, `prep_lf_data()` and `prep_wf_data()` says when to use which, with the figures above.

## Acceptance

* The simulated compositions above recover B0 and selectivity at 50% under both settings of the new engine, within the study's error.
* With no fish outside the range, `"truncate"` is the same before and after.
* The warning appears once per component, and not when no fish lie outside.
* Legacy results unchanged.
