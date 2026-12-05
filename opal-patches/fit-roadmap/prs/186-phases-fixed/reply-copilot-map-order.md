Agreed, thanks, this is a real bug. Fixed in the next commit: the phase map now keeps the original map's level order when held levels are removed, so its free elements line up with `.opal_phase_active()` element by element. The new tests use a reordered map (`factor(c(2, 1, 3))`) and a shared level with partial freeing, with both unequal and equal starting values, and check that each phase's `par`, `active` and bounds land on the right elements and that the fit equals the explicit equivalent.

---
_Drafted with [Claude Code](https://claude.ai/code)_
