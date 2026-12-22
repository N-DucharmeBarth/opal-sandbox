# Triage of the Gemini review (PR B, #357 #349), 2026-12-22

Review: `gemini-review.md`, at a4654576. Fixes go on `tmp-357-gemini-fixes`; the PR branch moves after the fix check.

| Finding | Ruling | Action |
| --- | --- | --- |
| B1 `opal_from_legacy()` takes lists whose length grid it cannot represent | accept | the import checks the filled grid, on a copy: all three vectors must be the uniform grid, else `legacy_not_imported`; missing or invalid scalars are classed errors too. `cfg$legacy` keeps the data as given. This also refuses a list with a right `len_mid` and other edges, which dev imports today and then silently changes: allowed, since the import is not in any release |
| S1 a configuration without a length grid stops `opal_setup()` with a raw error | accept | a setup problem in the user's terms (what is missing and which call gives it); `.opal_fill_length_grid()` as the backstop in the adapter |
| S2 `n_len` compared before it is checked | accept | check it first; an unusable `n_len` leaves the list as it is, with no error (such a list builds in 0.2.3) |
| S3 help for results stored before 0.2.4; untested clearing of a fit | accept | one sentence each in `?opal_osa` and `?opal_update`; a test |
| N1 a `skip_if()` that always fires | accept | plain `if` |
| N2 `?opaka_data`, `?opaka_parameters` | accept | note and cross-reference to `opaka_quickstart_inputs()`; check each statement |
| N3 lost braces in `?wcpo_bet_data` | accept | `\item \code{name}:` |
| N4 error of `opal_build()` on a stored object untested | accept | a test |
| Question 1, age-only models without a length grid in stage 1b | passed on | sent to the parent for the 1b orchestrator |
| Question 2, why the grid is written into `x$data` | answer | yes, on purpose: `opal_estimates()`, the composition tables and the plots read `x$data`, so an object must hold the grid its engine used. Filling it only at run time would leave each reader to work it out again. The cost is the cleared fit, which NEWS and now the help state |
| Question 3, versions for stored diagnostics | no issue proposed | one column changed its meaning, and nothing in opal reads the stored flag. Worth doing with the next change of a stored table |

For the 0.2.4 release: B1, S1 and N1 concern dev-only code; S2, S3 and N2 to N4 go to `main` with #357.
