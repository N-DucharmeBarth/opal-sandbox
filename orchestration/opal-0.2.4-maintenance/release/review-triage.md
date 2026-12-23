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
