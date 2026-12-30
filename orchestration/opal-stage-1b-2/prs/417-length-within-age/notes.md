# Notes: length within age (R58)

* 2026-12-26: decided by the user (stage 1b, default preset, own pull request after #300). Rules written: ENGINE-SPEC R58, DESIGN §8.2 and §9.
* **Changed from the proposal:** the cap does not read the share by length in this pull request. That share can lie at lengths with almost no fish (0.17% of the
  stock for albacore, 0.004% for Opakapaka), so it could cut catch that can be taken, which R27 avoids. Largest shares, by age / by length / sum of rates: albacore
  0.69 / 0.92 / 1.07; WCPO bigeye 0.51 / 0.74 / 0.83; Atlantic bigeye 0.16 / 0.18 / 0.23; Opakapaka 0.087 / 0.088 / 0.088. Open question in ENGINE-SPEC 13.2, for the user with #351.
* New detail, proposed: a model that gives weight at age as well as a length-weight relationship (both ICCAT studies do) keeps its given weight for fish taken without selection.
* 2026-12-26: hand-worked tests written from the rules alone (`spec-tests/`, 22 tests, 362 checks). On the engine without the rule every `"average"` case passes and the
  `"selected"` ones fail, as they should; they have not passed anywhere yet. Rulings on its doubts, all *(proposed)*, to go into ENGINE-SPEC with the code:
  the pseudocode of 4.2 and 5 follows R58; the curve multiplies inside the sum over partitions (in stage 1b one curve serves all of them, R16); a catch-weighted accumulator
  takes its curve from its `removals`; weight given at length is used as it is, also beside a length-weight relationship.
* 2026-12-26: code built (`d31ae9c8`), read by me; the hand-worked tests pass on it at the first run (369 checks). **One bug found by me that no test saw:** with a weight at age, an age
  class without fish on the length bins gave 0/0 and the model NaN; fixed with a test (`c57977e6`). At SS3's estimates (`check-against-ss3.R`): albacore 29,065 t (29,060), bigeye 511,454 t (511,350);
  fitted 29,234 and 512,962 t. Whole suite and an independent review running.
* For #301: setup says when a model has weight at age only (R58).
* 2026-12-26, review (Opus, report only, `c57977e6`): no wrong result; five should-fix. Taken: tests for a second version of growth, its SD or the weight alone, and for `available` when the cap
  cuts catch (the four mutants it found are now caught); the spec says "from #301 on" and follows the code (R30, events, "done when"). Left: readability nits on `wrong` and `weight`.
* **Cost is not settled:** the worker measured at most 1% longer gradients, the review 13-20% on `io_yft` under the default preset, on a busy machine. I told the user the first.
  To be timed again on a free machine under the default preset, and corrected.
* 2026-12-26: whole suite on `c57977e6` (the code is that of `ee7ab0d7`; files changed since were run again): 47,284 checks, 0 failures, 37 skipped. **Cost measured again** on a free machine
  (`gradient-time.R`, default preset, median of 11 pairs): Opakapaka -1%, `opal_baseline` +1%, `io_yft` +3.5% and +2.9%, `wcpo_bet` +8.1% and +1.3%. So 0 to 4% as a rule; neither the worker's
  "at most 1%" nor the review's 13-20% stands. The user was told the first: corrected.
* 2026-12-26: package check of `ee7ab0d7` (without tests and vignettes): 2 notes, both on files this branch does not change. **Ready but for #300 and the issue number.**
