# Before merging #303: walk-through

**What:** on the new engine the table `outputs` of a configuration decides which quantities get a standard error: spawning biomass and depletion (default), recruitment, numbers over a range of ages, and what an index sees, in total or by partition. `opal_update(fit, outputs = )` adds quantities to a fit without fitting again; `opal_derived(fit, "outputs")` gives the table.

**Why:** plots with intervals, projections and the fit report need them.

**What it does not do:** nothing changes with today's engine. Fishing mortality comes in a later stage. No standard error is given where it would not be valid (a parameter at a bound, a fit that has not converged), and a message says why.

**How checked:** against a delta method of its own, today's engine, a likelihood profile and a simulation; an independent reviewer (three rounds), Gemini. Fits without extra quantities are identical to before to the last digit.

**What could go wrong:** saved fits grow by up to 0.7 MB (the stored Hessian). With extra quantities a fit takes some seconds longer. Intervals are symmetric, so for values near 0 they can go below 0.

**Docs:** help, both specifications, NEWS. No vignette changes.
