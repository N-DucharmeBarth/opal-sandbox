## What this changes

Issue: #185 (part of #184)

Phased estimation 1/4: `opal_obj()` and `opal_update()` gain `phases`
(default `NULL`), stored on the object like `map`, validated, printed by
`summary()` and saved with the object. **`opal_fit()` does not use it yet**
(#186 adds fixed-effect phasing, #187 random effects in the last phase).

* Two forms, both converted by one internal function
  (`.opal_phase_sets()`, new file `R/opal-phases.R`) to explicit phase sets
  over every parameter:
  * **cumulative** (ADMB-style): a named list shaped like `map`, a positive
    whole phase number `k` per estimated element (held in phases
    `1, ..., k - 1`, free from `k` on), `NA` where the map fixes the
    element; parameters left out are in phase 1;
  * **explicit**: an unnamed list with one map-shaped named list of logicals
    per phase (`TRUE` free, `FALSE` held, `NA` fixed by the map); parameters
    left out of a phase are free in it (as parameters left out of `map` are
    estimated). Lets a parameter be held again in a middle phase.
* Validation (in `validate_opal_obj()`, and in `opal_build()` before the
  objective is built): form and types always; once the parameters and map
  are resolved, unknown names, shape (length and `dim`), `NA` exactly where
  the map fixes an element, elements sharing a map level in the same
  phases, phases contiguous from 1 with every phase freeing something, the
  last phase estimating every element the map estimates, and random-effect
  parameters free only in the last phase (and then in all their estimated
  elements).
* Not part of `.opal_obj_identity()`'s target hash, like `control`:
  `opal_update(phases = )` keeps the build, fit, posterior and checks.
  A map change that contradicts the stored phases is refused; pass both.
* `summary()` gains `phases` (`NULL` without phases) and `print()` shows the
  number of phases and the parameters freed (`+`) and held again (`-`) at
  the start of each. Output is unchanged without phases.
* `phases` is the last argument of both functions, so positional calls are
  unaffected. It is not added to the required elements of an `opal_obj`:
  objects saved before it existed read and validate as before.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

`opal_fit()` is untouched; the smoke timing A/B is expected to show no
change.

## Checklist

- [x] `devtools::check()` passes locally (see below; no new NOTEs)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (none: new trailing argument, optional element)
- [x] Roxygen documentation regenerated if signatures changed

### Verified locally (R 4.6.2, RTMB 2.0)

* New tests (`tests/testthat/test-opal-phases.R`): conversion of both
  forms, each validation rule, resolution after the parameters are
  supplied, `opal_update(phases = )` keeping the fit and identity,
  `opal_save()` / `opal_read()` round-trip, objects without `phases`,
  `summary()` output.
* Full `devtools::test()`: 0 failures, 0 errors.
* `R CMD check --no-manual --ignore-vignettes`: no new NOTEs (the two
  existing ones: `.renvignore`, `head`/`tail` imports).
* Opakapaka quickstart `opal_fit()` on `dev` and on this branch: identical
  `opt`, same `fn`/`gr` evaluation counts.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Fg3Z2qPj3xqMaxDfn
