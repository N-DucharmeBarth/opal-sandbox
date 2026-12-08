Agreed, reproduced with `opal_profile()` on a model's only free parameter (`max_abs_par_diff` was `-Inf`, with a warning). Fixed in 054bb64: with no estimated fixed effects the difference is 0, `largest_diff` is `NA` and `n_par` is 0, without warnings; tested.

---
_Drafted with [Claude Code](https://claude.ai/code)_
