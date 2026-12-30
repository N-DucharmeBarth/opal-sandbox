Things that take several lines of table editing today and should take one. Each came up when a real model was built through the new interface (IO yellowfin, NPO swordfish, South Pacific albacore, EPO bigeye). None changes a result.

* **Age-specific K** through `biology()` (about seven lines of table editing today, one line in SS3).
* **Bias ramp in calendar years**: `get_bias_adj_vector()` takes model steps, which is easy to get wrong by a few steps.
* **Verb arguments**: `share` in `parameter_values()`; `initial_f` for some fisheries only; units in `biology()`; `growth_age_offset`.
* **Several versions at once**: one value per version and slot in a single `parameter_values()` call.
* **Show part of a table**, for example `summary(cfg, "selectivity_length")`.
* **Rename a fleet** in all tables.
* **Advice on local minima**: the default starting values, derived from the data, ended 1.6 units above the best fit on NPO swordfish. The help and the article should advise `opal_multistart()` or `opal_jitter()`.

For after stage 1b. The advice on local minima is text only and can go in any earlier documentation change.

Acceptance: each has an example in the help, and the IO yellowfin article uses those that apply.
