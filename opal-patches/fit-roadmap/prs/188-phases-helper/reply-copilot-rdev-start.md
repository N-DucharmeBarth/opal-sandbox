Agreed, thanks. `opaka_quickstart_inputs()` carries the SS3 reference model's recruitment deviations (74 of 75 non-zero), not zeros, so the text did not match the code. Fixed in 9ec7552: the example zeroes `rdev_y` on a local copy of the parameters before building, and a sentence says the quickstart's starting deviations come from the SS3 reference model and are set to zero here, the usual start for random effects. Phase 1's objective is now the zero-deviation one (2168.929, was 2011.277); the final Laplace objective (1863.910) and `sigma_r` (0.3038) are unchanged, since the last phase re-solves the random effects.

---
_Drafted with [Claude Code](https://claude.ai/code)_
