# New engine: selectivity by length keeps its curve within an age

Closes #417. Rule R58 of `dev/ENGINE-SPEC.md`; `dev/DESIGN.md` §5.5, §5.6, §8.2.

## What changes
With selectivity by length, the fish that a fleet takes now have the lengths and the weight of the *selected* fish of their age, as in Stock Synthesis. Before, they had those of all fish of that age. This changes length and weight compositions, catch in weight (so the harvest rate) and indices in weight. Numbers caught at age, selectivity by age and the harvest cap are as before.

* Default preset of the new engine only. The legacy preset keeps the mean over the age: same objective, gradient within 6e-15 of its largest element on four bundled models.
* The 0.2.0 engine, which `opal_setup()` still uses, is not touched, so no user's result changes yet.

## Against Stock Synthesis, at its own estimates
| | opal | SS3 |
|---|---:|---:|
| South Atlantic albacore, SSB 2024 (t) | 29,065 | 29,060 |
| Atlantic bigeye, SSB 2023 (t) | 511,454 | 511,350 |

Fitted, the last year's spawning output goes from 53.5 to 29.2 kt (albacore), 397 to 513 kt (bigeye), +7% (Opakapaka) and +49% (the bundled WCPO bigeye). The objective falls in two of the four and rises in two: the reason for the change is what the curve means, not the fit.

## To look at in review
* A model with a weight at age **and** a length-weight relationship keeps the given weight for fish taken without selection; the curve moves it from there (*proposed*).
* An age class with almost no fish on the length bins (a part near or below 1e-12) has selected weight 0, as its selectivity. The first version counted it in weight, with a wrong gradient; found by the Gemini review.
* With a weight at age only, the lengths follow the curve and the weight does not. Setup will say so from #301 on.
* The cap still reads the largest rate at age. Whether it should read the share of a length too is open (ENGINE-SPEC 13.2).

## Tests and cost
552 checks of the rule and its code, most hand-worked and written by someone who had not seen the code; mistakes made on purpose are caught. Whole suite (`NOT_CRAN=true`, not extended): 47,554 checks, 0 failures, 37 skipped. Reviewed by Claude and by Gemini; the fixes after Gemini were checked again.

Gradient time against the mean over the age, default preset, interleaved on a free machine: Opakapaka -1%, bundled WCPO bigeye +1%, `io_yft` +3 to 4%, `wcpo_bet` +1 to 8% in two runs. Single comparisons vary by 10-20%.

## NEWS (under the new engine's entry)
* Selectivity by length: the catch has the lengths and weight of the selected fish of each age (default preset; #417).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
