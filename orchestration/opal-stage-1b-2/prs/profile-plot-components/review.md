# Profile plots by component and by fleet: review

Head 2da0cf2e against 0464cfb6, R 4.6.2, report only. Everything below was run.

**Result: no blocking finding, 2 should fix, 6 nits.** The numbers are right and the plots say what an assessment scientist wants to know.

## Should fix

**A1. `type = "fleets"` stops with R's "subscript out of bounds" when no line changes.**
It happens for a profile with one value, and for one of which only one value could be fitted: `opal_profile(g, "B0", v)`, then `plot_opal_profile(x, type = "fleets")`. `.opal_profile_changes()` then drops every line and every sum. `"components"` gives a plot with one point in this case.
Fix: say that a profile by fleet needs two fitted values, or keep the sums.

**A2. Three properties of the plots have no test** (see Tests): the vertical line for a parameter other than B0, `min_fraction` as a share of the panel and not of the whole plot, and the thick line. The first two would mislead a reader without a sign.

## Nits

* **N1. The caption names components that the model does not have.** Every model without weight compositions has "Left out, with less than 1% of the largest change: ... Weight compositions", as in the Opakapaka picture. Leave out of the text what is 0 at every value. It would say then what was really small. In the same way the priors of fixed parameters (`growth_L1` and others) fill the caption of the plot by fleet: they cannot change.
* **N2.** With `min_fraction = 0` the caption says "with less than 0% of the largest change". "Without a change" is meant.
* **N3.** A fleet or an index whose label is "Sum" runs into the line of the sum: the panel then jumps between two curves (`review-sum-label.png`, 0 and 240). Rare, but silent. Give the sum a name that no label can have, or treat it as a label of several.
* **N4. Many fleets.** With 22 lines in `io_yft` some are hard to tell apart in one panel: `fleet_01` and `fleet_07` are both dashed and orange, `fleet_05` and `fleet_14` both dotted and green. The colours are shared by all panels, so a panel with 14 lines gets only a part of them. `component =` helps, as the draft says; colours by panel would need a legend for each. I would leave it, with the labels of the two or three largest lines at their ends as an idea for later.
* **N5.** A profile with one value gives two messages of ggplot2 on `geom_line()` ("Each group consists of only one observation"). A plot with a gap in the default type gives the warning "Removed 1 row", because `geom_point()` there has no `na.rm`.
* **N6.** A large `min_fraction` can drop a whole panel, when each fleet has a part of a larger sum (0.6 in a model of two equal fleets). The caption names the fleets but not that the panel is gone.

## 1. The terms, against my own sums

Each index, fleet and prior was checked by leaving it out: the weight of that one set to 0 in the inputs of the point, and the component evaluated again. The difference has to be the row of `fleets`.

| Model | Largest difference |
|---|---|
| Small: two fleets, length and weight compositions, two indices on one fleet, weights of 0.25 and 2, priors on B0 and steepness; legacy preset | 6e-14 |
| The same, default preset with its priors | 7e-15 |
| The same, random deviations | 1e-14 |
| Opakapaka, a weight of 0.5 on one fleet, three values | 3e-13 |

* The sums by component agree to 3e-13, and the components to the objective. With random effects they do not (0.64 in the small model), and the line "Integration of random effects" has the difference.
* The prior of B0 by `dnorm()` is the row of the table.
* **A shared q** (two indices, one estimate, default preset): each index by leaving it out, and the sum of the priors: 4e-15 at most.

## 2. Cases

| Case | Result |
|---|---|
| profile stored at 8f3582cd, without the table | the parts come from its points and equal those of a new profile (1e-6), by both forms of names |
| a value that was not fitted | a gap in each line, in all three types |
| no value fitted | "No value could be fitted." in all three |
| points that fail the check | crosses, with a legend only when there are some |
| the estimate outside the values | the axis reaches it |
| values out of order | sorted on the axis |
| `names = "internal"` | axis, values, vertical line and `fleets` on the engine's scale |
| wrong `type`, `component`, `min_fraction`, `line` | each its own text, with what the model has |
| two fleets with one label | "Longline (b)", "Longline (c)" |

**0.2.0's engine:** a stored profile is `identical()` to that of 0464cfb6, without `fleets`. Its plot by component works, also for a model made from a data list; by fleet it is an error that names `"components"`.

## 3. The plots as a reader sees them

I looked at four of my own (a gap, random effects, the default preset by fleet, a label "Sum") and five of the worker's. The thick total, the estimate and the gaps are clear at once. In the Opakapaka plot it is plain that the recruitment deviations hold B0, and that the length compositions prefer a lower value. That each line starts from its own lowest value is the convention of r4ss and is in the help. "Each panel has its own axis" in the caption is needed and good.

## 4. Choices, help and credit

* **`min_fraction` as a share of the panel:** agree, for the reason given.
* **Lines on by default, broken at a gap:** agree.
* **Default plot from the fit, the new ones from the lowest value:** agree; the help says it.
* **Credit:** checked against the help of r4ss as installed. The name from the CAPAM workshop, Kevin Piner's remark that the idea is not their own, and the reference of Taylor et al. (2021) are as written; "often called" is right. r4ss takes its fraction of the change of the total, as the notes say. Title, authors and journal of Wang et al. (2014) are as I know them; I did not look them up again.
* The example of `opal_derived()` runs when copied, and its `xtabs()` tables are easy to read. Draft and NEWS are true.

## 5. Tests

14 mistakes made on purpose, 11 noticed by `test-profile-plots.R` (153 expectations, all pass without one). Not noticed: the vertical line at the estimate of the first parameter, whatever is profiled; the fraction taken of the largest change of all panels; the sum as thin as the others.

## Not checked

`io_yft`, `opal_baseline` and `wcpo_bet` by sums of my own; the article with its new figure; printing in black and white; the whole suite and `R CMD check`.
