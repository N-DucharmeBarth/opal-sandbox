# Before merging #427: walk-through

**What:** `opal_setup()` stops, with the call that repairs it, for five mistakes that it let through: a fleet with Dirichlet compositions and no dispersion row (theta was then held at 1 without a word), a version or a missing fleet name where it makes no sense, two timing rows for the same thing, a length-weight value of 0 or below, a name that is not readable text. One new message: observed bins narrower than the model's.

**Why:** each ran, or failed much later with an unclear error. The first changed results silently.

**What it does not do:** no change for a sound model: 7,008 configurations identical to `dev` on both engines. One exception: `weights(<whole component>, distribution = "multinomial")` on an import also drops dispersion rows of fleets without data, so the objective shifts by a constant; estimates do not move.

**How checked:** five looks by a reviewer, Gemini, 52,077 checks, 0 failures; on Windows (GitHub runner, R 4.6.2) the four files of setup tests, 2,816 checks, 0 failures.

**What could go wrong:** a script that ran with one of these mistakes now stops. Accented names in a file read with the wrong encoding are refused, with the way to read it.

**Speed:** fitting is not slower. `opal_setup()` takes about 9% longer on Opakapaka (0.17 s, so about 0.015 s), within the accepted range.

**Docs:** CONFIG-SPEC and NEWS; no vignette changes.
