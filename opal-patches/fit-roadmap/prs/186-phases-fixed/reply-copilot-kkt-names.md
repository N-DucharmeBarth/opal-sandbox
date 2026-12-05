Agreed. Fixed in the same commit: the per-phase KKT record now names masked elements by their position in the full parameter vector (for example `rdev_y[2]` when only the second element is free), using the full layout's expanded names subset to the phase's free elements. The record for the final point is unchanged. A test covers a vector parameter whose later element alone is free and at a bound.

---
_Drafted with [Claude Code](https://claude.ai/code)_
