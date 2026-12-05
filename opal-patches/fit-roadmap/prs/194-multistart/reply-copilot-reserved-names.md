Agreed, thanks. Both are fixed in the next commit:

* `summarise()` results whose names clash with a column of either output table (for example `objective`, `delta`, `n_starts`) now raise an error naming the clashing names, before any summary value is added, so grouping and selection always use the optimiser's own values. The reserved names are listed in `@param summarise`.
* When no fit converges, `minima` is a zero-row table with the same columns as in the non-empty case, including the `summarise()` columns.

Both have tests.

---
_Drafted with [Claude Code](https://claude.ai/code)_
