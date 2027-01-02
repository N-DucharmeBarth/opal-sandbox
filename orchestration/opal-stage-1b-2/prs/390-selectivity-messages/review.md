# #390: selectivity off the grid, slots of a form, the start of a double normal, review

`tmp-390-selectivity-messages` 3301e9dc on `dev` ad188e19, 2027-01-02. Report only; run on the installed head.

**Verdict: does what it says. Nothing blocking, one thing to put right in code or in the draft.**

## Should fix

**1. "No other start changes" is not true for selectivity at age.** The start of a double normal at age comes from the mode of the lengths, turned into an age, and can lie anywhere between two ages. With the mode in the second length bin (25 cm) the peak started at 1.225 years and ran; now it starts at 1.5. `g$peak <- max(g$peak, x[1] + step / 2)` moves every start in the first half step, not only the one on the edge.
Fix: move only a peak on the edge, for example `if (g$peak - g$x[1L] < 1e-3 * g$step)`. Or say so in the draft.

## Small

2. Fleets that share an estimate (one `share` label): only the first is named ("a:l50 150 cm"), not that b has the same. As in `at_bounds`; the other names would help, since a reader looks for the fleet.
3. For selectivity at age the text says "bin midpoints 1 to 6 yr". Ages have no bins: "ages 1 to 6".
4. `slot = "unused_3"` is no longer listed but still accepted: the value is written and does nothing. Before, the list at least showed that the name exists. An error would be kinder.

## Checked and right

* **`summary()`**: both engines, l50 and peak, above and below the grid, exactly on the first and last midpoint (not named), fixed (not named), before a fit (empty), a mirrored fleet, eight fleets (five named "and 3 more"), a point of a profile.
* **Wrong slot**: in `parameter_values()` and `priors()`, one form and mixed forms, several versions and a name with a space. The advice `version = ...` was followed and works, also where the slot belongs to selectivity at age and the same version name exists at length. A misspelt slot gets the list and no advice.
* **Start**: mode in the first bin, all fish in the first bin, a finer model grid (2 cm), a model grid that begins below the data: all run, on both engines by the branch's test.

Mistakes on purpose: 4 (only the upper side of the grid; advice with all versions; a start one bin above; not printed), all noticed.

**Not checked.** The suite and the package check (the worker reports both as passed).
