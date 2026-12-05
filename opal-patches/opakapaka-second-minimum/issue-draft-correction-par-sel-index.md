Correction to the text above: the selectivity parameter that differs between the two minima is the **second** estimated `par_sel` parameter, not the first.

In `opt$par` order (as `.opal_expand_parameter_names()` names it), the stored quickstart fit's `par_sel` entries are -0.4042, **-2.1782**, -1.1274, -2.2123, -1.8240. The one that moves is `opt$par`'s second `par_sel` element, map level 2, which is element `[1, 2]` of the `par_sel` matrix (vector element 4). It is -2.178 at the higher minimum (1832.412) and -2.759 at the lower one (1831.669). The values quoted above are right; only the index `par_sel[1]` was wrong.

---
_Drafted with [Claude Code](https://claude.ai/code)_
