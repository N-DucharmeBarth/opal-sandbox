Agreed, thanks, this is a real bug, and the bundled Opakapaka model hits it: its `par_sel` map has levels in the order 1, 3, 2, 4, 5, so freeing levels 3 and 2 first gave a layout error with unequal starts and silently swapped two elements with equal starts. Fixed in 2647a77:

* the phase map keeps the original map's level order when held levels are removed (`factor(level, levels = intersect(levels(map), level))`);
* every phase now checks that each free element sits at the same position on the phase tape as `.opal_phase_active()` expects, and errors otherwise.

Tests use Opakapaka's own reordered `par_sel` map and a shared-level map, with equal and unequal starts: phase 1's passes, `par`, `active` and bounds equal a manual fit of the phase-1 model. These tests fail on the previous commit.

---
_Drafted with [Claude Code](https://claude.ai/code)_
