# #301, curves by partition: triage of the two reviews (head 5d734b1c)

Nothing blocking in either. U = `review.md`, D = `review-design-and-break.md`. Base of the fixes: 5d734b1c, no rewriting.

**To fix**

| # | From | Ruling |
|---|---|---|
| F1 | U-N2, D1 | A sample none of whose partitions is fished by its fleet (no row of `selectivity` for any of them): internal error in the engine's check, naming fleet and set. By the table, not by the value of a prediction. A sample of which some partitions are fished runs. |
| F2 | D2 | A row whose `partition_set` is NA, unknown, empty, or holds a partition outside `1:n`: internal error, for `biology` and `selectivity`, also with one partition. |
| F3 | U-N3, D3 | A number of `biology`, `selectivity` or `partition_set` that an event, removal, index record, accumulator, composition record or initial removal uses and that has no row, or a missing table: internal error naming the table and the number. NA stays allowed only where it has a meaning today. |
| F4 | D ruling on R59 | The **builder** makes sure that every number of `selectivity` covers every partition (internal error) until 11b. The engine goes on taking gaps (tests by hand). R59 says: from 11b on a gap is right only outside the fleet's area. |
| F5 | U-S1, D8 | One place names the partition columns of public tables, R44 agrees: `partition` (the name, the key), `sex`, `area`, `morph` (NA where the model is not split); a sum over partitions has "all" in `partition`. `natal_origin` stays in `partitions` only, said so. *(proposed)* |
| F6 | U-N4 | R60: "same fleet, type, step and fraction". Different months within one step that the engine compares with the same numbers count as one time; it stops. Stage 11a decides on them (13.2). |
| F7 | U-N1 | Outputs other than the default into `not_run`, until #303. |
| F8 | D4 | Tests: versions that change over the steps for partitions other than 1 only (D's model K4 is an example), and the third mistake that `test-engine-partitions.R` missed. |
| F9 | U-N5, N6 | `notes.md` corrected; comments "from #301 on" in `R/engine-walk.R` brought up to date. |
| F10 | D5, D6 | One line each in ENGINE-SPEC 13.2: `biology$fraction` belongs in the keys of the curve store when stage 5 fills it; a joint sample needs several sets for one record (11a). |

**Not now:** D7 (cap per event: already open for 11b), D9 (wording of a message that setup never reaches now: 11a), D10 (follows from the rule; F4 keeps the builder from making it).

**Rulings of mine, *(proposed)* for the project lead at the review of the pull request:** R59, R60, one set of weight bins per sample, partition columns: accepted as above. Time: tape of `io_yft` 1 to 4% slower, gradient equal, same operations: accepted; time the final head once more on a quiet machine.

## Check of the fixes (12973921)

Both reviewers: F1 to F10 done, nothing blocks. Whole suite by the reviewer: 48,970 checks, 0 failures.

* **V1: fix before Gemini.** The engine refuses a model that setup makes: `retention` of form `"none"`, which does nothing. A quantity whose versions are all `"none"` is not listed in `not_run`. Look at the other entries of the list for the same mistake (a default or a "none" written out).
* **V2: fix now, one line of text.** R61: a sum over some partitions has the name of their group in `partition` (e.g. "female"), so the key stays unique *(proposed)*.
* Small, from the second review: the F1 message names the partitions when the set has no name; composition records without the column `partition_set`, and a set given as text, stop with an internal error.
