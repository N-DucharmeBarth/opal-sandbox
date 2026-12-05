Good catch, thanks. This is a known limitation of restoring `.Random.seed` in R: Box-Muller's cached second normal lives outside `.Random.seed`, and `set.seed()` clears it (`withr::with_seed()` has the same gap). It only affects callers who have switched to `RNGkind(normal.kind = "Box-Muller")`; with R's default (`"Inversion"`) the caller's subsequent draws are unchanged.

Rather than change how the seed is handled, the next commit:

* warns when `opal_jitter(seed = )` is called with `normal.kind = "Box-Muller"`, suggesting `"Inversion"` or `seed = NULL`;
* documents the limitation in `opal_jitter()`'s details;
* tests that, under the default RNG kind, the caller's subsequent `runif()`/`rnorm()` draws are identical with and without the call, and that the warning appears only under Box-Muller with a seed.

---
_Drafted with [Claude Code](https://claude.ai/code)_
