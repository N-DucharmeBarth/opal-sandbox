# A setting for memory or speed with random effects (closes #411)

## What this changes

Models with random effects need their Hessian on a tape, which can take more memory than a computer has. The new engine (`opal_setup(cfg, engine = "event_walk")`) already saves that memory with TMB's compression. Now this can be switched off, and the engine of 0.2.0 says what helps when memory runs out.

```r
options(opal.save_memory = FALSE)   # default TRUE
```

**On the new engine**

| | compressed (default) | not compressed |
|---|---|---|
| gradient, Opakapaka with 75 random deviations | 0.30 s | 0.14 s |
| memory of a whole fit | 0.8 GB | 4.4 GB |
| IO yellowfin with 256 random deviations | a fit in 66 min with 2.7 GB | two machines with 15 GB went down during the build |

* It is worth it for a small model and a long run. The help of `opal_fit()` ("Memory and time with random effects") says when, and how to estimate the memory.
* A message gives the estimate for a fit of your model when it is above 8 GB.
* The option holds for everything opal builds in the session, also for the processes of chains and for stored objects that are read. It is not stored with an object, whose identity and checkpoints stay the same: a model saved on a large computer and read on a small one saves memory again.
* The help said that the compression saves time. That is true for building a model only, and is corrected.

**On the engine of 0.2.0** nothing changes but a message. The error when the Hessian cannot be taped now names the call of `TMB::config()` that saves most of the memory, or the new engine. It has the class `opal_hessian_taping`, on both engines.

### NEWS entries

Go under `# opal 0.2.9002 (development version)`:

> - `options(opal.save_memory = FALSE)` makes gradients of models with random effects 1.5 to 3 times as fast on the new engine (`opal_setup(engine = "event_walk")`) and takes far more memory. The default saves memory, as before (#411).
> - When a model with random effects needs more memory than there is, the error says which setting saves most of it (#411).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

With the option at `FALSE`, objective and gradient agree to rounding. An optimiser can take another path from there.

## What could go wrong

* The estimate of the memory comes from two models (239 and 282 bytes for each operation and random effect), and the factor of 3 for a fit from one.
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
