# Memory with random effects: an option, and a message that helps (closes #411)

## What this changes

Models with random effects need their Hessian on a tape, which can take more memory than a computer has. The new engine (`opal_setup(cfg, engine = "event_walk")`) already saves that memory with TMB's compression. Now this can be switched off, and the engine of 0.2.0 says what helps when memory runs out.

```r
options(opal.save_memory = FALSE)   # default TRUE
```

**On the new engine** the default stays right for fits. Opakapaka with 75 random deviations:

| | saving memory (default) | not saving |
|---|---|---|
| a gradient | 0.30 s | 0.14 s |
| a whole `opal_fit()` | 87 s, 0.8 GB | 93 s, 4.4 GB |
| two starts with `opal_multistart()` (another machine) | 197 s, 0.9 GB | 189 s, 6.3 GB |
| a chain of 150 iterations with `laplace = TRUE` (a third one) | 72 min, 0.7 GB | 58 min, 2.7 GB |

A fit builds the model several times, and each build takes longer without the saving, which uses up what the faster gradients gain on most machines tried. Long chains gain; a fit gained on one of the machines only (below).

* The help of `opal_fit()` ("Memory with random effects") says so.
* A message gives the estimate for a fit of your model when it is above 4 GB, and names what takes more. It comes once in a session, and again for a model that needs over 10% more.
* The option holds for everything opal builds in the session, also in the processes of chains. In `opal_mcmc()` only the density that `laplace = TRUE` samples follows it: joint sampling has no use for it. It is not stored with an object, whose identity and checkpoints stay the same.
* The help said that the compression saves time. That is true for building a model, and is corrected.

**On the engine of 0.2.0** nothing changes but a message. The error when the Hessian cannot be taped now names the call of `TMB::config()` that saves most of the memory, or the new engine. It has the class `opal_hessian_taping`, on both engines. Rebuilding a stored fit gives it too, where it said before that the objective differs.

`opal_mcmc()` now refuses wrong settings and missing packages before it builds the model for sampling, so before the large memory is needed.

### NEWS entries

Go under `# opal 0.2.9002 (development version)`:

> - Models with random effects save memory on the new engine (`opal_setup(engine = "event_walk")`). `options(opal.save_memory = FALSE)` switches that off: a fit takes about as long and several times the memory, a long chain with `laplace = TRUE` can take less time (#411).
> - When a model with random effects needs more memory than there is, the error says which setting saves most of it (#411).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

With the option at `FALSE`, objective and gradient agree to rounding. An optimiser can take another path from there.

## What could go wrong

* The estimate of the memory comes from two models (239 and 282 bytes for each operation and random effect), and the factor of 3 for a fit from one.
* The times are single runs, and the two machines of the hosted fits differ: on the slower one a fit took 269 s with the saving and 175 s without.
* When the system ends R for lack of memory, no message can appear.
* The option is forgotten with the session. That is on purpose: the default is slower but does not run out of memory.

No vignette changes.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HVjjpKXaLJk2AGgfN
