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
