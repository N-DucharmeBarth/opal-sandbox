Selectivity parameters by name and in natural units

Part of milestone "Configuration contract and stage 1a". This should land before #320 (case-study replication), which writes selectivity starts, fixes and bounds for four case studies.

## Problem

Selectivity is the only parameter family whose configuration values are not in fishery units. CONFIG-SPEC §5.12 stores the form's six engine slots as the real-line parameters of `sel_logistic()`, `sel_double_normal()` and `sel_double_richards()`. Length selectivity is also scaled by the mean and SD of `len_mid`, so a slot's value depends on the length grid as well (§ on the length grid). Users address slots by number (`index = 1..6`).

So a user cannot write "peak at 120 cm", "fix the descending width at 15 cm" or "50% selected at 60 cm". They have to invert the engine's transform by hand. The #248 usability review found this the largest remaining gap for assessment scientists (its C3a and C3b), and every case study fixes or bounds selectivity slots.

The default selectivity priors (normal, SD 2, on the real-line slot, centred on data-derived starts) have the same problem: their spread means nothing in fishery terms, and the IO yellowfin fit is sensitive to their centre.

## Proposed

Do this in two steps, in one issue or as two PRs.

### (a) Specification (CONFIG-SPEC addendum, approved before any code)

For each selectivity form (logistic, double normal, double Richards, and the spline and fixed forms where they apply), the addendum gives:

1. **Slot names** in fishery terms, accepted wherever `index` is. Examples: `peak`, `plateau_width`, `ascending_width`, `descending_width`, `start`, `end` for the double normal; `l50`, `l95_minus_l50` or similar for the logistic. The names come from the form registry.
2. **The natural unit of each slot** where one makes sense:
   * lengths in the length unit (cm), and ages in years for age selectivity;
   * widths either as lengths, or as the length at which selectivity falls to 0.5, whichever reads better;
   * end values as probabilities.
   A slot without a natural meaning stays on its transformed scale, and the spec says so.
3. **The transform** from each natural-unit value to the engine's real-line slot, including the `len_mid` scaling. Like every other parameter, this conversion happens at setup (the row's `transform`).
4. **Bounds** are given in natural units and converted the same way.
5. **Priors, the user's requirement:** the model evaluates every prior on the estimation scale, in the same units as the estimated parameter, so no Jacobian adjustment is needed. This is already the rule for every other family (CONFIG-SPEC: priors are on the estimation scale of the row's `transform`, with no Jacobian). The spec states:
   * how a prior is written by the user and mapped onto the estimation scale: the centre in natural units, converted exactly; the spread on the estimation scale, as with lognormal SDs today, or another rule the spec justifies;
   * the default prior per slot (type, spread and centre). This also settles the review's question on the SD-2 defaults.
6. **`init_from()`** converts 0.2.0's real-line `par_sel` values to natural units, and round-trips exactly.
7. **The contract version bump**, and how stored v6 configurations and fits are handled (refit or convert message, as for v5).
8. **A check against DESIGN §2, §6 and §7**: forms added later (stage 5) declare their own slot names, units and transforms in the registry.

### (b) Implementation

* The form registry gets slot names, natural units and transforms.
* `opal_config()` defaults, `form()`, `parameter_values()`, `priors()` and `init_from()` read and write natural units and names.
* `opal_setup()` converts to engine slots. The engine is unchanged.
* Printing and the setup messages use slot names.

## Acceptance

* The spec addendum is approved by the maintainer before implementation starts.
* `parameter_values(cfg, "selectivity", version = "fishing_ll_1", slot = "peak", init = 120)` gives the same engine slot value as today's equivalent real-line `index = 1` call. This holds for every slot of every form, by round-trip tests (natural to engine to natural), including a non-default length grid.
* A model configured in natural units has an objective, at the same parameters, identical to the real-line configuration, priors included, with no Jacobian term.
* `init_from()` on a 0.2.0 fit reproduces its objective exactly (the io_yft and opakapaka bundled fits).
* The IO yellowfin article (`io-yft-new-interface.qmd`, #248) writes its selectivity in natural units with slot names.
* The contract version is bumped, older stored objects get a clear message, and there are NEWS entries.
