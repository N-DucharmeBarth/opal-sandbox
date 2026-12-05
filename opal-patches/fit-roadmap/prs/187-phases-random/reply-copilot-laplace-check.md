This is a shared design choice rather than a phases bug: `opal_build()` checks that the initial objective and gradient are finite for every fit, phased or not, before any optimisation. Deferring that check for phased random-effect fits would need `opal_build()` to resolve bounds without the runtime check, which is a separate change to `opal_build()`; not done in this PR.

---
_Drafted with [Claude Code](https://claude.ai/code)_
