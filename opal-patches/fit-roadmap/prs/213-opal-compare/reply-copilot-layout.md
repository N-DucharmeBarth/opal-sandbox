Agreed, reproduced: two maps estimating `par_sel` on different elements (and with the levels swapped) gave identical `opt$par` names, and the old code subtracted unrelated estimates. Fixed in 054bb64: `parameters = TRUE` now also compares each fit's element-to-`opt$par` correspondence and errors with "`b` and the reference `a` have different parameter layouts". A test covers both cases.

---
_Drafted with [Claude Code](https://claude.ai/code)_
