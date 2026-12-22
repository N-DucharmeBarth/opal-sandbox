**Decision (2026-12-22): the cap limits the largest harvest rate at age.** This replaces the form recommended in my comment of 2026-12-20, a bound that added each fishery's own largest rate.

* The rate at age is summed over fisheries, and one factor per removal event scales all of them, under both presets. The bound is cheaper but cuts catch that could be taken when fisheries take different ages: 9% in a test with two fisheries that share no ages and each take 55% of their fish. With the largest rate at age the factor there is 1.
* Added tape with constant selectivity: +4.9% on IO yellowfin, +1.6% on WCPO bigeye, +14.1% on Opakapaka. The 5% limit is waived on Opakapaka, the smallest model. The objective at the start values is unchanged on all three.
* Setup no longer builds a bound (#298).
* Catch that is not taken is reported by fishery and step.
* NPO blue shark O2 (`sum F` about 1, largest rate at age 0.12) stays as a test: the factor must be 1.

**The penalty reads the same rate as the cap** (default preset). 0.2.0 adds the fisheries' rates, so it also charges catch that can be taken: on WCPO bigeye, lowering log B0 by 0.05 gives a penalty of 109 although no age loses more than 49% of its fish. The legacy preset keeps the sum.

**Added to the MCMC test: the sharpness of the cap.** The cap as built has sharpness 1000 on the harvest-rate scale; Kim's hinge has 50. The softer one is easier for NUTS but takes slightly less than the known catch near the limit (about 0.02% less at a rate of 0.9 and 0.2% at 0.95). It would also move legacy fits: at sharpness 50 the factor differs from 1 by more than 1e-10 once the largest rate exceeds about 0.6. The test varies the penalty's scale and the sharpness; both stay open until then.

The rules are R26 to R29 and R53 of `dev/ENGINE-SPEC.md` (#296).
