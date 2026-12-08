Agreed, thanks. Fixed in the next commit: `summarise()` results whose names clash with a column of either output table (for example `objective`, `delta`, `n_starts`) now raise an error naming the clashing names, before any summary value is added, so grouping and selection always use the optimiser's own values. The reserved names are listed in `@param summarise`, with a test.

---
_Drafted with [Claude Code](https://claude.ai/code)_
