# #301, curves by partition: triage of Gemini's review (head 3f263d40)

I ran 2, 3, 4, 5.1 and 6 at 3f263d40: all as reported. 1: seen in the code (`.opal_engine_samples_not_run()` compares fractions, `.opal_engine_accumulators()` drops them for a catch-weighted form). 5.2, 7 to 10: as reported; reproduce before fixing. No wrong number for a model that `opal_setup()` takes today was reported; 1 to 3 give a wrong number in silence once the sexes stage opens setup, which is what R59 is for.

| # | Gemini | Ruling |
|---|---|---|
| 1 | blocking | **Fix.** My ruling F6 was built for snapshots only. "One time" is what the engine compares with the same numbers: decide on the accumulator (after the form is known), not on the fraction. Tests with `form = "catch_weighted"`, with the legacy preset, and with `auto` and two pulses; and two snapshots at different fractions, which are two samples and run. Text of ENGINE-SPEC R60 and of the parenthesis it names. |
| 2 | blocking | **Fix.** Any parameter row in use whose group does not have every partition is on the list, versioned or not. Rows of versions that nothing uses are not. The check of the tables stays for hand-made inputs. |
| 3 | blocking | **Fix**: compare the versions in force at each step at which any partition changes. Also for the stock-recruit curve. |
| 4 | blocking | **Fix**: R59 is right, no component means 1 at every age, for some partitions or all, beside a curve at length or at age of another partition. **First find out whether `opal_setup(engine = "event_walk")` makes such a model today with one partition** (`form(cfg, "selectivity_length", fleet, form = "none")`), and what 0.2.0 does with it; if so it is a fault in `dev` too, and the numbers have to agree with 0.2.0 where that runs. Say in the report. |
| 5 | should-fix | **Fix** both: the builder returns with its list filled, the engine stops with the clear error. |
| 6 | should-fix | **Fix** as proposed (NA is the only area; no dependence on the order of rows). |
| 7 | should-fix | **Fix**: the sets of a scheme's list of matrices cover every partition once; scheme numbers have an entry. |
| 8 | nit | **Fix**, one line, with a test of `.opal_engine_number_of()` with a gap. |
| 9 | nit | **Not now**: setup stops such models until stage 8. In OPEN-ITEMS. |
| 10 | nit | **Fix** all three. `lw_b` by partition matters most: a mistake there would pass today. Then every entry of `not_run` goes through builder and engine, not the list alone. |
| D1 | question | Length-weight of the bins through the forms' registry: with #384, in OPEN-ITEMS. **Now**: an estimated length-weight parameter together with weight samples must not run with bins of the start value in silence; check, and list it if so. |
| D2 | question | **Yes, move it**: the check on catch-weighted accumulators goes to `.opal_engine_check()`, so that a direct call of `.opal_engine()` stops too. |

With these: a clear message for the reserved distribution `dirichlet_multinomial_linear` (note of the usual reviewer).

**The pattern behind 1 to 3**: the list of what is not run was tested entry by entry, not by asking "which table that a partition can be named in does the engine read for partition 1 only?". Go through every column `group`, `sex`, `area` and every use of `partition = 1L` or a first row in `R/engine-*.R` once, and write the outcome of each in `notes.md`.

## Fix check of 77e01aec: rulings

Fable reviewer (review-design-and-break.md, "After Gemini's review"): nothing blocking, no silent use of one partition's value found.

* **F1 fix:** `index_records$catchability` joins the numbers that `.opal_engine_check()` looks at (NA, or the number of another quantity).
* **F2 fix, the name only:** the entry "several settlements in a step" also stops recruitment rows of one time that differ in their group; say so in the entry. It stays refused: nobody has checked its numbers. 11a/11b lift it (OPEN-ITEMS).
* **F3 fix:** the length-weight relationship that changes over the steps with weight samples is visible in `biology`: check it there too, if it takes a few lines.
* **F4 notes only:** the missing rows of the table (one value for all partitions on purpose).

Usual reviewer (review.md, "Fix check after Gemini"): nothing blocking; 72 random models right against its own calculation; 16 pieces undone, all noticed.

* **Y1 fix:** in `.opal_engine_tables_not_run()` a missing version of catchability or stock-recruit for a partition (NA) counts as a difference, or is an internal error; not as "no difference".

**F3 confirmed out**: the check refused right models (weight bins given with the tables); the builder names the case. Z1, Z2 (texts) fixed in 103bd2cf.
