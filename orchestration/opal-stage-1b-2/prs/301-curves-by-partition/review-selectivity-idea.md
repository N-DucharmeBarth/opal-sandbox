# Review: one curve at length per fishery for all sexes and morphs, a curve at age by partition

2026-12-28, for the project lead. **Ran** = computed in
`orchestration/opal-engine-design-check/prototypes/06-selectivity-by-sex/` or in prototypes 01
and 02 of the design check; **read** = seen in files; **think** = my judgement.

## The answer

The idea is right as the way opal thinks about selectivity and as what setup does unless
told otherwise: a fishery in one area, one curve at length for everything in that area, and
differences between sexes at age. It should not be a rule that the engine cannot break. The
blue shark base case breaks it: with the selectivity at age of both sexes held at the Stock
Synthesis values, the best common curve at length leaves the females caught 0.4 to 7 cm too
long (ran), and a scale by sex alone is worse. The rule can fit the lengths by sex just as
well, but only as a different model with a different selectivity at age, so it could not
replicate that assessment, which is the test of stage 11a. Recommendation: option (b) below.
The engine takes a curve at length and a curve at age per fishery and partition; setup gives
one curve at length to all partitions unless another is asked for.

## 1. Does it make sense as a rule for the model?

**Where it is right.**

* *One fishery, one area.* Yes, and it is what the other platforms do (Stock Synthesis: a
  fleet has one area; MULTIFAN-CL: a fishery is in one region; CASAL: a fishery acts in one
  area and time step; from memory, manuals not re-read). It also settled two things in the
  design check: the cap per area (one removal event per area) and where a fleet's area lives.
* *One curve at length for sexes and morphs.* A curve at length stands for the gear and the
  contact with it: a hook or a mesh takes a fish of 150 cm whatever its sex. For growth
  morphs it is more than a good default: it is what makes morphs mean anything, because the
  fast and slow growers of an age are fished differently only through their length (Stock
  Synthesis does the same for its platoons).
* *Differences by sex at age.* What differs by sex is mostly availability: who is on the
  fishing ground, which follows life stage (nursery, mating, pupping grounds for sharks). A
  curve at age by sex is an honest way to write that, and a scale by sex is its simplest case.

**Where it is not.**

* *"At age" is not more correct than "at length" for availability.* Segregation by stage
  goes with size as much as with age. The blue shark analysts wrote it at length, and so do
  many Stock Synthesis models with sex offsets. Neither can be shown wrong from length data:
  with the spread of length within an age in this stock (SD 16 to 30 cm) a model with any
  common curve at length and free values at age by sex reproduces the lengths by sex of all
  13 fisheries (expected loss of log-likelihood 0.08 in total) while its selectivity at age
  differs from Stock Synthesis's by up to 0.9 of its range (ran). The two forms are different
  models that fit the same lengths. They will not give the same fishing mortality at age.
* *Other platforms allow both.* Stock Synthesis has sex offsets on selectivity at length and
  at age; CASAL lets a selectivity at age or at size differ by sex; MULTIFAN-CL's selectivity
  is at age (or a function of mean length at age) and may be shared or separate by sex (from
  memory). A converter from any of them will meet curves at length by sex.

## 2. Does it fit the design, and what does it make simpler?

* **DESIGN 5.5, 7:** versions are already keyed by quantity, target, step and partition, and
  `vary(cfg, "selectivity_length", fleet, by = by_partitions(...))` already writes a curve
  at length by sex (ran, prototype 01). The idea as a rule would take away something the
  tables can say today. As a default it changes no table.
* **DESIGN 8.2:** "female selectivity as an offset from the male curve" (blue shark, with
  11a) is at length in the case study; "combined age and length selectivity" is planned for
  stage 5. The idea needs the second to do the first. As a rule it would pull the
  two-component selectivity of stage 5 in front of the April work.
* **What it makes simpler, and this is worth keeping:** selectivity of fishery f becomes
  `c_f(length) x a_f[age, partition]`. One vector at length per fishery, and one matrix at age
  that carries everything about partitions: the curve at age, a scale by sex, and zeros for
  the areas where the fishery is not. Then
  * the composition product stays as it is: `(sum over partitions of key x (numbers x a)) x c`,
    the curve at length once, after the sum (the code today; prototype 01 had to move it
    inside the sum only because the curve at length differed by sex);
  * the fleet's area is a column pattern of `a`, as prototype 02 did it;
  * reports and the tables a user sees have one curve at length per fishery, and one table
    at age by partition.
* **What it closes off as a rule:** replication of models with sex offsets at length (blue
  shark; a common habit in Stock Synthesis), and any later case where a partition differs in
  contact with the gear at a given length (behaviour, depth, body shape by sex). Nothing
  else in the plan needs a curve at length by partition (think).

## 3. The blue shark test (ran)

