# #301, curves by partition: notes of the worker

Base `upstream/dev` 96d9bf53, branch `301-curves-by-partition`.

## How events name the curves of each partition (chosen before building)

An event or record goes on naming **one number** of biology and one of selectivity. The number
stands for all partitions at once; the table behind it says who has what, with one row per set
of partitions that share it:

`biology` (exists; the column `biology` is no longer the row number but the number of a biology)

| biology | partition_set | growth | natural_mortality | ... |
|---|---|---|---|---|
| 1 | female | 3 | 9 | |
| 1 | male | 4 | 10 | |

`selectivity` (new, the same shape)

| selectivity | partition_set | at_length | at_age |
|---|---|---|---|
| 1 | all | 12 | NA |
| 2 | female | 13 | NA |
| 2 | male | 14 | NA |

* One partition, or partitions that share everything: one row per number, as today.
* The default (one curve per fishery) is one row with the set "all". A curve that differs shows
  as a second row, for any grouping that `by_partitions()` takes.
* `at_length` and `at_age` are versions; one of them is NA today. Both filled is the place for
  selectivity = curve at length x curve at age (stage 5); until then the engine stops there.
* Partitions that share a row share its curve and, with the same growth, one key.

Rejected:

* **Sets as in prototype 01** (`biology_sets`, `selectivity_sets`, one column per partition):
  two more tables, a number that leads to a number that leads to a row, and tables as wide as
  the model has partitions (12 for sexes x areas x morphs).
* **One column per partition in events, removals and records**: repeats the same fact in each
  event, in five tables.
* **A version where partitions share, a set where they do not**: one column with two meanings.
* **The engine looks versions up itself** by fleet, step and partition in `version_index`:
  nothing to name, but the engine would then decide what setup decides (R4, R10, R12).
