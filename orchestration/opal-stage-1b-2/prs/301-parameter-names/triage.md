# Rulings on the review of the names (189eafda), 2026-12-31

Nothing blocking: either name holds, phases and jitters the same estimate on seven models.

| Finding | Ruling |
| --- | --- |
| A1 a profile stored before this change ignores `names = "internal"` | Show it from the points, which have what is needed, if that is a few lines; else an error that says to run it again |
| A2 the meaning of theta is the wrong way round | Fix: say what a larger value means |
| A3 all in one phase, one year in another | The error names the short way |
| Nits | Yes |
| Cuts | One text for wrong names; the line without use. The class of `opal_phases()` stays: the project lead asked for readable names in what is shown |
| Two mistakes no test notices | The axis: a test; the line: goes |

## Gemini's review of 93e6e44e (`gemini-review.md`), 2027-01-01 (UTC)

Run again by the orchestrator: 1, 2 (three of the six cases), 4, 5, the table of 7: as reported.

| Finding | Ruling |
| --- | --- |
| 1 `print()` of edited phases puts the wrong names to them | Fix: other names or lengths than when it was made: print the plain list |
| 2 the calls that are printed when two names overlap fail in six cases | Other than proposed: **no generated calls.** The error says in words what to do (name each estimate once, or give the phases in the configuration with `parameter_values(phase = )`), and the help of `opal_phases()` has one example that a test runs. Less code, nothing false |
| 3 two internal values that are one natural value | Fix: by position |
| 4, 5 fixed elements taken for random ones; hints that do not work in `opal_jitter()` | Fix |
| 6 one way for both kinds of names on the new engine | Fix, it is simpler too |
| 7 meanings of selectivity parameters | Fix all four; check each against the formula. This table is what users read |
| 8 to 11 | Fix |
| Question 1: where the rows come from after #309 | OPEN-ITEMS, #309 |
| Question 2: `opal_fit(verbose = 1)` and `opal_phase_records()` show internal names | One sentence in the help now; OPEN-ITEMS for the readable form |
