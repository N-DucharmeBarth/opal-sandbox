# Triage of the Opus review of the port (ac98f987), 2026-12-23

Verdict of the review: nothing blocking; the numbers of 0.2.3 are kept.

| Finding | Ruling |
| --- | --- |
| S1 checksum differs on Windows (CRLF) | accept both values for the earlier and for this version; the way the file is written does not change; the test covers both |
| S2 `len_mid` from the workspace is used without a warning | warn there too |
| S3 NEWS: scripts that turn warnings into errors | accept, with the condition classes |
| N1 the workspace warning comes 4 to 12 times | once per call |
| N2 that warning is untrue in two cases that fail anyway | do not give it there |
| N3 `opal_fit_object_not_rebuilt` not in NEWS | accept |
| N4 "gradient identical" | "the same up to rounding" |
| N5 dev's `opal_model()` has the same checksum | corrected in `plan.md`; the list goes to dev as it is |
| N6 `opal_grid()` paragraph is easy to miss | move it to a heading of its own |
| ac98f987 | stays |

## Delta check (b09765e2), 2026-12-23

| Finding | Ruling |
| --- | --- |
| T1 multinomial as a way out leaves tau estimated | add to the text that log_lf_tau / log_wf_tau is then fixed in the map (NA). dev's text (PR 382) has the same gap for direct calls: goes into `main-into-dev-0.2.4`, and check there what `opal_setup()` does with an estimated theta after the switch to the multinomial |
| T2 no workspace warning with the user's own optimiser | warn in `opal_attach_fit()` when the object was not built by `opal_build()`; test it |
| T3 switch set by hand after `prep_lf_data()` | one sentence in the help and in NEWS |
| T4 "combine length bins" | "can help" |
| T5 class not in NEWS | add |

## Third check (f06ac44b), 2026-12-23: clean

No result differs from 0.2.3. U1 (NEWS: a converged fit is needed) and U2 (NEWS wording) accepted; U3 (`-Inf` catch with an own optimiser and `check = FALSE`: no warning, as in 0.2.3) stays, and NEWS says where the warning comes.