Inputs from the Stock Synthesis report: keys at mid-year by sex, the curves at length by
sex, numbers at age by sex in the years with samples, the adjusted sample sizes. Read
checked twice: selectivity at age from key and curve equals the report's to 9e-7, and the
expected proportions of all 216 samples equal the report's within 0.001. Growth: females
Linf 257 cm, K 0.146; males 285 cm, 0.117.

Four stand-ins for the report's curves at length by sex: **scale** (male curve, females times
one number); **exact** (male curve; females' value at each age set to give the report's
selectivity at age); **both** (the best common curve, with values at age for both sexes that
give the report's selectivity at age); **best** (any common curve and any values at age,
fitted to the lengths alone). "Loss" is the expected loss of multinomial log-likelihood over
the fishery's samples.

| Fishery | Sum of adjusted sample sizes | Top of female curve / male | scale: selectivity at age off by, loss | both: female mean length, loss | best: selectivity at age off by |
|---|---|---|---|---|---|
| F7_JPN_ENY_DP | 440 | 0.50 | 0.17, 49.6 | +4.8 cm, 17.8 | 0.94 |
| F4_JPN_KK_SH | 371 | 0.27 | 0.03, 3.4 | +2.2 cm, 0.6 | 0.12 |
| F1_MEX | 271 | 0.34 | 0.06, 4.5 | +2.8 cm, 0.6 | 0.18 |
| F20_TAIW_SM | 114 | 0.34 | 0.05, 1.5 | +2.5 cm, 0.5 | 0.16 |
| F9_JPN_LG_MESH_LATE | 61 | 0.60 | 0.10, 2.1 | +3.1 cm, 0.7 | 0.94 |
| F15_USA_GIILL | 27 | 0.66 | 0.17, 1.1 | +2.9 cm, 0.2 | 0.45 |
| F5_JPN_KK_DP | 21 | 0.15 | 0.04, 0.7 | +6.6 cm, 0.4 | 0.19 |
| F19_TAIW_LG | 13 | 0.32 | 0.17, 1.2 | +5.9 cm, 0.2 | 0.21 |
| F8_JPN_LG_MESH_EARLY | 10 | 0.03 | 0.00, 0.1 | (almost no females) | 0.81 |
| F3_CHINA | 5 | 0.58 | 0.21, 0.3 | +3.8 cm, 0.1 | 0.67 |
| F18_USA_Lonline_SH (male dogleg) | 3 | 1.11 | 0.42, 0.1 | +0.4 cm, 0.0 | 0.68 |
| F14_NON_ISC | 2 | 0.80 | 0.11, 0.0 | +1.6 cm, 0.0 | 0.68 |
| F17_USA_Lonline_DP | 2 | 0.79 | 0.40, 0.4 | +6.0 cm, 0.1 | 0.93 |
| **Total loss** | | | **64.7** | **21.2** (exact: 32.3) | lengths: 0.08 |

Reading it:

* **A scale by sex is not the missing piece.** It gives the females their share of the
  catch, but the females caught are 5 to 25 cm too long and the selectivity at age is off by
  up to 0.4. The scale is the largest single part of the offsets (the female top is 0.15 to
  0.8 of the male one in 11 fisheries), but the shifts of the peak (2 to 33 cm lower for
  females in 11 fisheries, 1 cm higher in one) are not small beside it. (F19's female peak
  also varies in time; the table uses the curves of its last year with samples.)
