Checked: this is how every random-effect fit attaches, one-phase included. `opal_attach_fit()` builds a fresh tape and re-solves the inner problem at `opt$par`, and the phased path is the same. On Opakapaka with `rdev_y` random, the attached random effects match the optimiser tape's `last.par.best` to 1.7e-11 in both the one-phase and the phased fit, with an identical objective. Changing attachment would change the one-phase path, so it is left as is; f206f36 adds a regression test that a phased random-effect fit's attached random effects equal the optimiser's within 1e-8 and the objective is identical.

---
_Drafted with [Claude Code](https://claude.ai/code)_