* **The rule cannot give both the selectivity at age and the lengths.** The cost is a bias
  of 0.4 to 7 cm in the mean length of the females caught. In likelihood it matters for one
  fishery, F7 (18 units, with 440 of the 1,340 units of sample size); for each of the others
  it is under 1 unit, because this model weights its length data down heavily. With heavier
  weights it would matter in proportion. The largest number was checked by a second route
  (sample by sample, each with its own year's numbers: 27.4 against 27.5 for "exact").
* **The rule can fit the lengths** (0.08 units) but with another selectivity at age. So a
  blue shark model under the rule is possible and may fit as well. It would be a new
  assessment model whose results differ by an amount I cannot give without refitting, not a
  replicate. The females' value at age that "exact" needs is smooth and mostly falling with
  age (F1: 0.83 at age 1, 0.20 at age 20), so it could be written with few parameters.

## 4. Indices, fleets as areas, mirrors, morphs, movement

* **Indices.** An index that belongs to a fishery sees that fishery's area: right. An index
  for the whole stock in a model with areas (a survey over all areas, or a combined
  standardised CPUE) has no single area. Give records a set of areas, not one: the engine's
  `a[age, partition]` holds that at no cost (ones in several area columns). Keep "one area"
  as the default, not as the shape of the table.
* **Fleets as areas** stay as they are: several fisheries with their own curves in one area.
* **Mirrors across areas.** Two fisheries in two areas sharing a curve is one version named
  by both. So the area belongs to the fishery (removal row, record), not to the version.
* **Morphs that differ only in growth:** the common curve at length is the point of them;
  give them no curve at age of their own by default.
* **Movement within a fishery's year:** a fishery takes whoever is in its area at its event.
  Nothing in the idea changes that. With catch over an interval and movement inside it, the
  interval has to end at the movement event (think; same question as observations inside an
  interval in the design check).
* **Selectivity at age by sex and R58.** The fish taken of an age keep the curve at length
  within the age for each sex with its own key, and the value at age multiplies the whole
  age class. That is consistent, and it is the product above.

## 5. Options

| | (a) The idea as a rule of the engine | (b) Engine takes a version of each component per partition; the idea is setup's default | (c) The rule, with a scale by sex |
|---|---|---|---|
| Results of today's models | none change | none change | none change |
| Blue shark (11a, April 2027) | cannot replicate; a new model with curves at age by sex, which needs the two-component selectivity of stage 5 first | replicates with what the tables and prototype 01 already do (a curve at length by sex with an offset map); no stage 5 needed | cannot replicate: loss 64.7, F7 49.6, females 5 to 25 cm too long |
| Accuracy | exact for what it allows | exact | exact for what it allows |
| Speed | fastest: one curve at length per fishery, multiplied once | the same when all partitions of a fishery share the curve at length (setup knows, and the code keeps the single multiplication); when they differ, one multiplication per partition of that fishery | as (a) |
| Size of the change now | smallest in the composition code (none); but selectivity at age by partition must exist before any two-sex model with a difference | prototype 01's two changes to the composition function, plus a flag per fishery for the shared case; 2 to 3 days as estimated in the design check | as (a) plus one parameter per fishery and sex |
| What the user sees | one curve at length per fishery; cannot ask for another | the same by default; `vary(..., by_partitions())` on the curve at length works and setup says in one message that the curve at length now differs by partition | one curve and a scale |
| Closes off | sex offsets at length for good | nothing | sex offsets at length other than the scale |

**Recommendation: (b), with the idea written down as the default and as the advice.** In
the engine: per fishery a curve at length per partition and a matrix at age per partition,
with the product form of section 2 as the documented meaning, and the fast path when the
curve at length is shared. In setup: one curve at length for all partitions of a fishery;
a fishery in one area; a message when a user asks for a curve at length by partition, saying
what it assumes. In DESIGN 5.6: the reasoning of section 1, so that a new model starts from
the idea and a converted one can still be itself.

The cost of (b) over (a) is small and already measured: two sexes with their own curve at
length for one of two fisheries made the tape 1.37 times that of one partition in prototype
01, most of which is the second sex itself. The cost of (a) is that the April case study
cannot do what its issue says.

## 6. What nobody asked

* **The order of work changes with the choice.** Under (a) or (c), blue shark needs
  selectivity at age by partition, which is the two-component selectivity of stage 5. Under
  (b) it needs only what exists plus the offset map. If the two-component form is wanted for
  April anyway, say so now: it is not in the stage 1b plan.
* **A scale by sex is already inside "curve at age by partition"** (a constant). It needs no
  form of its own, only a form of selectivity at age that is a constant. Worth having as a
  named form, because it is the first thing an analyst will try.
* **The harvest-rate cap reads the largest rate at age over partitions.** With a scale by
  sex well below 1 the cap is governed by the other sex. That is right, but the reported
  "harvest rate" of a fishery is then that of the fully selected sex.
* **Catch in weight** uses the selected weight by partition; with a value at age by sex it
  must be multiplied in before the sum over partitions. The product form does that if `a` is
  applied to the numbers and not to the curve.
* **In this blue shark model the lengths carry little weight** (adjusted sample sizes of 2
  to 440 per fishery over all years). A replication test on the objective will be dominated
  by other data. Compare the selectivity at age and the expected lengths by sex themselves.
* **Do not judge the idea by this one stock.** Its spread of length within an age is large,
  which is why lengths cannot tell the two forms apart. For a stock with tight length at age
  and growth that differs by sex, the data could tell them apart, and the rule might then
  fit visibly worse or better. That is a reason to keep both possible.
* I did not check the swordfish files, did not refit anything, and described the other
  platforms from memory.

## Note of the orchestrator (2026-12-28)

"Up to 0.9 of its range" (section 1 and the table's last column) is one of many solutions that fit the lengths alike, not the nearest one. Checked with a third calculation (`06-selectivity-by-sex/tradeoff.R`): it gives the same 17.7 units for F7 with selectivity at age exact, and shows that small differences at age go a long way in most fisheries (F1 and F4: 0.03 at age leaves under 0.1 units), but not in F7 (0.26 at age for 2 units). The recommendation, option (b), does not change; the rule is closer to that model than the review says, F7 apart.
